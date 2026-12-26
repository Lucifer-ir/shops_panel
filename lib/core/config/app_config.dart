class AppConfig {
  AppConfig._();

  // Set by CI using --dart-define.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const appName = 'پنل فروشگاه';
  static const currency = 'تومان';
  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );
  static const appBuildNumber = String.fromEnvironment(
    'APP_BUILD_NUMBER',
    defaultValue: '1',
  );
  static String get fullVersion => '$appVersion+$appBuildNumber';

  static bool get isApiConfigured => apiBaseUrl.trim().isNotEmpty;
}
