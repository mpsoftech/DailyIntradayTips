# Implementation Plan - Fix Membership Expiry and Restore Approval Logic

The user pointed out that "Lifetime" membership should not exist and only 1-month and 3-month plans are supported. I also discovered that the approval logic was accidentally removed in a previous edit.

## Proposed Changes

### Admin Feature
#### [MODIFY] [membership_requests_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/admin/membership_requests_screen.dart)
- Restore the full `_handleAction` implementation.
- Ensure 1-month (Gold) and 3-month (Platinum) expiry logic is correct.
- Use a more robust date addition method to handle month-end transitions.

### Membership Feature
#### [MODIFY] [membership_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/membership/membership_screen.dart)
- Update `_buildActiveMembershipCard` to remove the "Lifetime" default.
- Display "Admin Access" if the user is an admin.
- Display "Active" as a fallback for premium users without an explicit date (though they should have one).

## Verification Plan

### Automated Tests
- Verify code integrity and logic via code review.

### Manual Verification
- **Admin**: Approve a request and check if the `expiryDate` in Firestore is correctly set (1 or 3 months from now).
- **User**: View the active membership card and verify it shows the correct date or "Admin Access" for admins, and no longer mentions "Lifetime".
