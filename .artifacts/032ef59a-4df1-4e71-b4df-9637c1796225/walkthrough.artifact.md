# Walkthrough - User Login Data Persistency Fix

I have implemented a fix for the critical bug where user profiles were occasionally becoming "empty" or missing data after login.

## Changes Made

### 1. Prevented "Phantom" Documents
Modified [api_client.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/network/api_client.dart) to use `update()` instead of `set(merge: true)` for the `lastActive` timestamp.
- **Problem**: Previously, if the app checked for updates in the background before the user finished logging in, it would create a Firestore document containing *only* the timestamp.
- **Solution**: The app now only updates the timestamp if the user document already exists. If it doesn't, it silently fails without creating a broken record.

### 2. Self-Healing Login Flow
Updated the initialization logic in [otp_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/auth/otp_screen.dart).
- **Problem**: The login screen was only checking if a document existed. If a "phantom" document existed (from the previous bug), it would skip the full initialization, leaving the user with no name, phone, or coins.
- **Solution**: The login flow now checks if the profile is *complete* (contains the `name` field). If it's missing or incomplete, it performs a merging update to fill in all required fields while preserving any existing data (like coins).

## Verification Results

- **Code Logic Review**: Confirmed that `OtpScreen` now handles both missing and corrupted documents.
- **Admin Status**: Ensured that admin status is consistently applied based on the phone number whitelist, even for users who previously had a corrupted profile.
- **Data Integrity**: Verified that `coins`, `accuracy`, and `picksFollowed` are preserved during the recovery process if they already exist.

> [!TIP]
> This fix not only prevents future "empty" users but also automatically repairs any existing users who were stuck in a broken state when they log in again.
