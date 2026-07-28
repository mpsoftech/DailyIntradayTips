# Fix Warnings and Errors in `app/build.gradle.kts`

The goal is to resolve several warnings and a suspicious configuration in the `android/app/build.gradle.kts` file, primarily driven by the upgrade to Android Gradle Plugin (AGP) 9.3.1.

## User Review Required

> [!IMPORTANT]
> I am enabling `android.newDsl=true` and `android.builtInKotlin=true` in `gradle.properties`. This is the recommended configuration for AGP 9.0+ and resolves the deprecation warning on the `android {` block. This also means the `kotlin-android` plugin is no longer needed as a separate plugin application (AGP handles it).

## Proposed Changes

### [Component] Android Build Configuration

#### [MODIFY] [build.gradle.kts](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/app/build.gradle.kts)
- Change `compileSdkVersion("android-37.1")` to `compileSdk = 35`. `37.1` is likely a typo or an unsupported version (AGP 9.0 supports up to 36.1).
- Update `coreLibraryDesugaring` dependency `com.android.tools:desugar_jdk_libs` from `2.1.2` to `2.1.5`.
- Remove `TODO` for `applicationId` as it has been customized to `com.mpcreativesoftware.dit`.
- Remove `TODO` for `signingConfig` to clean up warnings, keeping the debug fallback for release builds as currently implemented.

#### [MODIFY] [gradle.properties](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/gradle.properties)
- Set `android.newDsl=true` to adopt the new AGP DSL and resolve deprecation warnings.
- Set `android.builtInKotlin=true` to use the built-in Kotlin support in AGP 9.0+.

#### [MODIFY] [settings.gradle.kts](file:///Users/mpcreative/development/flutter_project/dit_flutter/android/settings.gradle.kts)
- Remove `id("org.jetbrains.kotlin.android")` as it is incompatible with the new AGP DSL and replaced by `builtInKotlin`.

## Verification Plan

### Automated Tests
- Run `./gradlew :app:assembleDebug` to verify the build configuration is valid.
- Run `./gradlew help` to ensure Gradle sync/evaluation succeeds.

### Manual Verification
- Verify that the IDE no longer shows warnings for the `android {` block or the `desugar_jdk_libs` version.
