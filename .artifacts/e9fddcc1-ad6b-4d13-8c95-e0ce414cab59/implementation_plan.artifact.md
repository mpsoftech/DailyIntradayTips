# Implementation Plan - Fix FCM Payload Structure

The recently deployed Cloud Functions are failing because the `sound` field is incorrectly placed inside the generic `notification` object. In FCM v1, `sound` must be specified within platform-specific configurations (Android and APNs).

## User Review Required

> [!NOTE]
> This change only affects the Cloud Functions code and does not require any changes to the Flutter app.

## Proposed Changes

### [Cloud Functions]

#### [MODIFY] [index.js](file:///Users/mpcreative/development/DailyIntradayTips/functions/index.js)
Update all 4 notification functions (`ontipcreated`, `ontrustboxcreated`, `onspecialtipsreviewcreated`, `onnewscreated`) to:
1. Remove `sound: "default"` from the `notification` block.
2. Add an `android` block with `notification: { sound: "default" }`.
3. Add an `apns` block with `payload: { aps: { sound: "default" } }`.

## Verification Plan

### Automated Tests
- Run `firebase deploy --only functions` to redeploy the corrected triggers.
- Check Cloud Functions logs in the Firebase Console to ensure no more "Invalid JSON payload" errors occur when triggers fire.

### Manual Verification
1. Trigger one of the functions (e.g., by adding a Tip in the app).
2. Confirm the notification is delivered to a device with sound.
