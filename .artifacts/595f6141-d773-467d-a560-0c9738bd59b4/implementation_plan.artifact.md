# Implement Full Image View for AppNews

The user wants to be able to click on an image in the `NotificationsScreen` (specifically for `AppNews`) to view it in full screen.

## Proposed Changes

### Notifications Feature

#### [MODIFY] [notifications_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/notifications/notifications_screen.dart)
- Add a `_viewImage(String url)` helper method to `_NotificationsScreenState` that shows a full-screen dialog with an `InteractiveViewer` and `Image.network`.
- In `_buildNewsCard`, wrap the `Image.network` widget with a `GestureDetector`.
- Set the `onTap` of this `GestureDetector` to call `_viewImage(item.imgUrl!)`.
- This will allow users to see a full-screen version of the image by clicking on it, while clicking elsewhere on the card will still trigger the URL launch (if present).

## Verification Plan

### Manual Verification
1.  Navigate to the **News & Updates** screen (Notifications).
2.  Find an `AppNews` or `GlobalNews` item that has an image.
3.  Click on the image.
4.  Verify that a full-screen image viewer opens.
5.  Verify that the image can be zoomed (via `InteractiveViewer`).
6.  Click the close button to return to the news list.
7.  Verify that clicking on other parts of the card still works as expected (e.g., launching a URL if defined).
