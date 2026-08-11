# Implementation Plan - Fetch Global News from API

Replace the Firestore-driven Global News with real-time news from the Marketaux API, including local caching and deduplication.

## Proposed Changes

### Core Models

#### [MODIFY] [news_item.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/models/news_item.dart)
- Add optional fields: `url`, `source`, `summary`, and `title`.
- Update `fromJson` and `toJson` to handle these new fields.
- Improve `dateTime` getter to handle ISO 8601 strings (common in APIs) in addition to Unix timestamps.

### Core Services

#### [NEW] [news_service.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/services/news_service.dart)
- Create a service to handle Marketaux API calls.
- Method `fetchGlobalNews()`:
    - Calls `https://api.marketaux.com/v1/news/all?language=en&api_token=$apiKey&limit=10`.
    - Maps the response to `NewsItem` objects.

### Core Providers

#### [NEW] [news_provider.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/notifications/news_provider.dart)
- Create `globalNewsProvider` (StateNotifierProvider).
- Logic:
    - Load cached news from `SharedPreferences` on init.
    - Fetch fresh news from `NewsService`.
    - Merge new items with cached items, avoiding duplicates by `title`.
    - Maintain a limit of 50 items.
    - Save updated list to `SharedPreferences`.

### UI Components

#### [MODIFY] [notifications_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/notifications/notifications_screen.dart)
- Update `_buildNewsList` for the `GlobalNews` category:
    - Instead of `StreamBuilder` for Firestore, use `ref.watch(globalNewsProvider)`.
- Update `_buildNewsCard`:
    - Display `title` if available (API news).
    - Make the card clickable to open `url` in browser using `url_launcher`.
    - Show `source` at the bottom of the card.

## Verification Plan

### Manual Verification
1. **Initial Load**: Open the Global News tab. Verify it shows a loading indicator and then populates with news from Marketaux.
2. **Click Action**: Tap on a global news item. Verify it opens the full article in the browser.
3. **Caching**: Turn off the internet and reopen the app. Verify that previously fetched global news is still visible (loaded from cache).
4. **App News**: Verify that the "App News" tab still correctly shows messages from Firestore and allows admins to post/delete.
5. **Deduplication**: Verify that refreshing doesn't create duplicate entries for the same news item.
