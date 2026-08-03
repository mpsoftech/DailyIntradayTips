# Modernize App News UI

Refactor the `NotificationsScreen` (which contains App News and Global News) to a modern, news-feed style. This will make information more readable and professional.

## Proposed Changes

### UI & UX Enhancements

#### [MODIFY] [notifications_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/notifications/notifications_screen.dart)
- **News Feed Design**:
    - Update `_buildNotificationCard` to use a vertical news-style layout.
    - **Full-width Images**: If a news item has an image, display it prominently at the top of the card with proper rounding.
    - **Typography**: Improve spacing and font weights for news content.
    - **Metadata Overlay**: Show "App Update" or "Market News" as a small badge on the card.
- **Date Grouping**:
    - Implement the same date header logic used in the Tips screen to group news by "Today", "Yesterday", and older dates.
- **Header Update**:
    - Change the Screen title from "Notifications" to "News & Updates" (or simply "News").
- **Improved List View**:
    - Use `ListView.builder` for better performance and to handle injected date headers.

### Technical Implementation
- Reuse the `_buildDateDivider` and `_shouldShowDateDivider` logic for consistency across the app.
- Update card decoration to have a cleaner look (different background color or border).

## Verification Plan

### Manual Verification
- Open the "News" screen from the Home screen.
- Verify that news items are grouped by date.
- Confirm that images are now full-width and look professional.
- Test the Admin "Add News" functionality to ensure new items (text or image) appear correctly in the new layout.
- Check that "App News" and "Global News" tabs both use the updated design.
