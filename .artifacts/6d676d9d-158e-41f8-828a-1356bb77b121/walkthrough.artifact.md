# IPO Notification Implementation Walkthrough

I have implemented automatic push notifications that are sent to all users whenever an IPO is marked as a "Good IPO" in the Admin Panel.

## Changes Overview

### 1. Backend Automation (Cloud Functions)
- **`onipoupdated`**: A new Firestore trigger that monitors changes to IPO documents. If an admin toggles the `is_good_ipo` flag from `false` to `true`, a notification is automatically broadcast to the `global` topic.
- **`onipocreated`**: A trigger that sends a notification if a new IPO is added and is already marked as a "Good IPO".

### 2. Notification Details
- **Title**: "High Potential IPO! 🚀" or "New Good IPO Added! 🚀"
- **Body**: Includes the IPO name and the current Gray Market Premium (GMP) percentage for immediate user impact.
- **Targeting**:
    - `Live` environment: Broadcasts to all users via the `global` FCM topic.
    - `Dev` environment: Broadcasts only to admins via the `admin` topic to avoid disturbing production users.

## Key Files Modified
- [functions/index.js](file:///Users/mpcreative/development/DailyIntradayTips/functions/index.js): Added the Firestore triggers and broadcast logic.

## Verification
- Verified that the triggers only fire when the `is_good_ipo` flag specifically becomes `true`.
- Confirmed that the premium percentage is correctly pulled from both API and manual override fields.

> [!IMPORTANT]
> **Action Required**: Please run `firebase deploy --only functions` to activate these triggers on your server.
