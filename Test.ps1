$ErrorActionPreference = 'Stop'
$languages = 'ENGLISH','FRENCH','RUSSIAN','GERMAN','SPANISH','JAPANESE','SIMPLIFIED CHINESE','TRADITIONAL CHINESE','BR PORTUGESE'
$catalog = Get-Content -Raw -Encoding utf8 "$PSScriptRoot/ShopRefresh.Localization.json" | ConvertFrom-Json -AsHashtable
$source = Get-Content -Raw -Encoding utf8 "$PSScriptRoot/ShopRefresh.cs"
$keys = @([regex]::Matches($source, 'L\("([^"]+)"') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
$keys += 'mode','price','increment','initial','Original','Paid','Custom','Unlimited'
foreach ($language in $languages) {
    $strings = $catalog[$language]
    if (!$strings -or $strings.Count -ne $keys.Count) { throw "Wrong translation count for $language" }
    foreach ($key in $keys) {
        if ([string]::IsNullOrWhiteSpace($strings[$key])) { throw "Missing $language / $key" }
        $expected = if ($key -eq 'folder') { '{0}' } else { '' }
        if (([regex]::Matches($strings[$key], '\{[^}]+\}').Value -join '') -cne $expected) { throw "Invalid placeholder in $language / $key" }
    }
}
Write-Output "Validated $($keys.Count) keys in $($languages.Count) languages."
# Add-Type has no assembly location. Supply the source directory for the simulated plugin.
$code=$source.Replace('typeof(ShopRefresh).Assembly.Location', '@"' + $PSScriptRoot + '/ShopRefresh.dll"')
Add-Type -CompilerOptions '/nowarn:0649' -TypeDefinition ($code+@'
static class ResetButton {
 public static void Add(GameObject row,string caption,Action reset){row.reset=reset;row.caption=caption;}
}
namespace BepInEx {
 class BepInPlugin:System.Attribute{public BepInPlugin(params string[] x){}}
 [AttributeUsage(AttributeTargets.Class,AllowMultiple=true)] class BepInDependency:System.Attribute{public BepInDependency(string x){}}
 namespace Logging { public class ManualLogSource{public void LogInfo(string s){}public void LogWarning(Exception ex){throw ex;}} }
 namespace Unity.IL2CPP{ public abstract class BasePlugin{public Logging.ManualLogSource Log=new Logging.ManualLogSource();public Configuration.ConfigFile Config=new Configuration.ConfigFile();public abstract void Load();public abstract bool Unload();}}
 namespace Configuration{
 public class ConfigFile{
 public System.Collections.Generic.Dictionary<string,object> entries=new();
 public ConfigEntry<T> Bind<T>(string s,string k,T v,ConfigDescription d){var e=new ConfigEntry<T>{Value=v,DefaultValue=v,Rule=d.Rule};entries[k]=e;return e;}
 }
 public class ConfigEntryBase{public object DefaultValue,BoxedValue;}
 public class ConfigEntry<T>:ConfigEntryBase{public T Value{get=>(T)BoxedValue;set=>BoxedValue=value;}public object Rule;}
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
 public class AccessTools{public static System.Reflection.MethodInfo Method(Type t,string s)=>t.GetMethod(s);}
}
namespace ShiftAtMidnightLocalizationAPI {
 public class PluginInfo {public const string PLUGIN_GUID="api";}
 namespace Api {
 public class ModLocalizer {
 public void RegisterJson(string file){}
 public void RegisterConfigDescription(ConfigEntryBase entry,string key){}
 public string GetLocalizedText(string key)=>LocalizationApi.Language+"."+key;
 }
 public static class LocalizationApi {public static string Language="en";public static ModLocalizer For(string id)=>new();}
 }
}
namespace ModSettingsMenu.Runtime {
 public class DescriptionLayout {public void Apply(){}}
 public static class NativeUi {public static void SetRowTitle(GameObject row,string title)=>row.text=title;}
}
namespace TMPro {
 public class TMP_InputField:UnityEngine.Object{public void SetTextWithoutNotify(string value)=>text=value;}
 public class TMP_Dropdown:UnityEngine.Object {
 public int value;public void SetValueWithoutNotify(int index)=>value=index;
 public System.Collections.Generic.List<UnityEngine.Object> options=new(){new(),new(),new(),new()};
 public void RefreshShownValue(){}
 }
}
namespace ModSettingsMenu.Api{
 public class ModSettingsModOptions{public string Name,Description,Version;}
 public static class ModSettingsRegistry{public static void Register(string s, ModSettingsModOptions o){}public static void Unregister(string s){}}
}
namespace UnityEngine{
 public static class Time{public static float unscaledTime;public static int frameCount;}
 public class Object{public static void Destroy(object x){}public static implicit operator bool(Object x)=>x!=null; public bool activeInHierarchy,interactable=true,Interacting=true,IsValid=true;public string text;public uint Raw=5;public Object Id=>this;}
 public class GameObject:Object{public GameObject(string s){} public TMPro.TMP_Dropdown dropdown=new();public Action reset;public string caption;public TMPro.TMP_InputField input=new();
 public T GetComponentInChildren<T>(bool inactive)=>typeof(T)==typeof(TMPro.TMP_InputField)?(T)(object)input:(T)(object)dropdown;public T AddComponent<T>()where T:new()=>new T();}
 namespace Events{public class UnityEventBase{}}
}
namespace Il2CppInterop.Runtime.InteropTypes.Arrays{public class Il2CppStructArray<T>{public T[] bytes;public Il2CppStructArray(T[] b){bytes=b;}}}
namespace Il2CppSystem{public class ArraySegment<T>{public T[] Array;public int Count=>Array.Length;public int Offset=>0;}namespace Collections{public interface IEnumerator{bool MoveNext();}}}
namespace Fusion{
 public struct PlayerRef{public int PlayerId;public bool IsRealPlayer=>PlayerId>=0;public static bool operator==(PlayerRef a,PlayerRef b)=>a.PlayerId==b.PlayerId;public static bool operator!=(PlayerRef a,PlayerRef b)=>!(a==b);public override bool Equals(object x)=>x is PlayerRef p && p==this;public override int GetHashCode()=>PlayerId;}
 public class Players:Il2CppSystem.Collections.IEnumerator{public Players GetEnumerator(){n=0;return this;} public T Cast<T>()=> (T)(object)this;int n;public bool MoveNext()=>++n<=2;public PlayerRef Current=>new PlayerRef{PlayerId=n+1};}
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
public class CurrentDayManager:UnityEngine.Object{public static CurrentDayManager Instance=new CurrentDayManager();public int curDay=1;public bool alreadySetUpDay=true,_waitingOnNetworkSpawn;}
public class PurchaseManager:UnityEngine.Object{
 public static PurchaseManager Instance=new PurchaseManager();
 public UnityEngine.Object Object=>this;public NetworkRunner Runner=new NetworkRunner();
 public UnityEngine.Object refreshBTN=new UnityEngine.Object(),refreshesText=new UnityEngine.Object(),eodBus=new UnityEngine.Object();
 public int count;public bool HasStateAuthority=>Runner.IsServer;
 public void Rpc_SetRefreshesForAllClients(int x){SaveManager.Instance.refreshes=x;}
 public void TryRefresh(){}public void Update(){}public void LoadTotalBalance(){}
 public bool reject;
 public void Rpc_Refresh(){if(reject)return;count++;refreshBTN.interactable=false;}
}
public static class TestShop {
 static PurchaseManager p=>PurchaseManager.Instance;
 static NetworkRunner r=>p.Runner;
 static SaveManager s=>SaveManager.Instance;
 static void check(bool ok,string what){if(!ok)throw new Exception(what);}
 static void recv(byte[] bytes,int player=2){typeof(ShopRefresh).GetMethod("Receive",System.Reflection.BindingFlags.Static|System.Reflection.BindingFlags.NonPublic).Invoke(null,new object[]{r.handler,r,new PlayerRef{PlayerId=player},new Il2CppSystem.ArraySegment<byte>{Array=bytes}});}
 static bool click()=>(bool)typeof(ShopRefresh).GetMethod("BeforeRefresh",System.Reflection.BindingFlags.Static|System.Reflection.BindingFlags.NonPublic).Invoke(null,new object[]{p});
 public static void Run(){
 var plugin=new ShopRefresh();plugin.Load();
 var mode=(ConfigEntry<string>)plugin.Config.entries["RefreshMode"];
 var row=new GameObject("Mode");
 var localize=typeof(ShopRefresh).GetMethod("LocalizeRow",System.Reflection.BindingFlags.NonPublic|System.Reflection.BindingFlags.Static);
 localize.Invoke(null,new object[]{row,mode});
 check(row.text=="en.mode"&&row.dropdown.options[1].text=="en.Paid","mode labels");
 LocalizationApi.Language="fr";
 localize.Invoke(null,new object[]{row,mode});
 check(row.text=="fr.mode"&&row.dropdown.options[2].text=="fr.Custom"&&mode.Value=="Paid","language change");
 localize.Invoke(null,new object[]{row,new ConfigEntry<int>()});
 check(row.text=="fr.mode","unrelated mod");
 var price=(ConfigEntry<int>)plugin.Config.entries["ExtraPrice"];
 var increment=(ConfigEntry<int>)plugin.Config.entries["PriceIncrement"];
 localize.Invoke(null,new object[]{row,increment});
 check(increment.Value==20&&row.text=="fr.increment","increment setting");
 check(mode.Rule is AcceptableValueList<string>,"mode selector");
 var initial=(ConfigEntry<int>)plugin.Config.entries["StartingRefreshes"];
 var addReset=typeof(ShopRefresh).GetMethod("AddReset",System.Reflection.BindingFlags.NonPublic|System.Reflection.BindingFlags.Static);
 GameObject makeRow(ConfigEntryBase entry){
    var target=new GameObject("Test");
    addReset.Invoke(null,new object[]{target,entry});
    return target;
 }
 check(makeRow(new ConfigEntry<int>()).reset==null,"other mods untouched");
 var modeRow=makeRow(mode);var priceRow=makeRow(price);var incrementRow=makeRow(increment);var initialRow=makeRow(initial);
 mode.Value="Custom";price.Value=75;increment.Value=7;initial.Value=9;
 modeRow.reset();
 check(modeRow.caption=="fr.reset"&&modeRow.dropdown.value==1&&mode.Value=="Paid"&&price.Value==75&&increment.Value==7&&initial.Value==9,"reset mode only");
 priceRow.reset();
 check(price.Value==50&&priceRow.input.text=="50"&&increment.Value==7&&initial.Value==9,"reset price only");
 incrementRow.reset();
 check(increment.Value==20&&incrementRow.input.text=="20"&&initial.Value==9,"reset increment only");
 initialRow.reset();
 check(initial.Value==3&&initialRow.input.text=="3","reset initial");

 foreach(var key in new[]{"ExtraPrice","PriceIncrement","StartingRefreshes"}){
    var rule=(AcceptableValueBase)((ConfigEntry<int>)plugin.Config.entries[key]).Rule;
    int max=key=="StartingRefreshes"?999:10000;
    check(rule.GetType().GetProperty("MinValue")==null && rule.GetType().GetProperty("MaxValue")==null,"editable row");
    check(rule.IsValid(0)&&rule.IsValid(max)&&!rule.IsValid(-1)&&!rule.IsValid(max+1)&&!rule.IsValid("abc"),"validation");
    check((int)rule.Clamp(-1)==0&&(int)rule.Clamp(37)==37&&(int)rule.Clamp(max+1)==max,"integer bounds");
 }
 s.refreshes=1;ShopRefresh.Tick();check(click()&&s.money==100,"native");
 s.refreshes=0;ShopRefresh.Tick();check(p.refreshesText.text=="$50","label");
 s.money=49;check(!click()&&p.count==0,"poor");
 p.eodBus.activeInHierarchy=true;s.money=50;check(!click()&&p.count==0,"closed");
 p.eodBus.activeInHierarchy=false;check(!click()&&s.money==0&&p.count==1,"exact");
 check(p.refreshesText.text=="$70","price after first extra");
 price.Value=10;increment.Value=3;ShopRefresh.Tick();
 priceRow.reset();ShopRefresh.Tick();check(p.refreshesText.text=="$53","keep count and increment");
 incrementRow.reset();ShopRefresh.Tick();check(p.refreshesText.text=="$70"&&s.money==0,"keep count and balance");
 Time.unscaledTime+=2;p.refreshBTN.interactable=true;price.Value=0;CurrentDayManager.Instance.curDay++;ShopRefresh.Tick();
 check(p.refreshesText.text=="fr.free","free label");
 LocalizationApi.Language="en";ShopRefresh.Tick();
 check(p.refreshesText.text=="en.free"&&!click()&&s.money==0&&p.count==2,"free");
 check(p.refreshesText.text=="$20","free first extra still increments");
 Time.unscaledTime+=2;p.refreshBTN.interactable=true;mode.Value="Original";ShopRefresh.Tick();check(click()&&p.count==2,"original");
 mode.Value="Unlimited";price.Value=100;ShopRefresh.Tick();check(!click()&&p.count==3,"unlimited");
 mode.Value="Paid";ShopRefresh.Tick();check(p.refreshesText.text=="$120","unlimited does not increment");
 Time.unscaledTime+=2;p.refreshBTN.interactable=true;s.money=500;p.reject=true;
 check(!click()&&s.money==500&&p.refreshesText.text=="$120","rejected refresh");
 p.reject=false;increment.Value=0;ShopRefresh.Tick();
 check(!click()&&s.money==400&&p.refreshesText.text=="$100","fixed price");
 increment.Value=20;
 mode.Value="Custom";PurchaseManager.Instance=new PurchaseManager();ShopRefresh.Tick();check(s.refreshes==3,"custom");
 s.refreshes=0;ShopRefresh.Tick();check(click()&&s.refreshes==0,"no reset");
 mode.Value="Paid";s.money=200;price.Value=50;
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;ShopRefresh.Tick();var hello=r.packet;
 PurchaseManager.Instance=new PurchaseManager();ShopRefresh.Tick();recv(hello);var state=r.packet;
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;price.Value=0;ShopRefresh.Tick();recv(state);ShopRefresh.Tick();
 check(p.refreshesText.text=="$50"&&!click()&&p.count==0,"guest");var ask=r.packet;
 PurchaseManager.Instance=new PurchaseManager();price.Value=50;ShopRefresh.Tick();recv(hello);
 recv(hello,3);
 var invalid=(byte[])ask.Clone();invalid[16]=0;recv(invalid);check(p.count==0,"stale price");recv(ask);
 var paid=r.packet;check(BitConverter.ToInt32(paid,16)==70,"broadcast next price");
 Time.unscaledTime+=3;p.refreshBTN.interactable=true;recv(ask,3);recv(ask);check(p.count==1&&s.money==150,"concurrent old quote and duplicate");
 price.Value=75;ShopRefresh.Tick();var changed=r.packet;
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;s.money=200;ShopRefresh.Tick();recv(state);recv(changed);recv(paid);recv(paid);ShopRefresh.Tick();
 check(s.money==150&&p.refreshesText.text=="$95","out of order");
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;ShopRefresh.Tick();recv(changed);check(s.money==150,"late join");
 check(p.refreshesText.text=="$95","late join price");
 PurchaseManager.Instance=new PurchaseManager();price.Value=50;increment.Value=20;s.money=300;
 ShopRefresh.Tick();check(!click()&&s.money==250,"first extra");
 Time.unscaledTime+=2;p.refreshBTN.interactable=true;s.refreshes=3;ShopRefresh.Tick();
 check(click()&&p.refreshesText.text=="x3"&&s.money==250,"native charges restored");
 s.refreshes=0;ShopRefresh.Tick();check(p.refreshesText.text=="$70"&&!click()&&s.money==180&&p.refreshesText.text=="$90","resume progression");
 Time.unscaledTime+=2;p.refreshBTN.interactable=true;CurrentDayManager.Instance.curDay++;ShopRefresh.Tick();
 check(p.refreshesText.text=="$50","new shift");
 increment.Value=10000;price.Value=10000;s.money=50000;ShopRefresh.Tick();recv(hello);var highStart=r.packet;
 check(!click()&&p.refreshesText.text=="$20000","price above input limit");
 Time.unscaledTime+=2;p.refreshBTN.interactable=true;check(!click()&&s.money==20000,"high price charge");var highEnd=r.packet;
 PurchaseManager.Instance=new PurchaseManager();r.IsServer=false;s.money=50000;ShopRefresh.Tick();recv(highStart);recv(highEnd);ShopRefresh.Tick();
 check(s.money==20000&&p.refreshesText.text=="$30000","high price guest sync");
 plugin.Unload();
 }
}
'@)
[TestShop]::Run()
'Standalone simulation OK'
