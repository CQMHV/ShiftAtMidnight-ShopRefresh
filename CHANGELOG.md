# Changelog

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.1.0] - 2026-12-17

### Added

- Reset individual host settings without changing the other options or clearing the current shift's extra refresh count.
- Hosts can set a price increase per successful extra refresh. The default price rises from $50 to $70, then $90. The whole team shares the count until the next shift. Set the increase to $0 for a fixed price.

### Changed

- All players must update together. The multiplayer message now tracks cumulative spending with a 64-bit value.
- Settings, mode options and shop alerts follow all nine game languages. Keep `ShopRefresh.Localization.json` beside the plugin DLL.
- Configuration keys and mode values now use fixed English identifiers. Previous settings do not carry over. Check the host settings before starting a shift.

## [1.0.1] - 2026-12-17

### Changed

- Hosts can now type the extra refresh price ($0–$10,000) and the initial refresh count (0–999) directly in Mod Settings → 商店刷新 → 房主设置. Click outside the field to save.
- Existing values are preserved. The mode selector stays a dropdown.

## [1.0.0] - 2026-12-17

### Added

- Keep refreshing the shop at $50 per roll after the original allowance runs out. The host can set the price to zero for free extra rolls.
- Choose vanilla, paid, fixed-count or unlimited refreshes in Mod Settings → 商店刷新.
- Share the host's price and store expenses over Fusion. The host checks the balance and rejects stale requests.

### Installation

Install ShopRefresh and its dependencies on **every player's PC**. Overtime is optional. The menu uses Simplified Chinese. See the [installation guide and English menu key](https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/blob/v1.0.0/README.md).

Startup verified on Windows x64 with game version 1.0.3. Multiplayer tests used simulated peers. Live multiplayer and other game versions remain unverified.

[Unreleased]: https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/compare/v1.0.1...v1.1.0
[1.0.1]: https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/CQMHV/ShiftAtMidnight-ShopRefresh/releases/tag/v1.0.0
