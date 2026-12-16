# ShopRefresh 商店刷新

[English](README.md) · [更新日志](CHANGELOG.md)

原版次数用完后，继续点商店的刷新按钮即可购买刷新。默认首次从店铺公共余额扣除 **$50**，每成功额外刷新一次，下次价格增加 **$20**。房主和所有队友需要安装相同版本，**无需 Overtime**。

## 安装

使用模组管理器时，安装 ShopRefresh 和它列出的依赖即可。

手动安装时，请先退出游戏，安装 [BepInEx IL2CPP 6.0.788](https://thunderstore.io/c/shift-at-midnight/p/BepInEx/BepInExPack_IL2CPP/)、[ShiftAtMidnightLocalizationAPI 1.0.0](https://thunderstore.io/c/shift-at-midnight/p/Ice_Box_Studio_SAM/ShiftAtMidnightLocalizationAPI/) 和 [ModSettingsMenu 1.1.0](https://thunderstore.io/c/shift-at-midnight/p/Ice_Box_Studio_SAM/ModSettingsMenu/)。将压缩包里的 `BepInEx` 文件夹复制到 `ShiftAtMidnight.exe` 所在目录，合并同名文件夹。

启动后在 BepInEx 日志里看到 `ShopRefresh loaded` 即表示加载成功。

## 房主设置

进入 **模组设置 → ShopRefresh → 刷新模式**。设置和提示跟随游戏语言，请将 `ShopRefresh.Localization.json` 与模组 DLL 放在同一目录。队友修改本地设置只影响自己当房主时的房间。

在价格或次数框中直接输入整数，点击输入框外即可保存。价格只填数字，不加美元符号或逗号。

点击某项旁边的 **恢复默认** 只会重置这一项。四项默认值分别为「用完后购买」、基础价 $50、每次涨价 $20、自定义次数 3 次。重置设置会保留本班已累计的额外刷新次数。

| 刷新模式 | 规则 |
| --- | --- |
| 用完后购买（默认） | 先用完原版次数，再按显示的价格购买。额外刷新基础价格和每次涨价金额均可设为 0 至 10000 美元。 |
| 原版 | 原版次数用完即止。 |
| 自定义次数 | 每班开始时设置 0 至 999 次，默认 3 次，用完即止。 |
| 无限刷新 | 无需付费，可持续刷新。 |

全房间共用额外刷新次数，每班开始时清零。新获得的原版次数也会优先使用，且不影响涨价进度。房主中途修改设置时，按本班已成功额外刷新的次数重新计算下次价格。

每次涨价金额设为 0 即固定价格。基础价为 0、涨价金额为 20 时，首次免费，之后依次为 $20、$40，以此类推。两项都设为 0 即始终免费。

配置文件位于 `BepInEx/config/CQMHV.ShiftAtMidnight.ShopRefresh.cfg`。

已在 Windows x64 游戏 1.0.3 上验证启动。联机逻辑经过模拟测试，实际多人联机及其他游戏版本尚未验证。

[构建说明](BUILD.md) · [AGPL-3.0-only](LICENSE)
