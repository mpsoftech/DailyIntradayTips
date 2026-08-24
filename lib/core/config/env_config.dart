import 'package:flutter/foundation.dart';

/// Central place for environment-provided config.
class EnvConfig {
  EnvConfig._();

  /// Automatically switches between 'Dev' and 'Live' based on build mode.
  static String get firebaseRoot => kDebugMode ? 'Dev' : 'Live';

  static const serverBaseUrl = String.fromEnvironment(
    'SERVER_BASE_URL',
    defaultValue: 'https://dailyintradaytips.in',
  );

  static const ipoBaseUrl = String.fromEnvironment(
    'IPO_BASE_URL',
    defaultValue: 'https://api.ipoalerts.in',
  );

  static const dhanBaseUrl = String.fromEnvironment(
    'DHAN_BASE_URL',
    defaultValue: 'https://api.dhan.co/v2/',
  );

  static const dhanClientId = String.fromEnvironment('DHAN_CLIENT_ID');
  static const dhanAccessToken = String.fromEnvironment('DHAN_ACCESS_TOKEN');

  static const angelClientCode = String.fromEnvironment('ANGEL_CLIENT_CODE');
  static const angelPassword = String.fromEnvironment('ANGEL_PASSWORD');

  static const marketApiKey = 'e009ec94245f4a46aada1d507f9fa19b';
  static const marketauxApiKey = 'mKxdCI8NB4V7dge0GF7uH9uwQBWW0sg39SwyGlyp';

  static const upstoxAccessToken = String.fromEnvironment(
    'UPSTOX_ACCESS_TOKEN',
    defaultValue:
        'eyJ0eXAiOiJKV1QiLCJrZXlfaWQiOiJza192MS4wIiwiYWxnIjoiSFMyNTYifQ.eyJzdWIiOiIyS0NEUFoiLCJqdGkiOiI2YTdhZGE3MGMzYjM3ZjdhYThiMWY2MGUiLCJpc011bHRpQ2xpZW50IjpmYWxzZSwiaXNQbHVzUGxhbiI6ZmFsc2UsImlzRXh0ZW5kZWQiOnRydWUsImlhdCI6MTc4NjQzNjIwOCwiaXNzIjoidWRhcGktZ2F0ZXdheS1zZXJ2aWNlIiwiZXhwIjoxODE4MDIxNjAwfQ.X3jVdVlJ3QhhpYrMvRrQZjR5ZseD10e12BGVI1Rj7VE',
  );

  // Static content URLs (safe to keep as-is, they're public pages)
  static const paymentPolicyUrl =
      'https://dailyitradaytips.blogspot.com/2024/02/payment-policy.html';
  static const privacyPolicyUrl = 'https://dailyintradaytips.in/privacypolicy';
  static const disclaimerUrl =
      'https://dailyitradaytips.blogspot.com/2024/02/terms-and-condition.html';
  static const termsAndConditionsUrl =
      'https://dailyitradaytips.blogspot.com/2024/02/terms-and-condition.html';

  // Admin Configuration
  static const adminNumbers = [
    '+919725119145',
    '+916354504775',
    '+919510657390'
  ];

  static const primaryWhatsAppNumber = '916354504775';

  static const razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_test_TQVEaZxF2SbIhb',
  );

  static const goldPlanPaymentLink = 'https://rzp.io/rzp/jiaH3dmO';
  //static const goldPlanPaymentLink = 'https://rzp.io/rzp/9fXOcuNO';
}
