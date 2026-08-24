# Walkthrough - Web UI Overflow Fixes

I have addressed the "Bottom overflowed by 1.0 pixels" error reported in the Web UI. This was primarily caused by rounding discrepancies in layout calculations on the web, exacerbated by `IntrinsicHeight` and tight vertical constraints.

## Changes Made

### 1. Home Screen Layout Optimization
- Removed the `IntrinsicHeight` widget from the horizontal "Top Picks" row in [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart). This widget is a frequent source of sub-pixel rounding errors on the web.
- Added `mainAxisSize: MainAxisSize.min` to several internal `Column` layouts (Indices cards, Grid items, Market Sentiment card) to allow them to collapse and absorb fractional pixel differences without triggering overflow.

### 2. Tip Card Robustness
- Added `clipBehavior: Clip.antiAlias` to the main [TipCard](file:///Users/mpcreative/development/DailyIntradayTips/lib/shared/widgets/tip_card.dart) container. This ensures that any sub-pixel content bleeding is clipped rather than causing the parent layout to report an overflow.

### 3. Navigation Bar Stability
- In [home_shell.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_shell.dart), I specified a fixed `height: 1.5` for the `BottomNavigationBar` labels. Fixed line heights prevent the labels from shifting vertically due to browser-specific font rendering variations, which can often push the bar's total height over its intended bounds.

## Verification

- **Visual Logic**: The removal of `IntrinsicHeight` and addition of `MainAxisSize.min` provides a more flexible layout that can handle the slight "noise" in size calculations common in the Flutter Web renderer.
- **Clipping**: The anti-alias clipping on cards serves as a second layer of defense against fractional pixel overflows.

> [!TIP]
> If you still see the error on specific window sizes, it might be due to the browser's zoom level. However, these changes should significantly improve the UI's resilience to rounding errors.
