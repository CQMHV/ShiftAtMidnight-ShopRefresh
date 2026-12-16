using System;
using BepInEx;
using BepInEx.Configuration;
using BepInEx.Unity.IL2CPP;
using HarmonyLib;
using ModSettingsMenu.Api;
using UnityEngine;
using Fusion;
using Fusion.Sockets;
using Il2CppInterop.Runtime.InteropTypes.Arrays;

[BepInPlugin(Id, "ShopRefresh", "1.0.1")]
[BepInDependency("IceBoxStudio.ShiftAtMidnight.ModSettingsMenu")]
public sealed class ShopRefresh : BasePlugin
{
    const string Id = "CQMHV.ShiftAtMidnight.ShopRefresh";
    const string Paid = "用完后购买", Free = "无限刷新", Custom = "自定义次数";
    static ConfigEntry<string> mode;
    static ConfigEntry<int> price, initial;
    static PurchaseManager current;
    static bool initialized, busy, warned;
    static float blockedUntil, nextTick;
    static int shown = -1;
    static string label;
    static Harmony patches;
    static BepInEx.Logging.ManualLogSource logger;

    // ModSettingsMenu treats public MinValue/MaxValue properties as a slider request.
    // Keep integer validation in BepInEx while using the menu's editable input row.
    sealed class IntegerInput : AcceptableValueBase
    {
        readonly int limit;

        public IntegerInput(int limit) : base(typeof(int)) => this.limit = limit;
        public override object Clamp(object value) => Math.Clamp((int)value, 0, limit);
        public override bool IsValid(object value) => value is int n && n >= 0 && n <= limit;
        public override string ToDescriptionString() => $"# Acceptable value range: From 0 to {limit}";
    }

    public override void Load()
    {
        logger = Log;
        const string group = "房主设置";
        mode = Config.Bind(group, "刷新模式", Paid, new ConfigDescription("默认先用完原版次数，再用店铺余额购买。自定义次数用完即止。",
            new AcceptableValueList<string>("原版", Paid, Custom, Free)));
        price = Config.Bind(group, "额外刷新价格", 50, new ConfigDescription("输入 0 至 10000 的整数，单位为美元。设为 0 即免费。",
            new IntegerInput(10000)));
        initial = Config.Bind(group, "每班初始刷新次数", 3, new ConfigDescription("输入 0 至 999 的整数。仅在自定义次数模式下于每班开始时生效。",
            new IntegerInput(999)));
        ModSettingsRegistry.Register(Id, new ModSettingsModOptions {
            Name = "商店刷新", Description = "本局以房主设置为准。队友修改设置仅在自己当房主时生效。", Version = "1.0.1" });
        patches = new Harmony(Id);
        patches.Patch(AccessTools.Method(typeof(NetworkEvents), "Fusion_INetworkRunnerCallbacks_OnReliableDataReceived"),
            prefix: new HarmonyMethod(typeof(ShopRefresh), nameof(Receive)));
        patches.Patch(AccessTools.Method(typeof(PurchaseManager), nameof(PurchaseManager.Update)),
            postfix: new HarmonyMethod(typeof(ShopRefresh), nameof(UpdateShop)));
        patches.Patch(AccessTools.Method(typeof(PurchaseManager), nameof(PurchaseManager.TryRefresh)),
            prefix: new HarmonyMethod(typeof(ShopRefresh), nameof(BeforeRefresh)));
        Log.LogInfo("ShopRefresh loaded");
    }

    public override bool Unload()
    {
        Detach();
        patches.UnpatchSelf();
        ModSettingsRegistry.Unregister(Id);
        return true;
    }

    static void UpdateShop()
    {
        if (Time.unscaledTime < nextTick) return;
        nextTick = Time.unscaledTime + 0.25f;
        Tick();
    }

    static void Warn(Exception e)
    {
        if (warned) return;
        warned = true;
        logger.LogWarning(e);
    }

    static bool Live(PurchaseManager p) => p && p.Object && p.Object.IsValid && p.Runner &&
        p.Runner.IsRunning && SaveManager.Instance && p.refreshBTN && p.refreshesText;

    static int Quote() => !current || !current.HasStateAuthority ? remoteQuote : mode.Value switch
    {
        Paid => Math.Clamp(price.Value, 0, 10000),
        Free => 0,
        _ => -1
    };

    internal static void Tick()
    {
        try
        {
            var p = PurchaseManager.Instance;
            if (!Live(p)) return;
            if (current != p || runner != p.Runner || !events)
            {
                Detach();
                Attach(p.Runner);
                current = p;
                initialized = warned = false;
                blockedUntil = 0;
                shown = -1;
                label = null;
            }
            Sync(p);
            var day = CurrentDayManager.Instance;
            if (!initialized && p.HasStateAuthority && day && day.alreadySetUpDay && !day._waitingOnNetworkSpawn)
            {
                initialized = true;
                if (mode.Value == Custom)
                    p.Rpc_SetRefreshesForAllClients(Math.Clamp(initial.Value, 0, 999));
            }
            int remaining = SaveManager.Instance.refreshes;
            int cost = remaining > 0 ? -1 : Quote();
            if (cost >= 0)
            {
                label = cost == 0 ? "免费" : "$" + cost;
                if (p.refreshesText.text != label) p.refreshesText.text = label;
            }
            else if (label != null)
            {
                if (p.refreshesText.text == label) p.refreshesText.text = "x" + remaining;
                label = null;
            }
            shown = cost;
        }
        catch (Exception e) { Warn(e); }
    }

    static void Alert(string text)
    {
        if (StoreManager.Instance) StoreManager.Instance.SetAlert(text, "red");
    }

    static bool BeforeRefresh(PurchaseManager __instance)
    {
        try
        {
            var p = __instance;
            if (!Live(p) || SaveManager.Instance.refreshes > 0) return true;
            int cost = Quote();
            if (cost < 0) return true;
            if (!Computer.Instance || !Computer.Instance.Interacting || !p.refreshBTN.interactable) return false;
            if (p.eodBus && p.eodBus.activeInHierarchy) { Alert("班次结束时无法刷新"); return false; }
            if (current != p || cost != shown || label != p.refreshesText.text)
            {
                Tick();
                Alert("请确认刷新价格后再点击");
                return false;
            }
            if (cost > 0 && !(SaveManager.Instance.money >= cost)) { Alert("店铺余额不足"); return false; }
            if (Time.unscaledTime < blockedUntil) return false;
            if (p.HasStateAuthority) Buy(p, cost);
            else
            {
                Send(default, Ask, cost);
                blockedUntil = Time.unscaledTime + 1f;
            }
            return false;
        }
        catch (Exception ex) { Warn(ex); return false; }
    }

    static void Buy(PurchaseManager p, int cost)
    {
        var save = SaveManager.Instance;
        if (busy || Time.unscaledTime < blockedUntil || !p.refreshBTN.interactable ||
            (p.eodBus && p.eodBus.activeInHierarchy) || save.refreshes > 0 ||
            cost < 0 || cost != Quote() || (cost > 0 && !(save.money >= cost))) return;
        busy = true;
        try
        {
            p.Rpc_Refresh();
            if (p.refreshBTN.interactable) return;
            blockedUntil = Time.unscaledTime + 0.5f;
            revision++;
            // Mirror Rpc_PurchaseObj. ChangeRevenue would also lower the shift's quota progress.
            if (cost > 0)
            {
                save.money -= cost;
                totalSpent += cost;
            }
            Broadcast(State, Quote());
            p.LoadTotalBalance();
        }
        finally { busy = false; }
    }

    const int Hello = 1, State = 2, Ask = 3;
    const int Magic = 0x31524853;
    static NetworkRunner runner;
    static NetworkEvents events;
    static int remoteQuote = -1, revision, lastPrice, totalSpent;
    static bool connected, changedMode;
    static float retry;
    static readonly System.Collections.Generic.HashSet<int> peers = new();

    static void Attach(NetworkRunner r)
    {
        runner = r;
        var holder = new GameObject("ShopRefresh.Network");
        events = holder.AddComponent<NetworkEvents>();
        foreach (var field in typeof(NetworkEvents).GetProperties(System.Reflection.BindingFlags.Instance |
            System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.DeclaredOnly))
        {
            if (field.CanWrite && typeof(UnityEngine.Events.UnityEventBase).IsAssignableFrom(field.PropertyType)
                && field.GetValue(events) == null)
                field.SetValue(events, Activator.CreateInstance(field.PropertyType));
        }
        r.AddCallbacks(new INetworkRunnerCallbacks[] { events.Cast<INetworkRunnerCallbacks>() });
        if (r.IsServer)
        {
            var network = r.Config.Network;
            const NetworkConfiguration.ReliableDataTransfers flag = NetworkConfiguration.ReliableDataTransfers.ClientToServer;
            changedMode = (network.ReliableDataTransferModes & flag) == 0;
            if (changedMode) network.ReliableDataTransferModes |= flag;
        }
    }

    static void Detach()
    {
        if (runner && events && runner.IsRunning)
        {
            runner.RemoveCallbacks(new INetworkRunnerCallbacks[] { events.Cast<INetworkRunnerCallbacks>() });
            if (changedMode) runner.Config.Network.ReliableDataTransferModes &= ~NetworkConfiguration.ReliableDataTransfers.ClientToServer;
        }
        if (events) UnityEngine.Object.Destroy(events.gameObject);
        runner = null;
        current = null;
        events = null;
        changedMode = connected = false;
        retry = revision = totalSpent = 0;
        remoteQuote = lastPrice = -1;
        peers.Clear();
    }

    static void Sync(PurchaseManager p)
    {
        if (p.HasStateAuthority)
        {
            int cost = Quote();
            if (cost == lastPrice) return;
            lastPrice = cost;
            revision++;
            Broadcast(State, cost);
        }
        else if (!connected && Time.unscaledTime >= retry)
        {
            retry = Time.unscaledTime + 3;
            Send(default, Hello, 0);
        }
    }

    static void Broadcast(int kind, int value)
    {
        if (peers.Count == 0) return;
        var players = runner.ActivePlayers.GetEnumerator();
        var iterator = players.Cast<Il2CppSystem.Collections.IEnumerator>();
        while (iterator.MoveNext())
        {
            var player = players.Current;
            if (player.IsRealPlayer && player != runner.LocalPlayer && peers.Contains(player.PlayerId))
                Send(player, kind, value);
        }
    }

    static void Send(PlayerRef player, int kind, int value)
    {
        byte[] data = new byte[24];
        BitConverter.TryWriteBytes(data.AsSpan(), Magic);
        BitConverter.TryWriteBytes(data.AsSpan(4), current.Object.Id.Raw);
        BitConverter.TryWriteBytes(data.AsSpan(8), kind);
        BitConverter.TryWriteBytes(data.AsSpan(12), revision);
        BitConverter.TryWriteBytes(data.AsSpan(16), value);
        BitConverter.TryWriteBytes(data.AsSpan(20), totalSpent);
        var key = ReliableKey.FromInts(Magic, kind, revision, Time.frameCount);
        var payload = new Il2CppStructArray<byte>(data);
        if (runner.IsServer) runner.SendReliableDataToPlayer(player, key, payload);
        else runner.SendReliableDataToServer(key, payload);
    }

    static bool Receive(NetworkEvents __instance, NetworkRunner __0, PlayerRef __1, Il2CppSystem.ArraySegment<byte> __3)
    {
        if (!events || __instance.Pointer != events.Pointer) return true;
        try
        {
            if (__0 != runner || !Live(current) || __3 == null || __3.Count != 24) return false;
            var data = new byte[24];
            var buffer = __3.Array;
            int offset = __3.Offset;
            for (int i = 0; i < data.Length; i++) data[i] = buffer[offset + i];
            if (BitConverter.ToInt32(data, 0) != Magic || BitConverter.ToUInt32(data, 4) != current.Object.Id.Raw)
                return false;
            int kind = BitConverter.ToInt32(data, 8), sequence = BitConverter.ToInt32(data, 12);
            int value = BitConverter.ToInt32(data, 16);
            if (runner.IsServer && current.HasStateAuthority && __1.IsRealPlayer && __1 != runner.LocalPlayer)
            {
                if (kind == Hello)
                {
                    peers.Add(__1.PlayerId);
                    Send(__1, State, Quote());
                }
                else if (kind == Ask && peers.Contains(__1.PlayerId) && sequence == revision)
                    Buy(current, value);
            }
            else if (!runner.IsServer && !current.HasStateAuthority && sequence >= revision)
            {
                if (kind != State || value < -1 || value > 10000) return false;
                int spent = BitConverter.ToInt32(data, 20);
                if (spent < totalSpent || spent > 10000L * sequence) return false;
                // A new guest already received the current balance from the game's save sync.
                int delta = connected ? spent - totalSpent : 0;
                if (delta > 10000L * (sequence - revision)) return false;
                connected = true;
                remoteQuote = value;
                revision = sequence;
                totalSpent = spent;
                if (delta > 0)
                {
                    SaveManager.Instance.money -= delta;
                    current.LoadTotalBalance();
                }
            }
        }
        catch (Exception ex) { Warn(ex); }
        return false;
    }
}
