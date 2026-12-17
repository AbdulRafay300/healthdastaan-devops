import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/config/app_environment.dart';

/// Immutable configuration holding environment-specific values.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.appName,
  });

  /// Factory constructor that loads configuration passed via `--dart-define-from-file`.
  factory AppConfig.fromEnvironment() {
    const rawEnv = String.fromEnvironment('ENV_NAME', defaultValue: 'dev');
    final environment = AppEnvironment.fromString(rawEnv);

    // Default base URL pointing to official production API gateway endpoint https://api.healthdastaan.com/v1
    const defaultUrl = 'https://api.healthdastaan.com/v1';

    const rawBaseUrl = String.fromEnvironment('API_BASE_URL');
    final configuredUrl = rawBaseUrl.trim();
    if (configuredUrl.isEmpty && !environment.isProd) {
      throw StateError(
        'API_BASE_URL is required for dev and staging. Pass it with --dart-define-from-file.',
      );
    }
    final apiBaseUrl = configuredUrl.isEmpty ? defaultUrl : configuredUrl;

    final uri = Uri.tryParse(apiBaseUrl);
    final isDevLoopback =
        environment.isDev &&
        uri?.scheme == 'http' &&
        (uri?.host == '10.0.2.2' || uri?.host == 'localhost') &&
        uri?.port == 3000;
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.scheme != 'https' && !isDevLoopback)) {
      throw StateError(
        'API_BASE_URL must use HTTPS or the dev loopback gateway on port 3000.',
      );
    }

    const appName = 'HealthDastaan';

    return AppConfig(
      environment: environment,
      apiBaseUrl: apiBaseUrl,
      appName: appName,
    );
  }

  /// The active environment (dev, staging, prod).
  final AppEnvironment environment;

  /// The NestJS backend base REST URL (including /v1).
  final String apiBaseUrl;

  /// The application display name for this flavor.
  final String appName;

  bool get isDev => environment.isDev;
  bool get isStaging => environment.isStaging;
  bool get isProd => environment.isProd;
}

/// Global provider for [AppConfig].
final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});
