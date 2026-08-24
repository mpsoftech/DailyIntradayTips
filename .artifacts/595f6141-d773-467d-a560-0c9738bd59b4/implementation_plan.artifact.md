# Implementation Plan - Conditional Notification Navigation

The goal is to implement specific navigation when a user clicks on a notification.
- **F&O / Special Tips Notifications**: Open `NiftyTipsScreen`.
- **IPO Notifications**: Open `IpoScreen` (Index 1 of `HomeShell`).

## Proposed Changes

### Core Services

#### [MODIFY] [notification_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/services/notification_service.dart)
- Add a `StreamController<RemoteMessage> _clickController` and a public `clickStream`.
- Update `init()`:
    - Pass `onDidReceiveNotificationResponse` to `_localNotifications.initialize` to handle foreground notification clicks.
    - Add `FirebaseMessaging.onMessageOpenedApp.listen` to handle background/terminated notification clicks.
- Update `_showLocalNotification()` to include the notification data as a JSON payload so it can be retrieved on click.

### Home Feature

#### [MODIFY] [home_shell.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_shell.dart)
- Listen to `NotificationService.instance.clickStream` in `initState`.
- Implement navigation logic:
    - If `title` or `body` contains "IPO" -> `setState(() => _index = 1)`.
    - If `title` or `body` contains "Special Tips" or "F&O Tip" -> `Navigator.push` to `NiftyTipsScreen`.
    - Ensure it handles cases where the app is already open or opened from a terminated state.

## Verification Plan

### Manual Verification
1.  **F&O Notification**:
    - Trigger a notification with title "F&O Tip" or "Special Tips".
    - Click the notification.
    - Verify `NiftyTipsScreen` opens.
2.  **IPO Notification**:
    - Trigger a notification with title "IPO Update".
    - Click the notification.
    - Verify the app switches to the "Ipo" tab (index 1).
3.  **App State Verification**:
    - Test while app is in Foreground.
    - Test while app is in Background.
    - Test while app is Terminated (if possible via ADB).

## Open Questions
- Should "F&O Tip" notifications go to `TipsScreen` instead of `NiftyTipsScreen`? The user said "open niftScreen", but `TipsScreen` handles standard "Stock Market Tips" which includes F&O in some apps. I will follow "niftScreen" (NiftyTipsScreen) as requested.
