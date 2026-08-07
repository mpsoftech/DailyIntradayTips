# Implementation Plan - Dynamic Tip View Counts

This plan implements dynamic view tracking for stock tips. The hardcoded '1.2K' will be replaced with actual view counts from Firestore, which will increment when a user views a tip on the Home or Tips screen.

## User Review Required

> [!IMPORTANT]
> To prevent excessive writes and artificial inflation of view counts, I will implement session-level tracking. A view will only be counted once per tip per app session.

## Proposed Changes

### [Core Models]

#### [MODIFY] [tip.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/models/tip.dart)
- Add `int views` field.
- Add `String get formattedViews` helper for 'K'/'M' formatting.

### [Network Services]

#### [MODIFY] [market_data_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/network/market_data_service.dart)
- Add `incrementTipViews(String symbol)` to update Firestore using `FieldValue.increment(1)`.

### [Providers]

#### [NEW] [view_tracker_provider.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/providers/view_tracker_provider.dart)
- Create `viewedTipsProvider` to track which tips have been "seen" in the current session.

### [UI Components]

#### [MODIFY] [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart)
- Replace hardcoded '1.2K' with `tip.views`.
- Add logic to trigger view increment when the Top Pick is displayed.

#### [MODIFY] [tips_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/tips/tips_screen.dart)
- Replace hardcoded '1.2K' with `tip.views`.
- Add logic to trigger view increment when a tip card is built in the list.

## Verification Plan

### Manual Verification
1. Launch the app and note the view count of the Top Pick on the Home screen.
2. Navigate to the Tips screen and back to Home.
3. Verify the count has increased (if it was the first time viewing in that session).
4. Verify that subsequent views of the same tip in the same session do not increase the count further.
