# Implementation Plan - Fix Build Failure (Missing Platform SDK 37)

The build is failing because several Flutter plugins (e.g., `in_app_review`, `sqflite_android`, `jni_flutter`) are configured to use `compileSdk = 37`, but the local Android SDK only contains platforms `android-35`, `android-36`, `android-37.0`, and `android-37.1`. Gradle cannot find a platform matching exactly `android-37`.

The app itself is configured to use `compileSdk = 35`.

## Proposed Changes

### Build Configuration

#### [MODIFY] [android/build.gradle.kts](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/build.gradle.kts)
- Add a `subprojects` block to force all modules (including plugins) to use `compileSdk = 35` and `targetSdk = 35`. This ensures compatibility with the installed SDK platforms.

#### [MODIFY] [android/app/build.gradle.kts](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/app/build.gradle.kts)
- Update `targetSdk` to explicitly use `35` instead of `flutter.targetSdkVersion` to avoid any dynamic resolution to `37`.

## Verification Plan

### Automated Tests
- Run `./gradlew assembleDebug` to verify that the project builds successfully without the "Platform SDK not found" error.

### Manual Verification
- None required, build success is the primary goal.
