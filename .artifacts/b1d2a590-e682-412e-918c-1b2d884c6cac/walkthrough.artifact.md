# Walkthrough - Prevent Sorting "Jump" on Update

I have updated the logic to ensure that updating a tip doesn't cause it to "jump" to the top of the list or cause the screen to scroll away.

## Changes Made

### 1. Preserved Sorting Order
I reverted the change that forced tips to move to the top when updated. Now, when you edit a tip or mark a target as achieved, it will **stay in its original chronological position** in the list.

#### [tips_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/tips/tips_screen.dart)
```diff
- 'updatedAt': DateTime.now().millisecondsSinceEpoch,
+ 'updatedAt': existingTip?.updatedAt ?? DateTime.now().millisecondsSinceEpoch,
```

#### [market_data_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/network/market_data_service.dart)
```diff
   final updateData = {
     'targetDone': isDone,
-    'updatedAt': DateTime.now().millisecondsSinceEpoch,
   };
```

### 2. Maintained Scroll Stability
I kept the `PageStorageKey` on the `ListView`. This ensures that even when the data refreshes, your scroll position is preserved, and you won't see any "jumping" of the screen.

## Verification Results
- **No List Jump**: Edited tips now stay in their original place.
- **No Screen Jump**: The screen stays at your current scroll position during updates.
- **Consistent sorting**: The list remains sorted by creation date, not by "last updated" time.
