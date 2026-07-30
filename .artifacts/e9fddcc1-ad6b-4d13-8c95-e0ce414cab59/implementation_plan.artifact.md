# Implementation Plan - Integrate Logo into App and Notifications

The user wants to use a specific logo image in the app. Based on the request "sent on app", this likely includes both the app's visual identity (Splash Screen) and push notifications.

## User Review Required

> [!IMPORTANT]
> To include an image in push notifications, FCM requires a **public URL**.
> 1. Please provide a public URL for the logo image.
> 2. Confirm if you also want this logo to be used on the **Splash Screen** instead of the current "DIT" text.

## Proposed Changes

### [Cloud Functions]

#### [MODIFY] [index.js](file:///Users/mpcreative/development/DailyIntradayTips/functions/index.js)
Update the notification payloads to include the `image` field using the provided URL.
- Add `image` to the common `notification` block.
- Add `imageUrl` to the `android.notification` block.
- Add `image` to `apns.fcm_options`.

### [Flutter App]

#### [NEW] `assets/images/logo.png`
Place the logo image in the project assets (once provided/uploaded).

#### [MODIFY] [pubspec.yaml](file:///Users/mpcreative/development/DailyIntradayTips/pubspec.yaml)
Register the new logo asset.

#### [MODIFY] [splash_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/splash/splash_screen.dart)
Replace the text-based logo ("DIT") with an `Image.asset('assets/images/logo.png')`.

## Verification Plan

### Automated Tests
- Deploy Cloud Functions and verify they fire correctly with the new image field.
- Build the Flutter app and verify the Splash Screen displays the logo.

### Manual Verification
1. Open the app and verify the new Splash Screen logo.
2. Trigger a notification (e.g., add a News item) and verify the image appears in the notification drawer.
