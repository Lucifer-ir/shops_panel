class AppConfig {
  AppConfig._();
  // Set with --dart-define=API_BASE_URL=https://api.example.com
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static const appName = 'پنل فروشگاه';
  static const currency = 'تومان';
  static bool get isApiConfigured => apiBaseUrl.trim().isNotEmpty;
}
