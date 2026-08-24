# Fix Bottom Overflow (1.0 pixels) in Web UI

The user is reporting a "Bottom overflowed by 1.0 pixels" error in the web UI. This is a common rounding issue in Flutter Web, often triggered by `IntrinsicHeight` or tight `Column` layouts when content size calculations result in fractional values.

## User Review Required

> [!IMPORTANT]
> I will be removing `IntrinsicHeight` from the horizontal tips row in the Home screen, as it is a common cause of such precision errors on the web. This may cause cards to have slightly different heights if their content differs significantly.

## Proposed Changes

### Home Screen Fixes

#### [MODIFY] [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart)
- Remove the `IntrinsicHeight` widget wrapping the horizontal tips `Row`. This widget is expensive and prone to 1px rounding errors on the web.
- The `TipCard` is already self-contained with a `MainAxisSize.min` column, so it will render correctly without it.

### UI Robustness

#### [MODIFY] [tip_card.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/shared/widgets/tip_card.dart)
- Wrap the main `Column` content in a `SingleChildScrollView` with `physics: NeverScrollableScrollPhysics()` OR simply ensure it has a tiny bit of vertical breathing room to absorb rounding differences.
- Actually, I will add `Clip.antiAlias` to the main `Container` to prevent sub-pixel bleeding.

#### [MODIFY] [home_shell.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_shell.dart)
- Ensure the `BottomNavigationBar` labels have a consistent `TextStyle` with a fixed `height` to prevent vertical shifts.

## Verification Plan

### Automated Tests
- N/A (UI visual issue)

### Manual Verification
- Run the app in Chrome (`flutter run -d chrome`).
- Resize the browser window to various sizes to see if the "Bottom overflowed" error appears at the bottom of the tips list or the navigation bar.
- Verify the `TipCard` looks consistent on the Home screen.
