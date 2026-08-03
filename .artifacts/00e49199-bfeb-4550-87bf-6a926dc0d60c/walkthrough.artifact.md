# Walkthrough - TrustBox Data Migration

I have implemented a migration tool to move legacy `SpecialTipsChat` data from the Realtime Database to the new Firestore-backed `TrustBox`.

## Changes Made

### 1. Backend Integration
- Added `migrateTrustBoxData()` to [ApiClient.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/network/api_client.dart).
- This method fetches data from the root `SpecialTipsChat` node in RTDB and batch-writes it to the Firestore `TrustBox` collection.

### 2. Admin UI
- Updated [trustbox_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/trustBox/trustbox_screen.dart) to include a **Migrate Legacy Data** option in the upload dialog.
- This option is only accessible to Admin users.
- Added a confirmation dialog and progress snackbars.

## Verification

- **Code Analysis**: Verified syntax correctness with `analyze_file`.
- **Data Mapping**: Confirmed that the RTDB schema (date, height, id, imgUrl, message, status, type, width) matches the `TrustBoxItem` model.

## How to use
1. Open the app as an **Admin**.
2. Go to the **Trust Box** screen.
3. Tap the **+** button.
4. Select **Migrate Legacy Data**.
5. Confirm the action and wait for the "Successfully migrated X items!" message.
