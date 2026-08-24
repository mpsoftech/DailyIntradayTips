# Add F&O Call Floating Button to HomeScreen

The goal is to add a floating button above the existing notification button on the `HomeScreen`. This button will provide quick access to "F&O calls" (likely navigating to the `NiftyTipsScreen`) and will include a badge for unread tips.

## User Review Required

> [!IMPORTANT]
> The "F&O call" button will currently navigate to `NiftyTipsScreen`, which seems to be the place where F&O tips are shared according to the codebase. If "F&O call" refers to a different screen or a specific action (like calling support), please clarify.

## Proposed Changes

### [Component Name] Features / Home

#### [MODIFY] [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart)

- Wrap the existing notification button in a `Column` or add a new `Positioned` widget to place the "F&O Call" button above it.
- Implement the "F&O Call" button with:
    - Navigation to `NiftyTipsScreen`.
    - An icon (e.g., `Icons.stars` or `Icons.trending_up`).
    - A badge showing the count from `unreadNiftyTipsCountProvider`.
    - Styling consistent with the notification button (neon gold theme).

## Verification Plan

### Manual Verification
- Deploy the app and verify that the new button appears above the notification button.
- Ensure the badge correctly displays unread tips.
- Verify that tapping the button navigates to the `NiftyTipsScreen`.
- Check that the layout looks good and doesn't overlap with other UI elements.
