# Implementation Plan: Fix Early Runtime Crash on Web

The "Uncaught Error" in `main.dart.js` indicates a crash occurring during the app's initialization phase. The primary suspects are plugin constructors being called on an unsupported platform (Web) before the UI can render.

## Proposed Changes

### 1. Robust `NotificationService` (Lazy Initialization)
- Move `FirebaseMessaging.instance` and `FlutterLocalNotificationsPlugin()` into lazy-loaded fields or initialize them only inside `init()` if `!kIsWeb`.
- This prevents the constructors from running on web during the static initialization of the `instance`.

### 2. Guard Topic Subscriptions
- Explicitly check `!kIsWeb` before calling `subscribeToTopic` or `unsubscribeFromTopic`, as these are known to fail on web.

### 3. Global Error Handling in `main.dart`
- Add `FlutterError.onError` and `PlatformDispatcher.instance.onError` to catch and log errors to the console, which might help identify the exact cause if it happens again.

### 4. Build Configuration
- Switch to the `html` web renderer to rule out CanvasKit loading issues.

## Execution Steps

1.  **Modify `lib/core/services/notification_service.dart`**:
    - Change plugin fields to `late`.
    - Initialize only if `!kIsWeb`.
    - Guard topic methods.
2.  **Modify `lib/main.dart`**:
    - Add global error listeners.
    - Improve initialization log visibility.
3.  **Re-deploy**: Run `flutter build web --release --web-renderer html` and deploy.

## Verification Plan

### Manual Verification
- Deploy and check if the website loads past the white screen.
- Verify that the browser console shows "Application started" and any caught errors instead of a JS crash.
