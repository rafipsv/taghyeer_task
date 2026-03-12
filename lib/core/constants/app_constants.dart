class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Taghyeer Task';

  // Storage Keys
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String tokenKey = 'auth_token';

  // Pagination
  static const int defaultLimit = 10;
  static const int initialSkip = 0;

  // Timeouts
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds

  // Default credentials for testing
  static const String defaultUsername = 'emilys';
  static const String defaultPassword = 'emilyspass';
}
