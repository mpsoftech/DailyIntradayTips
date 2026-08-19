# Environment-Specific Notification Separation Plan

Separate push notifications between 'Dev' and 'Live' environments to ensure that development testing does not disturb production users.

## Proposed Changes

### 1. Frontend (Flutter)
#### [MODIFY] [notification_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/services/notification_service.dart)
- Update the default topic subscription in `init()` to be environment-aware.
- Live environment will subscribe to `global`.
- Dev environment will subscribe to `global_dev`.

### 2. Backend (Firebase Cloud Functions)
#### [MODIFY] [index.js](file:///Users/mpcreative/development/DailyIntradayTips/functions/index.js)
- Clean up redundant `onipoupdated` and `onipocreated` definitions.
- Update all notification topics to be environment-aware using a utility function.
- Logic: `root === "Dev" ? "global_dev" : "global"`.
- This applies to:
    - Tip creation (`ontipcreated`)
    - Trust box creation (`ontrustboxcreated`)
    - Special tips review (`onspecialtipsreviewcreated`)
    - News creation (`onnewscreated`)
    - IPO updates/creation (`onipoupdated`, `onipocreated`)

## Verification Plan
### Manual Verification
1. **Dev Testing**:
   - Update an IPO in the `Dev` environment.
   - Verify that the notification is sent to the `global_dev` topic.
   - Confirm that a device running the `Dev` app receives the notification.
   - Confirm that a device running the `Live` app (if available for testing) does NOT receive it.
2. **Live Testing**:
   - Update an IPO in the `Live` environment.
   - Verify that the notification is sent to the `global` topic.
   - Confirm that `Live` users receive it.
