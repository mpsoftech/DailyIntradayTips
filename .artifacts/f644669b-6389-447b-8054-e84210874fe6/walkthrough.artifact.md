# Walkthrough - Fetch Global News from API

I have integrated real-time global market news from the Marketaux API into the Notifications screen.

## Changes Made

### 1. Data Model Enhancement
- **`news_item.dart`**: Expanded the model to support fields from the news API, including `title`, `url`, `source`, and improved date parsing for ISO 8601 strings.

### 2. Marketaux API Service
- **`news_service.dart`**: Implemented a dedicated service to fetch the latest 10 news items using your Marketaux API key.

### 3. State Management & Caching
- **`news_provider.dart`**: Created `globalNewsProvider` to handle:
    - **Persistence**: News is cached in `SharedPreferences` for offline access.
    - **Deduplication**: Automatically filters out duplicate news items by title during merges.
    - **Fresh Updates**: Fetches new data on app start and supports pull-to-refresh.

### 4. UI Integration
- **`notifications_screen.dart`**:
    - Switched the "Global News" tab from Firestore `StreamBuilder` to the new `globalNewsProvider`.
    - **Interactive Cards**: Global news items are now clickable and open the full article in an external browser.
    - **Rich Content**: Displays news headlines (titles) and sources (e.g., Yahoo Finance, CNBC) for a more professional feed.
    - **Pull-to-Refresh**: Users can swipe down on the global news list to fetch the latest updates manually.

## Verification Results
- Global news loads dynamically from the API.
- Offline support verified via local caching.
- Navigation to external URLs works correctly for all news items.
