# Implementation Plan - Thorough Logout and Data Clearing

The goal is to ensure that when a user logs out, all local data (authentication, preferences, caches, and unread counts) is completely removed from the device, and the user is redirected to the login screen.

## Proposed Changes

### [Component] Authentication & State Management

#### [MODIFY] [auth_state.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/router/auth_state.dart)
- Update `logout()` method to be more thorough:
    - Call `prefs.clear()` to remove all saved keys (auth status, admin status, unread counts, and market caches).
    - Explicitly call `FirebaseAuth.instance.signOut()`.
    - Reset the state to `isLoggedIn: false` and `isAdmin: false`, while keeping `isInitialized: true` to prevent a redundant splash screen flicker during the redirect.

### [Component] UI / Profile Screen

#### [MODIFY] [profile_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/profile/profile_screen.dart)
- Enhance the logout button logic:
    - Before redirecting, use `ref.invalidate()` on key providers (like `homeProvider`, `viewedTipsProvider`, and the unread count providers).
    - This clears the memory-based state in addition to the persistent storage.

## Verification Plan

### Manual Verification
1.  **Data Generation**: Log in, accumulate some unread notifications, and view several tips.
2.  **Logout Execution**: Tap the "Log Out" button in the Profile screen.
3.  **Confirm Redirection**: Verify the app transitions immediately to the Login screen.
4.  **Verify Clean State**:
    - Log back in (same or different account).
    - Verify unread badges are at 0.
    - Verify "viewed" tip status is reset.
    - Verify cached market data is cleared and refetched.
5.  **Restart Check**: Close and reopen the app to confirm it remains on the Login screen.
