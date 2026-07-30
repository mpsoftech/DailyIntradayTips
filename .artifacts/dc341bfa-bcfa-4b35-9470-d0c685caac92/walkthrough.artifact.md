# Fix for Crashlytics and WorkManager R8 Crashes

This walkthrough covers the fixes for two separate crashes:
1.  **Crashlytics Build ID Missing**: Fixed by applying the Crashlytics Gradle plugin.
2.  **WorkManager / Room NoSuchMethodException**: Fixed by adding Proguard keep rules for WorkManager and Room databases.

## Changes Made

### [Android App Configuration]

#### [build.gradle.kts](file:///Users/mpcreative/development/DailyIntradayTips/android/app/build.gradle.kts)
- Applied `id("com.google.firebase.crashlytics")` in the `plugins` block.
- Updated Firebase BoM version to `34.16.0`.
- Configured the `release` build type to use `proguard-rules.pro`.

#### [NEW] [proguard-rules.pro](file:///Users/mpcreative/development/DailyIntradayTips/android/app/proguard-rules.pro)
- Added rules to keep constructors for `WorkDatabase_Impl` and other `RoomDatabase` subclasses.
- Added rules to prevent stripping of WorkManager services and receivers.

```diff
# release build type in build.gradle.kts
         release {
             signingConfig = signingConfigs.getByName("debug")
             buildConfigField("Boolean", "IS_LIVE", "true")
+            proguardFiles(
+                getDefaultProguardFile("proguard-android-optimize.txt"),
+                "proguard-rules.pro"
+            )
         }
```

## Verification

1.  **Crashlytics**: Run the app and ensure the "build ID is missing" error is gone.
2.  **WorkManager**: Build the app in **release mode** (`flutter build apk --release`).
    - The crash `java.lang.NoSuchMethodException: androidx.work.impl.WorkDatabase_Impl.<init> []` should no longer occur on startup.
