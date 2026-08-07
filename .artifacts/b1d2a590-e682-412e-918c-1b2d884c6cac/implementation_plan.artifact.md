# Implementation Plan - Prevent Sorting "Jump" on Update

The user wants to prevent the tip from "jumping" (moving to the top of the list) when it is updated. We will revert the timestamp refresh logic while keeping the scroll preservation fix.

## Proposed Changes

### Network Services

#### [MODIFY] [market_data_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/network/market_data_service.dart)
- Revert `updateTipTargetStatus` to only update `targetDone`, preserving the original `updatedAt` timestamp.

### Tips Feature

#### [MODIFY] [tips_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/tips/tips_screen.dart)
- In `_showAddTipDialog`, revert the `updatedAt` field to preserve the `existingTip?.updatedAt` value.

## Verification Plan

### Manual Verification
1.  Open Tips Screen and scroll to a tip.
2.  Edit the tip or toggle "Target Achieved".
3.  Verify:
    - The tip **stays in its chronological position** relative to other tips in the same section.
    - The **scroll position is maintained** (no screen jump).
