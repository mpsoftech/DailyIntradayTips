# Implementation Plan - Fix Home Screen Widget Preview

The user reports that the `home_screen` widget preview is not showing in the IDE. In Flutter, "previews" are often achieved by running a specific widget in a standalone way or by using IDE-specific plugins. Since `HomeScreen` is a `ConsumerWidget` that depends on Riverpod providers and Firebase (via `ApiClient`), it likely fails to render in simple preview environments because Firebase is not initialized.

## Proposed Changes

### [Home Feature]

#### [MODIFY] [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart)
- Add a `HomeScreenPreview` widget at the end of the file.
- This widget will wrap `HomeScreen` in a `ProviderScope` with overridden providers to provide mock data.
- Add a `main()` function at the bottom of the file to allow running this screen in isolation.

## Verification Plan

### Manual Verification
- The user can run `lib/features/home/home_screen.dart` directly from the IDE to see the isolated preview of the screen.
- Verify that the "Flutter Preview" or "Flutter Design" tab (if available) can now render the widget using the provided entry point.
