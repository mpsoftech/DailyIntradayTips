# Fix Crashlytics Build ID Missing Error

The application is crashing with `java.lang.IllegalStateException: The Crashlytics build ID is missing`. This happens because the Firebase Crashlytics Gradle plugin is not applied in the Android build configuration, even though the `firebase_crashlytics` Flutter package is being used.

## Proposed Changes

### Android Build Configuration

#### [MODIFY] [settings.gradle.kts](file:///Users/mpcreative/development/DailyIntradayTips/android/settings.gradle.kts)
- Add the `com.google.firebase.crashlytics` plugin to the `plugins` block.

#### [MODIFY] [build.gradle.kts](file:///Users/mpcreative/development/DailyIntradayTips/android/app/build.gradle.kts)
- Apply the `com.google.firebase.crashlytics` plugin.
- Add the `firebase-crashlytics` dependency to the `dependencies` block.

## Verification Plan

### Automated Tests
- Run `./gradlew :app:assembleDebug` to ensure the build completes successfully and the Crashlytics plugin generates the build ID.

### Manual Verification
- Deploy the app to a device/emulator and verify that it no longer crashes on startup with the `FirebaseInitProvider` error.
