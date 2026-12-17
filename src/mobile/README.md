> Status: Current | Last updated: 2026-12-05

# HealthDastaan Mobile

Flutter app for patients managing their personal health record and consent, and practitioners viewing records shared with them.

```powershell
flutter pub get
flutter run --flavor dev -t lib/main.dart --dart-define-from-file=env/dev.json
```

Configure `ENV_NAME` and `API_BASE_URL` in the selected JSON file. See [local setup](docs/LOCAL_DEVELOPMENT.md) and [deployment](docs/DEPLOYMENT.md). Run `flutter analyze` and `flutter test` from the app root.

[Mobile docs](docs/README.md) · [Changelog](CHANGELOG.md) · [Backend hub on GitHub](https://github.com/aabdulrafay/healthdastaanbackend/blob/development/docs/README.md)

For a sibling backend checkout, open `../healthdastaanbackend/docs/README.md` locally.
