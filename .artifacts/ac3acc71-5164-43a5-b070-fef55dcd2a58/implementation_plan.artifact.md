# Add Banner Ads to HomeScreen

The user wants to integrate banner ads into the `HomeScreen`. This involves adding the `google_mobile_ads` package, configuring the native platforms with the AdMob App ID, initializing the SDK, and creating a reusable banner ad widget.

## User Review Required

> [!IMPORTANT]
> - The AdMob App ID `ca-app-pub-9671994797350264~1451798805` was found in the project's `google-services.json`. I will use this for configuration.
> - I will use a test ad unit ID `ca-app-pub-3940256099942544/6300978111` (Android) for initial development to avoid account suspension, but will provide a way to swap it for a production ID.
> - The banner will be placed at the bottom of the `HomeScreen` for optimal visibility without obstructing content.

## Proposed Changes

### Dependencies

#### [MODIFY] [pubspec.yaml](file:///Users/mpcreative/development/DailyIntradayTips/pubspec.yaml)
- Add `google_mobile_ads: ^5.1.0`.

### Native Configuration

#### [MODIFY] [AndroidManifest.xml](file:///Users/mpcreative/development/DailyIntradayTips/android/app/src/main/AndroidManifest.xml)
- Add `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-9671994797350264~1451798805"/>` inside the `<application>` tag.

#### [MODIFY] [Info.plist](file:///Users/mpcreative/development/DailyIntradayTips/ios/Runner/Info.plist)
- Add `GADApplicationIdentifier` key with value `ca-app-pub-9671994797350264~1451798805`.

### Initialization

#### [MODIFY] [main.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/main.dart)
- Initialize `MobileAds.instance.initialize()` in the `main` function.

### Reusable Ad Component

#### [NEW] [banner_ad_widget.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/core/widgets/banner_ad_widget.dart)
- Create a `StatefulWidget` that handles loading and displaying a `BannerAd`.
- Support different ad sizes (defaulting to `AdSize.banner`).
- Include error handling and a placeholder while loading.

### HomeScreen Integration

#### [MODIFY] [home_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/home/home_screen.dart)
- Add the `BannerAdWidget` at the bottom of the scrollable content or as a fixed bottom bar. I'll place it as a fixed bottom bar above the bottom navigation (if any) or at the bottom of the screen.

## Verification Plan

### Manual Verification
- Run the app on an Android emulator/device and verify the test banner ad appears at the bottom of the `HomeScreen`.
- Check logs for any ad loading errors.
