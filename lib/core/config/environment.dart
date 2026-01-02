/// Environment configuration for the application
enum Environment {
  development,
  staging,
  production;

  /// Get current environment from build mode
  static Environment get current {
    const env = String.fromEnvironment('ENV', defaultValue: 'development');
    return Environment.values.firstWhere(
      (e) => e.name == env,
      orElse: () => Environment.development,
    );
  }

  /// Is production environment
  bool get isProduction => this == Environment.production;

  /// Is development environment
  bool get isDevelopment => this == Environment.development;

  /// Is staging environment
  bool get isStaging => this == Environment.staging;
}

/// Application configuration based on environment
class AppEnvironment {
  AppEnvironment._();

  static final Environment _env = Environment.current;

  /// API Base URL
  static String get apiBaseUrl {
    switch (_env) {
      case Environment.development:
        return 'https://dev-api.eurekasquare.com';
      case Environment.staging:
        return 'https://staging-api.eurekasquare.com';
      case Environment.production:
        return 'https://api.eurekasquare.com';
    }
  }

  /// Enable debug features
  static bool get enableDebugFeatures => _env.isDevelopment;

  /// Enable logging
  static bool get enableLogging => _env != Environment.production;

  /// Enable analytics
  static bool get enableAnalytics => _env.isProduction;

  /// Enable crashlytics
  static bool get enableCrashlytics => _env != Environment.development;

  /// App name
  static String get appName {
    switch (_env) {
      case Environment.development:
        return 'Eureka Square (Dev)';
      case Environment.staging:
        return 'Eureka Square (Staging)';
      case Environment.production:
        return 'Eureka Square';
    }
  }
}
