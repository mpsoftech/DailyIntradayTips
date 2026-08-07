# Implementation Plan - Splash Screen Navigation Logic

Implement navigation logic in the splash screen to route users to the Home screen if they are logged in, or the Login screen otherwise.

## Proposed Changes

### lib/features/splash

#### [MODIFY] [splash_screen.dart](file:///Users/mpcreative/development/DailyIntradayTips/lib/features/splash/splash_screen.dart)
- Convert `SplashScreen` from `StatefulWidget` to `ConsumerStatefulWidget`.
- Update `_SplashScreenState` to `ConsumerState` to access the `ref` object.
- In `initState`, update the `Future.delayed` callback to check the authentication state using `ref.read(authControllerProvider)`.
- Use `context.go()` to navigate to the appropriate route (`/home`, `/admin`, or `/login`) after the splash delay.

## Verification Plan

### Manual Verification
- **User Logged In:** Launch the app when logged in and verify it navigates to the Home screen after the splash delay.
- **Admin Logged In:** Launch the app when logged in as an admin and verify it navigates to the Admin screen.
- **User Not Logged In:** Launch the app when logged out and verify it navigates to the Login screen after the splash delay.
