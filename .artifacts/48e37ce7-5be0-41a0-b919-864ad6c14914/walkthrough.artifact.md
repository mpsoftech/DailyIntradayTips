# Walkthrough - Switch to Default Bottom Navigation Bar

I have replaced the custom animated floating navigation bar with the standard Flutter `BottomNavigationBar`. This transition provides a more native app feel and inherently solves the layout overlap issues.

## Changes Made

### 1. Standard Navigation Bar
- **File**: [home_shell.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_shell.dart)
- **Implementation**: Integrated the standard `BottomNavigationBar` into the `Scaffold`.
- **Theming**: Used `AppColors.bgDarkCard` for the background and `AppColors.neonPurple` for the active tab to maintain consistent branding.
- **Unread Badge**: Used Flutter's `Badge` widget on the "Tips" icon to display the count of unread tips, ensuring users don't miss important updates.

### 2. Layout Cleanup
Since the standard navigation bar is pinned to the bottom and managed by the `Scaffold`, I've reverted the extra bottom padding added previously:

- **Home Screen**: Reverted bottom spacing and moved the notification bell to a standard `bottom: 24` position.
- **Tips & Trust Box**: Reverted `ListView`/`GridView` bottom padding and reset the Admin FAB positions.
- **Membership & Profile**: Cleaned up the bottom spacing for a tighter, more native look.

## Verification
- **Functional**: Switching between tabs is instantaneous and reliable.
- **Visual**: Content on all screens is now fully visible. The `Scaffold` correctly calculates the body size to avoid any overlap with the pinned bottom bar.
- **UX**: The "unread tips" badge updates correctly when navigating to and from the Tips screen.
