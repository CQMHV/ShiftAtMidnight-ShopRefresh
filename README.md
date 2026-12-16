# ShopRefresh for Shift At Midnight

[Simplified Chinese](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/main/README.zh-CN.md) · [Changelog](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/main/CHANGELOG.md)

Keep using the shop's refresh button after the regular rolls run out. The first extra refresh costs **$50** from the shared store balance. Each successful extra refresh adds **$20** to the next price by default. The button shows the next price.

**Install the same version on every player's PC.** The host sets the rules. Guests can refresh the shop at the host's price. Overtime is optional.

## Install on Windows x64

- **Mod manager** — Install ShopRefresh in your Shift At Midnight profile with its dependencies.
- **Manual** — Close the game. Install [BepInEx IL2CPP 6.0.788](https://thunderstore.io/c/shift-at-midnight/p/BepInEx/BepInExPack_IL2CPP/), [ShiftAtMidnightLocalizationAPI 1.0.0](https://thunderstore.io/c/shift-at-midnight/p/Ice_Box_Studio_SAM/ShiftAtMidnightLocalizationAPI/) and [ModSettingsMenu 1.1.0](https://thunderstore.io/c/shift-at-midnight/p/Ice_Box_Studio_SAM/ModSettingsMenu/). Copy the ZIP's `BepInEx` folder into the folder containing `ShiftAtMidnight.exe`. Merge folders when prompted.

Verify that `BepInEx/plugins/ShopRefresh/ShopRefresh.dll` exists and the BepInEx log says `ShopRefresh loaded`.

## Host settings

Open **Mod Settings → ShopRefresh → Refresh mode**. Settings and alerts follow the game language. Keep `ShopRefresh.Localization.json` next to the plugin DLL.

Type a whole number in the price or count field and click outside it to save. Enter prices as digits only, without a dollar sign or commas.

Use **Reset** beside a setting to restore just that setting. The defaults are **Pay after free refreshes**, **$50** base price, **$20** increase and **3** starting refreshes in custom mode. Resetting a setting keeps the current shift's extra refresh count.

| Mode | Effect |
| --- | --- |
| Pay after free refreshes | Use regular rolls first. Set **Base refresh price** and **Price increase** independently from $0 to $10,000. |
| Game default | Stop when vanilla rolls run out. |
| Custom limit | Set **Starting refreshes per shift** to 0–999 before the shift starts. The default is 3. No paid rolls after that. |
| Unlimited | Keep refreshing for free. |

Everyone shares one extra refresh count per shift. The price resets at the start of each shift. Regular rolls, including newly acquired ones, always come first and leave the price unchanged. Changing either setting recalculates the next price using the current count.

Set the increase to $0 for a fixed price. With a $0 base and a $20 increase, the first extra refresh is free, then $20, $40 and so on. Set both to $0 to keep all extras free.

Guest settings only take effect when that player hosts. The config file is `BepInEx/config/CQMHV.ShiftAtMidnight.ShopRefresh.cfg`.

## Verification and source

Startup verified on Shift At Midnight 1.0.3. Multiplayer checks use simulated peers. Live multiplayer and other game builds remain unverified.

[Source and build instructions](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/main/BUILD.md) · [AGPL-3.0-only](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/main/LICENSE)
