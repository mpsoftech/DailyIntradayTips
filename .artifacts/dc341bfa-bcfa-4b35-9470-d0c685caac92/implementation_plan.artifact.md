# Implementation Plan - Dependency Update Fixes

The project has undergone a significant dependency update which resulted in build failures. The main issues identified are:
1. **Gradle Compatibility**: AGP 9.3.1 requires Gradle 9.5.0. (Fixed by updating `gradle-wrapper.properties`).
2. **Kotlin Plugin Missing in Subprojects**: AGP 9+ skipped Kotlin plugin application in some plugins (e.g., `jni`), causing `kotlin {}` block to fail. (Fixed by root `subprojects` override).
3. **Corrupted Dependency Coordinates**: Many Firebase and Kotlin dependencies in subprojects have lost their artifact names (e.g., `com.google.firebase:26.4.1` instead of `com.google.firebase:firebase-firestore:26.4.1`).
4. **Compile SDK Mismatch**: Subprojects are compiled against API 33 but use libraries requiring API 34-37.

## Proposed Changes

### Build Configuration

#### [MODIFY] [build.gradle.kts](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/build.gradle.kts)
- Force `compileSdk 37` for all subprojects.
- Ensure `org.jetbrains.kotlin.android` is applied to all Android subprojects.

### Dependency Fixes (Subprojects)

I will restore the missing artifact names in the following files:
- [MODIFY] [cloud_firestore build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/cloud_firestore-6.7.1/android/build.gradle)
- [MODIFY] [firebase_analytics build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/firebase_analytics-12.4.5/android/build.gradle)
- [MODIFY] [firebase_auth build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/firebase_auth-6.5.6/android/build.gradle)
- [MODIFY] [firebase_core build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/firebase_core-4.12.1/android/build.gradle)
- [MODIFY] [firebase_crashlytics build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/firebase_crashlytics-5.2.6/android/build.gradle)
- [MODIFY] [firebase_database build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/firebase_database-12.4.6/android/build.gradle)
- [MODIFY] [firebase_messaging build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/firebase_messaging-16.4.3/android/build.gradle)
- [MODIFY] [firebase_remote_config build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/firebase_remote_config-6.5.5/android/build.gradle)
- [MODIFY] [firebase_storage build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/firebase_storage-13.4.5/android/build.gradle)
- [MODIFY] [in_app_review build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/in_app_review-2.0.12/android/build.gradle)
- [MODIFY] [workmanager_android build.gradle](file:///Users/mpcreative/.pub-cache/hosted/pub.dev/workmanager_android-0.9.0+2/android/build.gradle)

## Verification Plan

### Automated Tests
- Run `gradle_assemble_all` to verify the build.
- Run `gradle_sync` to ensure IDE synchronization.
