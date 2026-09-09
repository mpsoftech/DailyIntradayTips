# Implementation Plan - User Management Enhancements

The goal is to enhance the `UserManagementScreen` by adding global user statistics (Total and Active users) and refining the active user indicator to reflect current-day activity.

## Proposed Changes

### [Admin Feature]

#### [MODIFY] [user_management_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/admin/user_management_screen.dart)

- **Statistics Header**: Add a horizontal summary section below the search bar showing:
    - **Total Users**: Count of all users in the database.
    - **Active Today**: Count of users who have been active on the current calendar day.
- **Activity Logic**:
    - Replace the existing weekly activity check (`_isWeeklyActive`) with a daily activity check (`_isActiveToday`).
    - Update `_buildUserCard` to use this new logic for showing the "ACTIVE" badge and green dot.
- **Filtered Stats**: Ensure the stats show the global count even when the list is filtered by search query (or decide if they should reflect the filtered list - usually global is better for an admin overview). *Decision: Show global counts from the stream data.*

## Verification Plan

### Manual Verification
- Verify that the header correctly displays the total number of users fetched from Firestore.
- Verify that the "Active Today" count correctly identifies users whose `lastActive` timestamp matches today's date.
- Verify that users active today show the green dot and "ACTIVE" badge.
- Verify that users active yesterday or earlier do NOT show the "ACTIVE" badge.
- Test searching to ensure the list filters correctly while the header stats remain accurate.
