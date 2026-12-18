> Status: Current | Last updated: 2026-12-17

# Mobile local development

For the DevOps repository, use the [root Docker stack](../../../docker/README.md) in place of a sibling checkout. The browser demo is at `http://localhost:4003` and sends requests to the loopback API alias at `http://localhost:3000/v1`. The isolated Kind profile serves the Flutter browser demo at `http://mobile.localhost:8088` and uses `http://localhost:8088/v1`; this HTTP origin is accepted only with `ENV_NAME=dev`.

From the sibling backend checkout, configure its local environment from the example and run `docker compose up --build`. Backend Compose defines PostgreSQL, MinIO, an AI service and the NestJS backend. Check `http://localhost:3000/v1/health` before launching the app.

Copy [dev.example.json](../env/dev.example.json) to `env/dev.json` if a local config is needed. Set `ENV_NAME` to `dev` and `API_BASE_URL` to `http://10.0.2.2:3000/v1` on an Android emulator or `http://localhost:3000/v1` on an iOS simulator. Use a trusted HTTPS endpoint on a physical device.

```powershell
flutter pub get
flutter run --flavor dev -t lib/main.dart --dart-define-from-file=env/dev.json
```

Sign in to the local app and open **Profile → Status** to see the health probe. See the [backend operations docs](https://github.com/aabdulrafay/healthdastaanbackend/blob/development/docs/README.md) and [mobile deployment](DEPLOYMENT.md).

Dev and staging require an explicit `API_BASE_URL` at startup. Build a dev emulator APK with `flutter build apk --debug --flavor dev --dart-define=ENV_NAME=dev --dart-define=API_BASE_URL=http://10.0.2.2:3000/v1`. Set `ANDROID_HOME` and point the ignored `android/local.properties` at the installed Android SDK when it is outside the default location.

## Git hooks

Run `powershell -ExecutionPolicy Bypass -File scripts\setup-git-hooks.ps1` on Windows or `sh scripts/setup-git-hooks.sh` on Linux and macOS once per clone. It points this clone at the authorship hooks in `.githooks/` and checks that your Git email is allowed. See [Git authorship governance](GIT_GOVERNANCE.md).

## S2-3 verification on 2026-12-06

Flutter 3.44.8 reported no analyzer issues and passed all 97 tests. The suite covers the restricted application methods, corrected OpenAPI token responses, the English and Urdu error catalogue, OTP and credential UI states, and coded PHR payloads.

The dev debug APK built successfully at build/app/outputs/flutter-apk/app-dev-debug.apk. The Windows workspace used a local Android SDK and JDK 17. Because the app and Dart pub cache were on different drives, Gradle received kotlin.incremental=false and kotlin.compiler.execution.strategy=in-process for the successful verification build. Device-level file picking and live backend application review were outside this verification run.


## Android release verification

Use an approved Flutter and Android SDK installation. The example uses a reserved synthetic API origin.

```powershell
flutter build apk --release --flavor prod --obfuscate --split-debug-info=.dart_tool/c1-release-symbols --dart-define=ENV_NAME=prod --dart-define=API_BASE_URL=https://example.invalid/v1
```

Keep the symbol files private. Install the release artifact on a test phone to check capture protection, masking transitions, English and Urdu layouts, focus and contrast. Use an approved non-production environment and synthetic accounts for OTP delivery, payment and document storage checks.
