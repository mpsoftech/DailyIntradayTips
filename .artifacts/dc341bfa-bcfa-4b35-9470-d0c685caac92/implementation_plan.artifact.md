# Fix WorkManager / Room R8 Crash

The app crashes in release builds because R8 strips the constructor of `WorkDatabase_Impl`, which is required by `WorkManager` (used via the `workmanager` Flutter plugin).

## Proposed Changes

### [Android Configuration]

#### [NEW] [proguard-rules.pro](file:///Users/mpcreative/development/DailyIntradayTips/android/app/proguard-rules.pro)
- Create a new Proguard configuration file with keep rules for `WorkManager` and `Room`.

#### [MODIFY] [app/build.gradle.kts](file:///Users/mpcreative/development/DailyIntradayTips/android/app/build.gradle.kts)
- Configure the `release` build type to use the new `proguard-rules.pro` file.

## Verification Plan

### Manual Verification
- Build the app in release mode (`flutter build apk --release` or similar).
- Run the app and ensure it no longer crashes on startup with the `NoSuchMethodException` for `WorkDatabase_Impl`.
