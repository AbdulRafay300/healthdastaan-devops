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

    const rawBaseUrl = String.fromEnvironment('API_BASE_URL');
    final apiBaseUrl = rawBaseUrl.trim();
    if (apiBaseUrl.isEmpty) {
      throw StateError(
        'API_BASE_URL is required. Pass it with --dart-define-from-file.',
      );
    }

    final uri = Uri.tryParse(apiBaseUrl);
    // Port 8088 is the isolated Kind ingress used by this DevOps repository.
    // Keep both HTTP exceptions restricted to a development loopback origin.
    final isDevLoopback =
        environment.isDev &&
        uri?.scheme == 'http' &&
        (uri?.host == '10.0.2.2' || uri?.host == 'localhost') &&
        (uri?.port == 3000 || uri?.port == 8088);
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.scheme != 'https' && !isDevLoopback)) {
      throw StateError(
        'API_BASE_URL must use HTTPS or an approved dev loopback gateway.',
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
