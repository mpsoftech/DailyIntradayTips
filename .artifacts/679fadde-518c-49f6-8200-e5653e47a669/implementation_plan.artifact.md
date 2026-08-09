# Implementation Plan - In-App Update Feature

This plan outlines the integration of the native Android In-App Update feature and the dynamic display of the app version across the UI.

## User Review Required

> [!IMPORTANT]
> The native In-App Update feature provided by `in_app_update` only works for apps distributed through the **Google Play Store**. During development/debug mode, the update check will likely report that no update is available.

## Proposed Changes

### [Dependencies]

#### [MODIFY] [pubspec.yaml](file:///Users/mpcreative/development/DailyIntradayTips/pubspec.yaml)
*   Add `in_app_update: ^5.0.0`.

---

### [Core Services]

#### [NEW] [update_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/services/update_service.dart)
*   Create a service to handle update checks.
*   Implement `checkForUpdate()` which performs either an *Immediate* or *Flexible* update based on availability.
*   Include error handling for common update issues.

---

### [UI & Cleanup]

#### [MODIFY] [main.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/main.dart)
*   Initialize the `UpdateService` and trigger an update check on app launch.

#### [MODIFY] [login_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/auth/login_screen.dart)
*   Replace the hardcoded version string with a dynamic one using `package_info_plus`.

#### [MODIFY] [profile_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/profile/profile_screen.dart)
*   Replace the hardcoded version string with a dynamic one using `package_info_plus`.

## Verification Plan

### Automated Tests
*   Run `analyze_file` to ensure no syntax errors in the new service or modified screens.

### Manual Verification
*   **Version Display**: Verify that the Login and Profile screens now display the correct version from `pubspec.yaml` (1.8.8+147).
*   **Update Logic**: Check logs to ensure `UpdateService.checkForUpdate()` is called. In a debug environment, it should log "Update not available" or similar, which is expected.
