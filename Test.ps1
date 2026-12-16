$code=Get-Content "$PSScriptRoot/ShopRefresh.cs" -Raw
Add-Type -CompilerOptions '/nowarn:0649' -TypeDefinition ($code+@'
namespace BepInEx {
 class BepInPlugin:System.Attribute{public BepInPlugin(params string[] x){}}
 class BepInDependency:System.Attribute{public BepInDependency(string x){}}
 namespace Logging { public class ManualLogSource{public void LogInfo(string s){}public void LogWarning(Exception ex){throw ex;}} }
 namespace Unity.IL2CPP{ public abstract class BasePlugin{public Logging.ManualLogSource Log=new Logging.ManualLogSource();public Configuration.ConfigFile Config=new Configuration.ConfigFile();public abstract void Load();public abstract bool Unload();}}
 namespace Configuration{
 public class ConfigFile{
 public System.Collections.Generic.Dictionary<string,object> entries=new();
 public ConfigEntry<T> Bind<T>(string s,string k,T v,ConfigDescription d){var e=new ConfigEntry<T>{Value=v,Rule=d.Rule};entries[k]=e;return e;}
 }
 public class ConfigEntry<T>{public T Value;public object Rule;}
 public class ConfigDescription{public object Rule;public ConfigDescription(string s,object o){Rule=o;}}
 public class AcceptableValueList<T>{public AcceptableValueList(params T[] v){}}
 public abstract class AcceptableValueBase{
 protected AcceptableValueBase(Type t){}
 public abstract object Clamp(object value);
 public abstract bool IsValid(object value);
 public abstract string ToDescriptionString();
 }
 }
}
namespace HarmonyLib {
 public class Harmony{public Harmony(string s){}public void UnpatchSelf(){}public void Patch(object m,HarmonyMethod prefix=null,HarmonyMethod postfix=null){}}
 public class HarmonyMethod{public HarmonyMethod(Type type,string n){}}
 public class AccessTools{public static object Method(Type t,string s)=>s;}
}
namespace ModSettingsMenu.Api{
 public class ModSettingsModOptions{public string Name,Description,Version;}
 public static class ModSettingsRegistry{public static void Register(string s, ModSettingsModOptions o){}public static void Unregister(string s){}}
}
namespace UnityEngine{
 public static class Time{public static float unscaledTime;public static int frameCount;}
 public class Object{public static void Destroy(object x){}public static implicit operator bool(Object x)=>x!=null; public bool activeInHierarchy,interactable=true,Interacting=true,IsValid=true;public string text;public uint Raw=5;public Object Id=>this;}
 public class GameObject:Object{public GameObject(string s){}public T AddComponent<T>()where T:new()=>new T();}
 namespace Events{public class UnityEventBase{}}
}
namespace Il2CppInterop.Runtime.InteropTypes.Arrays{public class Il2CppStructArray<T>{public T[] bytes;public Il2CppStructArray(T[] b){bytes=b;}}}
namespace Il2CppSystem{public class ArraySegment<T>{public T[] Array;public int Count=>Array.Length;public int Offset=>0;}namespace Collections{public interface IEnumerator{bool MoveNext();}}}
namespace Fusion{
 public struct PlayerRef{public int PlayerId;public bool IsRealPlayer=>PlayerId>=0;public static bool operator==(PlayerRef a,PlayerRef b)=>a.PlayerId==b.PlayerId;public static bool operator!=(PlayerRef a,PlayerRef b)=>!(a==b);public override bool Equals(object x)=>x is PlayerRef p && p==this;public override int GetHashCode()=>PlayerId;}
 public class Players:Il2CppSystem.Collections.IEnumerator{public Players GetEnumerator(){n=0;return this;} public T Cast<T>()=> (T)(object)this;int n;public bool MoveNext()=>++n==1;public PlayerRef Current=>new PlayerRef{PlayerId=2};}
 public class NetworkRunner:UnityEngine.Object{
 public Players ActivePlayers=new Players();public bool IsRunning=true,IsServer=true;public PlayerRef LocalPlayer;public NetworkConfiguration Config=new NetworkConfiguration();
 public NetworkEvents handler;public byte[] packet;
 public void AddCallbacks(INetworkRunnerCallbacks[] a){handler=(NetworkEvents)a[0];}
 public void RemoveCallbacks(INetworkRunnerCallbacks[] a){}
 public void SendReliableDataToPlayer(PlayerRef p,ReliableKey k,Il2CppStructArray<byte> b){packet=b.bytes;}
 public void SendReliableDataToServer(ReliableKey k,Il2CppStructArray<byte> b){packet=b.bytes;}
 }
 public interface INetworkRunnerCallbacks{}
 public class NetworkEvents:UnityEngine.Object,INetworkRunnerCallbacks{public object gameObject;public int Pointer=>1;public T Cast<T>()=>(T)(object)this;}
 public class NetworkConfiguration{public NetworkConfiguration Network=>this;public enum ReliableDataTransfers{ClientToServer=1}public ReliableDataTransfers ReliableDataTransferModes;}
 namespace Sockets{public struct ReliableKey{public static ReliableKey FromInts(params int[] args)=>new ReliableKey();}}
}
public class Computer:UnityEngine.Object{public static Computer Instance=new Computer();}
public class SaveManager:UnityEngine.Object{public static SaveManager Instance=new SaveManager();public float money=100;public int refreshes;}
public class StoreManager:UnityEngine.Object{public static StoreManager Instance=new StoreManager();public void SetAlert(string t,string c){}}
public class CurrentDayManager:UnityEngine.Object{public static CurrentDayManager Instance=new CurrentDayManager();public bool alreadySetUpDay=true,_waitingOnNetworkSpawn;}
public class PurchaseManager:UnityEngine.Object{
 public static PurchaseManager Instance=new PurchaseManager();
 public UnityEngine.Object Object=>this;public NetworkRunner Runner=new NetworkRunner();
 public UnityEngine.Object refreshBTN=new UnityEngine.Object(),refreshesText=new UnityEngine.Object(),eodBus=new UnityEngine.Object();
 public int count;public bool HasStateAuthority=>Runner.IsServer;
 public void Rpc_SetRefreshesForAllClients(int x){SaveManager.Instance.refreshes=x;}
 public void TryRefresh(){}public void Update(){}public void LoadTotalBalance(){}
 public void Rpc_Refresh(){count++;refreshBTN.interactable=false;}
}
public static class TestShop {
 static PurchaseManager p=>PurchaseManager.Instance;
 static NetworkRunner r=>p.Runner;
 static SaveManager s=>SaveManager.Instance;
 static void check(bool ok,string what){if(!ok)throw new Exception(what);}
 static void recv(byte[] bytes){typeof(ShopRefresh).GetMethod("Receive",System.Reflection.BindingFlags.Static|System.Reflection.BindingFlags.NonPublic).Invoke(null,new object[]{r.handler,r,new PlayerRef{PlayerId=2},new Il2CppSystem.ArraySegment<byte>{Array=bytes}});}
 static bool click()=>(bool)typeof(ShopRefresh).GetMethod("BeforeRefresh",System.Reflection.BindingFlags.Static|System.Reflection.BindingFlags.NonPublic).Invoke(null,new object[]{p});
 public static void Run(){
 var plugin=new ShopRefresh();plugin.Load();
 var mode=(ConfigEntry<string>)plugin.Config.entries["刷新模式"];
 var price=(ConfigEntry<int>)plugin.Config.entries["额外刷新价格"];
 check(mode.Rule is AcceptableValueList<string>,"mode selector");
 foreach(var key in new[]{"额外刷新价格","每班初始刷新次数"}){
    var rule=(AcceptableValueBase)((ConfigEntry<int>)plugin.Config.entries[key]).Rule;
    int max=key=="额外刷新价格"?10000:999;
    check(rule.GetType().GetProperty("MinValue")==null && rule.GetType().GetProperty("MaxValue")==null,"editable row");
    check(rule.IsValid(0)&&rule.IsValid(max)&&!rule.IsValid(-1)&&!rule.IsValid(max+1)&&!rule.IsValid("abc"),"validation");
    check((int)rule.Clamp(-1)==0&&(int)rule.Clamp(37)==37&&(int)rule.Clamp(max+1)==max,"integer bounds");
 }
 s.refreshes=1;ShopRefresh.Tick();check(click()&&s.money==100,"native");
 s.refreshes=0;ShopRefresh.Tick();check(p.refreshesText.text=="$50","label");
 s.money=49;check(!click()&&p.count==0,"poor");
 p.eodBus.activeInHierarchy=true;s.money=50;check(!click()&&p.count==0,"closed");
 p.eodBus.activeInHierarchy=false;check(!click()&&s.money==0&&p.count==1,"exact");
 Time.unscaledTime+=2;p.refreshBTN.interactable=true;price.Value=0;ShopRefresh.Tick();
 check(!click()&&s.money==0&&p.count==2,"free");
 Time.unscaledTime+=2;p.refreshBTN.interactable=true;mode.Value="原版";ShopRefresh.Tick();check(click()&&p.count==2,"original");
 mode.Value="无限刷新";price.Value=100;ShopRefresh.Tick();check(!click()&&p.count==3,"unlimited");
 mode.Value="自定义次数";PurchaseManager.Instance=new PurchaseManager();ShopRefresh.Tick();check(s.refreshes==3,"custom");
 s.refreshes=0;ShopRefresh.Tick();check(click()&&s.refreshes==0,"no reset");
 mode.Value="用完后购买";s.money=200;price.Value=50;
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;ShopRefresh.Tick();var hello=r.packet;
 PurchaseManager.Instance=new PurchaseManager();ShopRefresh.Tick();recv(hello);var state=r.packet;
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;price.Value=0;ShopRefresh.Tick();recv(state);ShopRefresh.Tick();
 check(p.refreshesText.text=="$50"&&!click()&&p.count==0,"guest");var ask=r.packet;
 PurchaseManager.Instance=new PurchaseManager();price.Value=50;ShopRefresh.Tick();recv(hello);
 var invalid=(byte[])ask.Clone();invalid[16]=0;recv(invalid);check(p.count==0,"stale price");recv(ask);
 var paid=r.packet;Time.unscaledTime+=3;p.refreshBTN.interactable=true;recv(ask);check(p.count==1&&s.money==150,"duplicate");
 price.Value=75;ShopRefresh.Tick();var changed=r.packet;
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;s.money=200;ShopRefresh.Tick();recv(state);recv(changed);recv(paid);recv(paid);ShopRefresh.Tick();
 check(s.money==150&&p.refreshesText.text=="$75","out of order");
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;ShopRefresh.Tick();recv(changed);check(s.money==150,"late join");
 plugin.Unload();
 }
}
'@)
[TestShop]::Run()
'Standalone simulation OK'
