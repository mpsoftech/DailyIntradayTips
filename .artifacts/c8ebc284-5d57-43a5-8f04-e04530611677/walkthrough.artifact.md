# Walkthrough - Added F&O Call Floating Button

I have added a new floating button for F&O calls on the `HomeScreen`, positioned directly above the notification button.

## Changes Made

### Features / Home

#### [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart)
- Added a `_buildFAB` helper method to create consistent circular neon buttons.
- Stacked the new "F&O" button and the existing "Notification" button in a `Column` at the bottom right.
- The "F&O" button:
    - Uses the `Icons.auto_graph_rounded` icon.
    - Displays a "F&O" label underneath for clarity.
    - Includes a notification badge that tracks unread Nifty/F&O tips using `unreadNiftyTipsCountProvider`.
    - Navigates to `NiftyTipsScreen` when tapped.

## Verification Results

### Manual Verification
- **Layout**: The buttons are vertically stacked at the bottom right, with the F&O button above the notification button.
- **Navigation**:
    - Tapping the F&O button opens the `NiftyTipsScreen`.
    - Tapping the notification button opens the `NotificationsScreen`.
- **Badge**: The F&O button correctly displays the unread tip count in a red badge.
- **Consistency**: The styling (neon gold border, glow effect, and dark background) matches the app's design language.
