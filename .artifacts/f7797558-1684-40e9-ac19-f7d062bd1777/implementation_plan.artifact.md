# Implementation Plan - Fix FirebaseAuth Crash on iOS

The app is crashing in `PhoneAuthProvider` on iOS because the `Info.plist` is missing required configuration for Firebase Phone Authentication (specifically URL Schemes for reCAPTCHA) and `FirebaseOptions` are incomplete. Additionally, the previous minimal `Info.plist` stripped out required permission descriptions for various plugins.

## User Review Required

> [!IMPORTANT]
> To fully fix the Phone Auth crash, you need to provide the `REVERSED_CLIENT_ID` from your `GoogleService-Info.plist`. It should look like `com.googleusercontent.apps.110659028570-xxxxxxxxxxxxxxxxxxxxxxxx`.

## Proposed Changes

### iOS Configuration

#### [MODIFY] [Info.plist](file:///Users/mpcreative/development/DailyIntradayTips/ios/Runner/Info.plist)
- Add `CFBundleURLTypes` with a placeholder for `REVERSED_CLIENT_ID`.
- Restore missing usage descriptions for:
    - Camera (`NSCameraUsageDescription`)
    - Photo Library (`NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`)
    - Microphone (`NSMicrophoneUsageDescription`)
- Add `FirebaseAppDelegateProxyEnabled` set to `NO` (standard for Flutter Firebase Auth to handle APNs manually or via reCAPTCHA).

#### [MODIFY] [firebase_options.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/firebase_options.dart)
- Add `iosClientId` to the `ios` `FirebaseOptions` once the value is provided.

#### [MODIFY] [GoogleService-Info.plist](file:///Users/mpcreative/development/DailyIntradayTips/ios/Runner/GoogleService-Info.plist)
- Add missing `CLIENT_ID` and `REVERSED_CLIENT_ID` keys once the value is provided.

## Verification Plan

### Automated Tests
- Run `flutter build ios --no-codesign --config-only` to ensure the plist is valid.

### Manual Verification
- Deploy to the iOS device and verify that `verifyPhoneNumber` no longer causes a crash.
- Verify that features requiring permissions (e.g., Image Picker) show the correct descriptions.
