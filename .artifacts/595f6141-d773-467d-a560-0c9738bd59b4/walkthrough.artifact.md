# Walkthrough - Conditional Notification Navigation

I have implemented a dynamic navigation system that opens specific screens based on the content of the notification clicked by the user.

## Changes

### 1. Enhanced Notification Service
In [notification_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/services/notification_service.dart), I added:
- **Click Stream**: A stream that emits the notification payload whenever a user taps on a notification (foreground, background, or terminated).
- **Termination Support**: Added `getInitialMessage` handling to ensure notifications that open a closed app are still processed.
- **Payload Encoding**: Local notifications now encode their title, body, and data into a JSON string to ensure full context is available on tap.

### 2. Intelligent Navigation in Home Shell
In [home_shell.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_shell.dart), I implemented:
- **Click Listener**: The app now listens for notification clicks as soon as the main shell is loaded.
- **Content-Based Routing**:
    - **IPO Notifications**: Automatically switches the bottom navigation to the **IPO** tab.
    - **F&O / Special Tips Notifications**: Automatically pushes the **Nifty Tips Screen** onto the navigation stack.
- **Cold Start Support**: Added a check for "pending" notification data that might have been received while the app was starting up.

## Verification Plan

### Manual Verification
1.  **F&O Notification**: Click a notification with "F&O Tip" in the title/body. The app should open the **Nifty Tips** screen.
2.  **IPO Notification**: Click a notification with "IPO" in the title/body. The app should switch to the **IPO** tab.
3.  **Background/Terminated**: Verify that these navigations work even if the app was closed when the notification was clicked.

render_diffs(file:///Users/mpcreative/development/DailyIntradayTips/lib/core/services/notification_service.dart)
render_diffs(file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_shell.dart)
