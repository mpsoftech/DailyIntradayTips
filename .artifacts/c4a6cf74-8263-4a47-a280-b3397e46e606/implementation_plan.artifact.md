# Implementation Plan - Clickable Links in Nifty Tips

The goal is to make URLs clickable in the Nifty Tips chat messages. This will be achieved by using the `flutter_linkify` package, which automatically detects and renders clickable links in text.

## User Review Required

> [!IMPORTANT]
> This change introduces a new dependency: `flutter_linkify`. This is a standard and lightweight library for link detection in Flutter.

## Proposed Changes

### Dependencies
#### [MODIFY] [pubspec.yaml](file:///Users/mpcreative/development/DailyIntradayTips/pubspec.yaml)
- Add `flutter_linkify: ^6.0.0` to the `dependencies` section.

### Nifty Tips Feature
#### [MODIFY] [nifty_tips_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/nifty_tips/nifty_tips_screen.dart)
- Import `package:flutter_linkify/flutter_linkify.dart`.
- Replace the `Text` widget in `_buildChatBubble` with `Linkify`.
- Implement the `onOpen` callback to use `launchUrl` for opening links in the external browser.
- Ensure the text style remains consistent with the current UI.

### Notifications Feature (Optional Consistency)
#### [MODIFY] [notifications_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/notifications/notifications_screen.dart)
- Replace the custom manual link parsing logic (`_buildSelectableLinkifyText`) with `SelectableLinkify` for better reliability and consistent behavior across the app.

## Verification Plan

### Automated Tests
- Run `flutter pub get` to ensure the new dependency is resolved.
- Build the project to verify there are no compilation errors.

### Manual Verification
- Open the **Nifty Tips** screen.
- Send a message (as admin) or view an existing message containing a URL (e.g., `https://google.com`).
- Verify that the URL is highlighted and clickable.
- Tap the URL and confirm it opens in the default web browser.
- Repeat the check in the **Notifications** screen.
