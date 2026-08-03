# Implementation Plan - Migrate TrustBox Data from RTDB to Firestore

This plan outlines the steps to migrate legacy `SpecialTipsChat` data from Firebase Realtime Database (RTDB) to the Cloud Firestore `TrustBox` collection.

## User Review Required

> [!IMPORTANT]
> **Data Source Path**: The migration logic will assume legacy data is located at the root `SpecialTipsChat` node in RTDB, as shown in your screenshot. If this data is also present under `Live/SpecialTipsChat` or `Dev/SpecialTipsChat`, the migration will be adjusted to check those paths as well.

> [!NOTE]
> **Migration Trigger**: To ensure only an Admin can trigger this, a "Migrate Legacy Data" option will be added to the Admin actions in the `TrustBoxScreen`.

## Proposed Changes

### Core Network Layer

#### [MODIFY] [ApiClient.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/network/api_client.dart)
- Add `migrateTrustBoxData()` function:
    - Fetches all data from `_db.ref('SpecialTipsChat')`.
    - Iterates through each item and maps it to the Firestore schema.
    - Uses `WriteBatch` or individual `set()` calls to migrate data to `collection('TrustBox')`.
    - Includes basic error handling and logging of the number of migrated items.

### TrustBox Feature

#### [MODIFY] [trustbox_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/trustBox/trustbox_screen.dart)
- Add a migration button/option:
    - In `_showUploadDialog`, add a new `ListTile` for "Migrate Legacy Data" (only visible to Admins).
    - This will call `ApiClient.instance.migrateTrustBoxData()`.
    - Show a snackbar or dialog to indicate progress and completion.

## Verification Plan

### Manual Verification
1. Deploy the app.
2. Log in as an Admin.
3. Navigate to the **Trust Box** screen.
4. Tap the **+** (Add) button.
5. Select **Migrate Legacy Data**.
6. Verify that items from RTDB `SpecialTipsChat` now appear in the Firestore-backed grid.
7. Check the Firestore console to confirm the data is present in the `TrustBox` collection under the appropriate environment (`Dev` or `Live`).
