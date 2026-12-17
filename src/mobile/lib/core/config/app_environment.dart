/// Represents the target deployment environment flavor.
enum AppEnvironment {
  /// Local development environment (emulator/local backend).
  dev,

  /// Staging / QA testing environment.
  staging,

  /// Live production environment.
  prod;

  /// Parses a string into an [AppEnvironment]. Defaults to [AppEnvironment.dev].
  static AppEnvironment fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'staging':
        return AppEnvironment.staging;
      case 'prod':
      case 'production':
        return AppEnvironment.prod;
      case 'dev':
      case 'development':
      default:
        return AppEnvironment.dev;
    }
  }

  /// Whether this is the development environment.
  bool get isDev => this == AppEnvironment.dev;

  /// Whether this is the staging environment.
  bool get isStaging => this == AppEnvironment.staging;

  /// Whether this is the production environment.
  bool get isProd => this == AppEnvironment.prod;

  /// User-friendly label for display.
  String get displayName {
    switch (this) {
      case AppEnvironment.dev:
        return 'Development';
      case AppEnvironment.staging:
        return 'Staging';
      case AppEnvironment.prod:
        return 'Production';
    }
  }
}
