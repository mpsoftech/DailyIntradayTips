# Implementation Plan - WhatsApp Style Chat UI for NiftyTipsScreen

The goal is to update the `NiftyTipsScreen` chat list to behave and look more like WhatsApp. This includes reversing the scroll direction (anchored to the bottom) and refining the chat bubble UI.

## Proposed Changes

### 1. Networking Layer - `ApiClient`
#### [MODIFY] [api_client.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/network/api_client.dart)
- Update `getSpecialTipsReviewStream` to sort by `date` in **descending** order. This ensures the latest messages are at the beginning of the list (index 0).

### 2. Nifty Tips Screen
#### [MODIFY] [nifty_tips_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/nifty_tips/nifty_tips_screen.dart)
- Update `ListView.builder`:
    - Set `reverse: true`.
    - Items will now grow from the bottom up.
- Update `_buildChatList` logic:
    - `index 0` is now the latest message at the bottom.
    - Update `showDateDivider` logic to compare `items[index]` with `items[index + 1]` (the message chronologically before it).
- Update `_buildChatBubble`:
    - Move the time text to the bottom right of the message text inside the bubble (WhatsApp style).
    - Adjust bubble border radius and padding for a cleaner look.
    - Remove the redundant "Admin" text header if unnecessary, or style it better.
- Update `_scrollToBottom`:
    - With `reverse: true`, the "bottom" (latest message) is actually at offset 0.
    - We might not even need explicit scrolling anymore as `reverse: true` handles the "stickiness" to the bottom.

## Verification Plan

### Manual Verification
1. Open the Nifty Tips screen.
2. Verify the list starts at the bottom showing the latest messages.
3. Verify that sending a new message automatically appears at the bottom without jumping.
4. Check that date dividers are correctly placed above the first message of each day.
5. Verify the new bubble UI (time alignment, spacing).
