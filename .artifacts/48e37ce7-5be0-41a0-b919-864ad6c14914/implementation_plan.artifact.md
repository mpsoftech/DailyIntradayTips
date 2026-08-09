# Implementation Plan - Switch to Default Bottom Navigation Bar

The goal is to replace the custom animated floating navigation bar with the standard Flutter `BottomNavigationBar`. This will provide a more native feel and automatically resolve the bottom overlap issues as the `Scaffold` handles the layout.

## Proposed Changes

### Features: Home Shell
#### [MODIFY] [home_shell.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_shell.dart)
- Remove the `Stack` and `Positioned` custom bar implementation.
- Add `bottomNavigationBar: BottomNavigationBar(...)` to the `Scaffold`.
- Use `AppColors.bgDarkCard` for the background and `AppColors.neonPurple` for the selected item.
- Implement the "unread tips" badge using the `label` or a custom `Badge` widget (introduced in newer Flutter versions).

### Features: UI Cleanup
#### [MODIFY] [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart)
- Reduce the bottom `SizedBox` height back to `20` or a smaller value as the nav bar is no longer floating over the content.
- Reset notification FAB position to a standard height.

#### [MODIFY] [tips_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/tips/tips_screen.dart)
- Reset `ListView` bottom padding.
- Reset Admin FAB position.

#### [MODIFY] [trustbox_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/trustBox/trustbox_screen.dart)
- Reset `GridView` bottom padding.
- Reset Admin FAB position.

#### [MODIFY] [membership_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/membership/membership_screen.dart)
#### [MODIFY] [profile_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/profile/profile_screen.dart)
- Reset bottom spacing.

## Verification Plan

### Manual Verification
- Verify that the bottom navigation bar is now pinned to the bottom of the screen.
- Verify that switching tabs works correctly.
- Verify that the "unread tips" badge still appears on the Tips icon.
- Verify that content on all screens is fully visible and no longer overlapped by the nav bar.
