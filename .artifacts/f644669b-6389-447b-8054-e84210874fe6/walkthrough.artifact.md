# Walkthrough - Fix Firestore Index Error

I have prepared the necessary configuration files to fix the `FAILED_PRECONDITION` error on the Payment History screen.

## Changes Made

### 1. Firestore Index Configuration
- Created [firestore.indexes.json](file:///Users/mpcreative/development/DailyIntradayTips/firestore.indexes.json).
- Defined a composite index for the `MembershipRequests` collection on the `uid` and `timestamp` fields. This allows the app to filter by user and sort by date simultaneously.

### 2. Firebase Project Configuration
- Updated [firebase.json](file:///Users/mpcreative/development/DailyIntradayTips/firebase.json) to include the `firestore` block.
- This ensures that when you run a deploy command, Firebase knows where to find your rules and indexes.

## Next Steps

> [!IMPORTANT]
> You must deploy the new index to Firebase for the fix to take effect. Run this command in your terminal:
> ```bash
> firebase deploy --only firestore:indexes
> ```

> [!NOTE]
> After running the command, it may take 1-5 minutes for Firebase to finish building the index. Once the status in the Firebase Console is "Enabled", the Payment History screen will start working correctly.
