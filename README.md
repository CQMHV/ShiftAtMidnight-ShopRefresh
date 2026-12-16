# ShopRefresh for Shift At Midnight

[简体中文](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/main/README.zh-CN.md) · [Changelog](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/main/CHANGELOG.md)

Keep using the shop's refresh button after the free rolls run out. By default, each extra refresh costs **$50 from the shared store balance**. The price appears in place of the remaining count. Insufficient funds leave the shop unchanged.

**Install the same version on every player's PC.** The host sets the rules. Guests can refresh the shop at the host's price. Overtime is optional.

## Install on Windows x64

- **Mod manager** — Install ShopRefresh in your Shift At Midnight profile with its dependencies.
- **Manual** — Close the game. Install [BepInEx IL2CPP 6.0.788](https://thunderstore.io/c/shift-at-midnight/p/BepInEx/BepInExPack_IL2CPP/), [ShiftAtMidnightLocalizationAPI 1.0.0](https://thunderstore.io/c/shift-at-midnight/p/Ice_Box_Studio_SAM/ShiftAtMidnightLocalizationAPI/) and [ModSettingsMenu 1.1.0](https://thunderstore.io/c/shift-at-midnight/p/Ice_Box_Studio_SAM/ModSettingsMenu/). Copy the ZIP's `BepInEx` folder into the folder containing `ShiftAtMidnight.exe`. Merge folders when prompted.

Verify that `BepInEx/plugins/ShopRefresh/ShopRefresh.dll` exists and the BepInEx log says `ShopRefresh loaded`.

## Host settings

Open **Mod Settings → 商店刷新 → 房主设置**. The in-game labels are in Simplified Chinese. Choose a mode under **刷新模式**.

Type a whole number in the price or count field and click outside it to save. Enter prices as digits only, without a dollar sign or commas.

| Mode | Effect |
| --- | --- |
| 用完后购买 | Keep vanilla rolls, then pay per refresh. Set 额外刷新价格 to $0–$10,000. Zero makes extra rolls free. |
| 原版 | Stop when vanilla rolls run out. |
| 自定义次数 | Set 每班初始刷新次数 to 0–999 before the shift starts. The default is 3. No paid rolls after that. |
| 无限刷新 | Keep refreshing for free. |

Guest settings only take effect when that player hosts. The config file is `BepInEx/config/CQMHV.ShiftAtMidnight.ShopRefresh.cfg`.

## Verification and source

Startup verified on Shift At Midnight 1.0.3. Multiplayer checks use simulated peers. Live multiplayer and other game builds remain unverified.

[Source and build instructions](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/main/BUILD.md) · [AGPL-3.0-only](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/main/LICENSE)
