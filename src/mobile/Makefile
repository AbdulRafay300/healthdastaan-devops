.PHONY: help run-dev run-staging build-apk-dev build-apk-staging build-web-staging build-web-prod test lint gen l10n clean

help:
	@echo "HealthDastaan Flutter Makefile Commands:"
	@echo "  make run-dev           - Run app in dev flavor with env/dev.json"
	@echo "  make run-staging       - Run app in staging flavor with env/staging.json"
	@echo "  make build-apk-dev     - Build debug APK for dev flavor"
	@echo "  make build-apk-staging - Build release APK for staging flavor"
	@echo "  make build-web-staging - Build production bundle for web in staging"
	@echo "  make build-web-prod    - Build production bundle for web in prod"
	@echo "  make test              - Run all unit and widget tests"
	@echo "  make lint              - Run static code analysis"
	@echo "  make gen               - Run code generation via build_runner"
	@echo "  make l10n              - Generate localization files from ARB"
	@echo "  make clean             - Clean flutter build artifacts"

run-dev:
	flutter run --flavor dev -t lib/main.dart --dart-define-from-file=env/dev.json

run-staging:
	flutter run --flavor staging -t lib/main.dart --dart-define-from-file=env/staging.json

build-apk-dev:
	flutter build apk --debug --flavor dev -t lib/main.dart --dart-define-from-file=env/dev.json

build-apk-staging:
	flutter build apk --release --flavor staging -t lib/main.dart --dart-define-from-file=env/staging.json

build-web-staging:
	flutter build web --release -t lib/main.dart --dart-define-from-file=env/staging.json

build-web-prod:
	flutter build web --release -t lib/main.dart --dart-define-from-file=env/prod.json

test:
	flutter test

lint:
	flutter analyze

gen:
	dart run build_runner build --delete-conflicting-outputs

l10n:
	flutter gen-l10n

clean:
	flutter clean
	flutter pub get
