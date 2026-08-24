# Implementation Plan - Clickable Links in Nifty Tips Chat

The goal is to make URLs and other links clickable in the Nifty Tips chat messages. This will allow users to easily navigate to external resources shared in the broadcast channel.

## User Review Required

> [!IMPORTANT]
> This change introduces a new dependency: `flutter_linkify`. This is the standard way to handle link detection and rendering in Flutter apps.

## Proposed Changes

### Dependencies
#### [MODIFY] [pubspec.yaml](file:///Users/mpcreative/development/DailyIntradayTips/pubspec.yaml)
- Add `flutter_linkify: ^6.0.0` to the `dependencies` section.

### Nifty Tips Feature
#### [MODIFY] [nifty_tips_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/nifty_tips/nifty_tips_screen.dart)
- Import `package:flutter_linkify/flutter_linkify.dart`.
- In `_buildChatBubble`, replace the `Text` widget for `item.message` with `SelectableLinkify` or `Linkify`. I will use `Linkify` for consistency with chat UIs, but `SelectableLinkify` is also an option if users need to copy text. Given it's a broadcast channel, `Linkify` is usually sufficient.
- Configure `onOpen` to use `url_launcher`'s `launchUrl`.

## Verification Plan

### Manual Verification
- [ ] Add `flutter_linkify` to `pubspec.yaml` and run `flutter pub get`.
- [ ] Update `NiftyTipsScreen` to use `Linkify`.
- [ ] Open the **Nifty Tips** screen from the Home screen.
- [ ] Observe existing messages or send a new one (as admin) containing a link (e.g., `https://flutter.dev`).
- [ ] Tap the link and verify it opens in the default browser or appropriate app.
