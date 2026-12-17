# Mobile test report — 2026-12-17

## Local Kind API endpoint configuration

The Flutter config change accepts the isolated Kind loopback endpoint in dev and continues to reject cleartext HTTP when the environment is staging.

```powershell
flutter test --no-pub test/core/config/app_config_test.dart --dart-define=ENV_NAME=dev --dart-define=API_BASE_URL=http://localhost:8088/v1
flutter test --no-pub test/core/config/app_config_test.dart --dart-define=ENV_NAME=staging --dart-define=API_BASE_URL=http://localhost:8088/v1
```

Result: both invocations exited 0. The matching case passed in each run; the other environment-specific case was skipped by its explicit test selector. This proves dev allows the local URL and staging throws `StateError`.

The full mobile regression suite had separately completed with 204 passing tests after the `AppConfig` change during Task 2.3 verification. It was not repeated when adding the focused test file. Emulator/device networking and patient-care deployment are outside this local web-demo test.
