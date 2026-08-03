# Implementation Plan - Fix Build Failure, Upgrade Dependencies, and Update App Names

This plan addresses the build failure caused by a malformed `google-services.json`, upgrades the Android Gradle Plugin and Kotlin versions as recommended by Flutter, and updates the application names for different build flavors.

## User Review Required

> [!IMPORTANT]
> I am reconstructing the `google-services.json` entry for `com.mpcreativesoftware.dit.dev`. Please verify that the `mobilesdk_app_id` and other service-specific details are correct for this environment if you have the original file from Firebase.

## Proposed Changes

### Android Build Configuration

#### [MODIFY] [google-services.json](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/app/google-services.json)
- Fix the malformed client entry for `com.mpcreativesoftware.dit.dev`. I will wrap the existing OAuth client information into a proper `client` structure with `client_info`.

#### [MODIFY] [settings.gradle.kts](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/settings.gradle.kts)
- Upgrade AGP version from `8.9.1` to `8.11.1`.
- Upgrade Kotlin version from `2.1.0` to `2.2.20`.

#### [MODIFY] [build.gradle.kts (app)](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/app/build.gradle.kts)
- Update `productFlavors` to set the app name:
    - `live`: Change `app_name` from "DIT Live" to "DIT".
    - `dev`: Ensure `app_name` is "DIT Dev" (as requested).

### iOS Configuration

#### [MODIFY] [Info.plist](file:///Users/mpcreative/development/flutter_project/dit_flutter/ios/Runner/Info.plist)
- Update `CFBundleDisplayName` from "Flutter Demo" to "DIT". (Note: If you need flavor-specific names on iOS, we can set up build configurations later).

## Verification Plan

### Automated Tests
- Run `flutter build apk --flavor dev` to verify the `dev` build fix and app name.
- Run `flutter build apk --flavor live` to verify the `live` build and app name.

### Manual Verification
- Deploy to a device/emulator to confirm the launcher icon label is "DIT" for the live version and "DIT Dev" for the dev version.
- Confirm that the AGP and Kotlin version warnings no longer appear in the build output.
