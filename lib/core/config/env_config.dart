/// Central place for environment-provided config.
///
/// IMPORTANT: none of these are hardcoded here. The original Android app
/// had the Dhan access token, Angel Broking password, and API keys
/// hardcoded in `Constants.kt` in plaintext — do NOT carry that pattern
/// over. Instead pass real values at build/run time, e.g.:
///
///   flutter run \
///     --dart-define=DHAN_ACCESS_TOKEN=xxx \
///     --dart-define=SERVER_BASE_URL=https://dailyintradaytips.in
///
/// or better: load them from a secrets manager / Firebase Remote Config
/// for anything that can rotate without a redeploy.
class EnvConfig {
  EnvConfig._();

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

  static const marketApiKey = String.fromEnvironment('MARKET_API_KEY');
  static const marketauxApiKey = String.fromEnvironment('MARKETAUX_API_KEY');

  // Static content URLs (safe to keep as-is, they're public pages)
  static const paymentPolicyUrl =
      'https://dailyitradaytips.blogspot.com/2024/02/payment-policy.html';
  static const privacyPolicyUrl = 'https://dailyintradaytips.in/privacypolicy';
  static const disclaimerUrl =
      'https://dailyitradaytips.blogspot.com/2024/02/terms-and-condition.html';
  static const termsAndConditionsUrl =
      'https://dailyitradaytips.blogspot.com/2024/02/terms-and-condition.html';
}
