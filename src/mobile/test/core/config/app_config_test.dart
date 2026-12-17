import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/config/app_config.dart';

const _environment = String.fromEnvironment('ENV_NAME');
const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  test(
    'accepts the isolated Kind ingress URL in the dev environment',
    () {
      final config = AppConfig.fromEnvironment();

      expect(config.isDev, isTrue);
      expect(config.apiBaseUrl, 'http://localhost:8088/v1');
    },
    skip: _environment == 'dev' && _apiBaseUrl == 'http://localhost:8088/v1'
        ? false
        : 'Run with the Kind dev Dart defines.',
  );

  test(
    'rejects the insecure Kind ingress URL outside dev',
    () {
      expect(AppConfig.fromEnvironment, throwsStateError);
    },
    skip: _environment == 'staging' && _apiBaseUrl == 'http://localhost:8088/v1'
        ? false
        : 'Run with staging and the Kind HTTP URL.',
  );
}
