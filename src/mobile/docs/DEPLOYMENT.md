> Status: Current | Last updated: 2026-12-17

# Mobile deployment

The [root Docker stack](../../../docker/README.md) builds a synthetic-data Flutter web demo with Flutter 3.44.8. Its dev bundle uses `http://localhost:3000/v1`. The DevOps repository's isolated Kind profile builds the same web target with `API_BASE_URL=http://localhost:8088/v1` and serves it at `http://mobile.localhost:8088`; the 8088 HTTP exception is limited to `ENV_NAME=dev`. Every flavor requires an explicit API URL, and staging and production require HTTPS.

Use Flutter 3.44.8 as pinned by the checked-in CI workflows. Select an Android flavor and matching Dart defines file. The files under [env](../env) include dev, staging and prod templates.

- `ENV_NAME` selects dev, staging or prod.
- `API_BASE_URL` sets the NestJS gateway including `/v1`. Dev and staging require this value at startup. Supply an isolated gateway for local and automated testing.

```powershell
flutter build appbundle --release --flavor prod -t lib/main.dart --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=symbols/
```

[CI workflows](../.github/workflows) cover lint/analyze, tests, Android and web builds, and staging deployment. Flutter web is for development and staging demonstrations. For an Android emulator or iOS simulator see [local development](LOCAL_DEVELOPMENT.md). The [security register](SECURITY_DECISIONS.md) defines transport and release requirements.

## Markdown link verification

The `Documentation` workflow runs `Markdown internal links` (`markdown-links`) on pushes, pull requests, and manual runs. Lychee checks repository-local Markdown links and heading anchors offline. A broken link fails the job.

## CI build coverage

The Android workflow builds both dev and staging debug APKs. The staging packaging workflow pins Flutter 3.44.8, matching the dev, web and unit-test workflows.
