> ARCHIVED on 2026-12-05 – replaced by docs/ARCHITECTURE.md. Kept for history; do not use for development.

# HealthDastaan Mobile Application - Current State

> **Document Purpose**: Comprehensive technical overview of the current architecture, feature matrix, design system, network/storage infrastructure, security invariants, testing coverage, and deployment configurations for the HealthDastaan Flutter patient and practitioner mobile application.

---

## 1. Executive Summary

HealthDastaan Mobile Application (`healthdastaan`, `com.healthdastaan.app`) is an interoperable Personal Health Record (PHR) and mental health application developed with Flutter (Dart 3.12+ / Flutter 3.44+).

### Key Architectural Invariants
- **API Gateway Restriction**: The mobile client communicates **ONLY** with the NestJS REST API gateway (`/v1`). It never interfaces directly with PostgreSQL databases, Cloudflare R2 / MinIO storage, or external AI services.
- **Dual-Role Support**: Supports unified user accounts for both **Patients** and **Healthcare Practitioners** (Doctors, Psychiatrists, Psychologists) with role-based UI adaptations and single login credentials.
- **Target Audience Scope**: Mobile access is strictly dedicated to **Patients** and **Healthcare Practitioners (Doctors)**. Healthcare Organizations and Hospitals (`hospital_admin`, `org`) access HealthDastaan via the Web Portal at `healthdastaan.com`, while System Administrators (`admin`) access the Admin Portal at `admin.healthdastaan.com`.
- **Clinical Vitality Design System**: Built on Material 3 with a custom healthcare theme, supporting Light and Dark modes, fluid typography, and responsive clinical telemetry components.
- **Trilingual Localization & RTL**: Supports **English** (`en`), **Urdu** (`ur`, Arabic script with automatic RTL flipping and Noto Nastaliq typography), and **Roman Urdu** (`ur_Latn`).
- **Security Baseline**: Strict data classification, hardware-backed token encryption (`flutter_secure_storage`), request tracing via UUID v4 `X-Request-Id`, and automatic silent token refresh handling.

---

## 2. Directory Structure & Architecture

The codebase follows a **Feature-First Clean Layered Architecture**:

```
healthdastaanmobileapp/
├── .github/workflows/
│   ├── ci.yml                     # GitHub Actions CI workflow (Lint, Test, Web Build, Dev APK)
│   └── staging-deploy.yml         # Staging deployment pipeline
├── android/                       # Native Android configuration (Flavors: dev, staging, prod)
├── assets/
│   ├── fonts/                     # Bundled Noto Nastaliq Urdu typeface (NotoNastaliqUrdu-Regular.ttf)
│   └── images/                    # Official branding logo assets (logo.png, logo-black.png, logo-white.png, favicon.ico)
├── docs/
│   ├── BACKEND_LOCAL.md           # Local Docker Compose & emulator network guide
│   ├── SECURITY_DECISIONS.md      # Unified Architectural & Security Decisions Register (ADRs & SDRs)
│   └── mobile app current state.md# This current state report
├── env/
│   ├── dev.example.json           # Template for dev environment (uses 10.0.2.2:3000)
│   ├── staging.example.json       # Template for staging QA environment
│   └── prod.example.json          # Template for production environment
├── ios/                           # Native iOS configuration (Schemes & xcconfig for dev, staging, prod)
├── lib/
│   ├── main.dart                  # App entry point initializing ProviderScope
│   ├── app/
│   │   ├── app.dart               # HealthDastaanApp root widget (MaterialApp.router, theme, locale, error boundary)
│   │   ├── router/app_router.dart # GoRouter declaration (GoRoute & StatefulShellRoute with 5 tab branches)
│   │   └── theme/
│   │       ├── app_theme.dart     # Material 3 Clinical Vitality light & dark theme definitions
│   │       └── theme_provider.dart# Riverpod ThemeModeNotifier (light, dark, system)
│   ├── core/
│   │   ├── config/
│   │   │   ├── app_config.dart    # AppConfig loaded via --dart-define-from-file with web CORS proxy detection
│   │   │   └── app_environment.dart # AppEnvironment enum (dev, staging, prod)
│   │   ├── error/
│   │   │   └── app_exception.dart # Sealed AppException hierarchy (ApiException, NetworkException, UnauthorizedException, etc.)
│   │   ├── l10n/
│   │   │   ├── arb/               # ARB files (app_en.arb, app_ur.arb, app_ur_Latn.arb)
│   │   │   ├── generated/         # Generated localization delegates
│   │   │   └── l10n.dart          # LocaleNotifier, AppLanguage enum, RTL helper extensions
│   │   ├── network/
│   │   │   ├── auth_interceptor.dart # QueuedInterceptor for Bearer tokens & 401 silent token refresh
│   │   │   ├── dio_client.dart    # Global dioProvider with timeout & interceptors configuration
│   │   │   ├── error_mapper.dart  # ErrorMapper converting DioException & JSON into AppException
│   │   │   └── request_id_interceptor.dart # Attaches UUID v4 X-Request-Id header to every request
│   │   ├── storage/
│   │   │   └── secure_storage_service.dart # SecureStorage, FlutterSecureStorageService & TokenStorage
│   │   ├── utils/
│   │   │   ├── auth_validator.dart# RFC 5322 email, E.164 phone, CNIC, OTP, password strength validator
│   │   │   ├── cnic_input_formatter.dart # Auto-formatting TextInputFormatter for Pakistani CNIC (XXXXX-XXXXXXX-X)
│   │   │   ├── global_error_boundary.dart # Catch-all Flutter widget build error boundary
│   │   │   └── offline_banner.dart# Connectivity overlay banner for offline notifications
│   │   └── widgets/
│   │       └── clinical_vitality_components.dart # ClinicalCard, ClinicalStatusChip, ClinicalVitalsTracker
│   └── features/
│       ├── auth/
│       │   ├── application/
│       │   │   └── auth_controller.dart # AuthController state notifier managing AuthState lifecycle
│       │   ├── data/
│       │   │   ├── auth_remote_data_source.dart # AuthRemoteDataSource calling NestJS /v1/auth endpoints
│       │   │   ├── auth_repository_impl.dart    # AuthRepositoryImpl orchestrating network & storage
│       │   │   └── models/
│       │   │       ├── auth_response_dto.dart   # DTO for POST /v1/auth/login response
│       │   │       ├── register_patient_request.dart # DTO for POST /v1/auth/register/patient
│       │   │       └── register_practitioner_request.dart # DTO for POST /v1/auth/register/practitioner
│       │   ├── domain/
│       │   │   ├── auth_repository.dart # Abstract AuthRepository contract
│       │   │   ├── auth_state.dart      # Sealed AuthState hierarchy (Initial, Loading, Authenticated, Unauthenticated, OtpRequired, Error)
│       │   │   └── user_entity.dart     # UserEntity domain model with dual-role getters & initials helper
│       │   └── presentation/
│       │       ├── login_screen.dart    # Login screen with identifier type detection & failed attempt tracking
│       │       ├── register_screen.dart # Patient registration with 5-point password meter & CNIC formatting
│       │       ├── register_practitioner_screen.dart # Doctor credentialing screen (PMDC, specialty, qualifications)
│       │       ├── verify_otp_screen.dart  # 6-digit PIN input with auto-advance, paste support, and 60s countdown
│       │       ├── forgot_password_screen.dart # Password reset request screen
│       │       └── reset_password_screen.dart  # Password reset OTP verification and new password entry
│       ├── home/
│       │   └── presentation/
│       │       ├── home_shell_screen.dart       # Persistent 5-tab NavigationBar shell container
│       │       ├── home_tab_screen.dart         # Home tab with vitality hero card & telemetry trackers
│       │       ├── book_of_life_tab_screen.dart # Book of Life PHR narrative & timeline tab
│       │       ├── mental_health_tab_screen.dart# Mental health affective index & screening tab
│       │       ├── doctors_tab_screen.dart      # Doctor consultations & consent governance tab
│       │       └── profile_tab_screen.dart      # User profile tab with credentials, practitioner portal link, & theme switcher
│       └── status/
│           ├── application/health_controller.dart # HealthController AsyncNotifier for system health
│           ├── data/health_repository.dart       # HealthRepository calling GET /v1/health
│           ├── domain/health_status.dart         # HealthStatus Freezed model supporting NestJS Terminus
│           └── presentation/status_screen.dart   # System status screen verifying NestJS, Postgres, and AI services
├── scripts/
│   ├── dev_cors_proxy.js          # Local Node.js CORS proxy for web browser development
│   └── tasks.ps1                  # Windows PowerShell script runner for dev tasks
├── test/                          # 12 comprehensive unit, widget, and integration test suites
├── Makefile                       # Developer CLI automation Makefile
└── pubspec.yaml                   # Package manifest & dependencies
```

---

## 3. Core Frameworks & Dependencies

| Dependency | Version | Purpose |
| :--- | :--- | :--- |
| `flutter_riverpod` | `^3.4.3` | Reactive state management, dependency injection, and AsyncNotifiers |
| `go_router` | `^17.5.0` | Declarative routing with `StatefulShellRoute` for persistent bottom tabs |
| `dio` | `^5.11.1` | HTTP client with interceptors for auth tokens, request IDs, and error mapping |
| `flutter_secure_storage` | `^11.2.0` | Hardware-backed KeyStore/Keychain token & session storage |
| `freezed_annotation` | `^3.1.0` | Immutable data model code generation |
| `json_annotation` | `^4.12.0` | Type-safe JSON serialization/deserialization |
| `google_fonts` | `8.2.1` | Typography loading (Plus Jakarta Sans) |
| `intl` | `^0.20.2` | Internationalization and date formatting |
| `uuid` | `^4.6.0` | UUID v4 generation for `X-Request-Id` headers |

---

## 4. Environment & Deployment Flavors

The application supports three distinct environment build flavors controlled via `--dart-define-from-file`:

| Flavor | Environment Name | Android Package ID | iOS Bundle ID | App Display Name | Default API Base URL |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`dev`** | `dev` | `com.healthdastaan.app.dev` | `com.healthdastaan.app.dev` | HealthDastaan Dev | `http://10.0.2.2:3000/v1` (Android Emulator) / `http://localhost:3000/v1` (iOS/Web) |
| **`staging`** | `staging` | `com.healthdastaan.app.staging` | `com.healthdastaan.app.staging` | HealthDastaan Staging | `https://api.healthdastaan.com/v1` |
| **`prod`** | `prod` | `com.healthdastaan.app` | `com.healthdastaan.app` | HealthDastaan | `https://api.healthdastaan.com/v1` |

### Web Browser CORS Support
When running locally on web browsers (`localhost`), standard cross-origin security blocks direct calls to production endpoints. The app automatically detects web localhost environments in `AppConfig` and routes traffic through `scripts/dev_cors_proxy.js` on port `3000`.

---

## 5. Subsystem Implementation State

### 5.1 Authentication & User Lifecycle (`lib/features/auth`)
- **Dual Role System**: `UserEntity` models roles (`patient`, `practitioner`, or both). If a patient registers as a doctor using their existing email or phone, their profile is linked automatically into a dual-role account.
- **Identifier Handling**: Accepts Email or Mobile Phone. Phone numbers are automatically normalized to E.164 international format (`+923001234567`).
- **Patient Registration**: Features name fields, Pakistani CNIC auto-formatting (`XXXXX-XXXXXXX-X`), Date of Birth picker, gender selection, 5-point password strength meter, and clinical data consent confirmation.
- **Practitioner Credentialing**: Collects PMDC / medical council license numbers, 14 specialty categories (Psychiatrist, Clinical Psychologist, General Physician, etc.), registration authority, country, qualifications, and clinical bio.
- **OTP Verification**: 6-digit PIN input with automatic focus advance, clipboard paste support, 60-second countdown timer for resend requests, and account activation modal.
- **Password Security Meter**: Evaluates 5 complexity rules in real time: (1) 8+ characters, (2) Uppercase letter, (3) Lowercase letter, (4) Numeric digit, (5) Special character.
- **Account Lockout Resilience**: Displays warning indicators after 3 failed login attempts and catches 403 Forbidden responses to display an administrative account restriction modal.

### 5.2 Network Architecture & Interceptors (`lib/core/network`)
- **`RequestIdInterceptor`**: Injects a unique UUID v4 `X-Request-Id` into every HTTP request header for end-to-end tracing across backend microservices.
- **`AuthInterceptor`**: Extended `QueuedInterceptor` that attaches `Authorization: Bearer <accessToken>` to non-public endpoints. On receiving a `401 Unauthorized`, it queues requests and executes a silent token refresh via `POST /v1/auth/refresh`. If refresh fails, it purges local secure storage and triggers `sessionExpiryProvider`.
- **`ErrorMapper`**: Maps backend JSON error structures (`{ statusCode, errorCode, message, requestId }`) and Dio transport errors into typed `AppException` subclasses (`ApiException`, `UnauthorizedException`, `ForbiddenException`, `NotFoundException`, `ServiceUnavailableException`, `ServerException`, `NetworkException`).

### 5.3 Token & Session Storage (`lib/core/storage`)
- **`SecureStorage` Interface**: Abstract interface implemented by `FlutterSecureStorageService`. Uses hardware-backed KeyStore on Android and Keychain accessibility `first_unlock` on iOS, with an in-memory fallback for web and restricted testing environments.
- **`TokenStorage`**: Encapsulates CRUD operations for access tokens (`hd_access_token`), refresh tokens (`hd_refresh_token`), and cached user profile JSON (`hd_user_session`).

### 5.4 Navigation, Onboarding & Auth Guard (`lib/app/router`, `lib/features/onboarding`, `lib/app/theme`)
- **`SplashScreen`** ([`lib/features/onboarding/presentation/splash_screen.dart`](../../lib/features/onboarding/presentation/splash_screen.dart)): Displays HealthDastaan logo branding for a minimum of 1.8 seconds while checking token validity and onboarding status.
- **`OnboardingScreen`** ([`lib/features/onboarding/presentation/onboarding_screen.dart`](../../lib/features/onboarding/presentation/onboarding_screen.dart)): 3-screen `PageView` onboarding flow (1. "Your Health Record, Always With You", 2. "Share With Consent", 3. "Smart Mental Health Support") with dot indicators, Next/Skip/Get Started controls, storing `hd_onboarding_completed` in hardware-backed `SecureStorage`.
- **`AuthGuard`** ([`lib/app/router/auth_guard.dart`](../../lib/app/router/auth_guard.dart)): Declarative `GoRouter` redirect guard listening to `authControllerProvider`:
  - Unauthenticated users attempting to access protected internal routes (`/home`, `/book-of-life`, `/mental-health`, `/doctors`, `/profile`, `/status`, `/phr/*`) are redirected to `/auth/login`.
  - Authenticated users attempting to access `/auth/login`, `/auth/register`, `/onboarding`, or `/splash` are redirected to `/home`.
- **`GoRouter` Navigation**: Configures persistent tab navigation via `StatefulShellRoute.indexedStack` across 5 primary branches (`/home`, `/book-of-life`, `/mental-health`, `/doctors`, `/profile`) plus standalone subroutes.
- **`AppDrawer`** ([`lib/core/widgets/app_drawer.dart`](../../lib/core/widgets/app_drawer.dart)): HCI-focused left navigation side drawer featuring user avatar, initials, role badges, active item highlighting (`NavigationDrawer` / Material 3 spec), role-based menu sections, theme mode & language switches, and error-preventative sign-out confirmation.
- **Clinical Vitality Design System Tokens & Reusable Component Guidelines**:
  - **Brand Tokens**: Primary `#193869`, Secondary `#234E92`, Accent `#D29538`, Cyan `#00A896`, Emerald `#00875A`, Slate `#0F1A24`.
  - **Typography**: Display/Main Headings (24–28sp `w800`), Section Headings (18–20sp `w700`), Body Text (14–16sp `w400`/`w500`), Captions (11–12sp `w700`).
  - **Layout & Spacing**: Horizontal screen padding 16–20 dp, Section spacing 24 dp, Card corner radius 12–16 dp, Minimum touch target **48 × 48 dp**.
  - **Reusable UI Library** ([`lib/core/widgets/app_design_system_components.dart`](../../lib/core/widgets/app_design_system_components.dart)):
    - `AppCard`: Standard design system card container with optional 4px clinical telemetry indicator bar.
    - `AppSectionHeader`: Section title with subtitle and optional action button.
    - `AppPrimaryButton`: High-contrast filled action button with 48dp minimum touch target height.
    - `AppSecondaryButton`: Outlined action button with 48dp minimum touch target height.
    - `AppStatusBadge`: Telemetry status badge.
    - `AppEmptyState`: Human-centered empty state placeholder.
    - `AppErrorState`: System notice error card with retry callback.
    - `AppBottomSheet`: Standard modal bottom sheet container with rounded top corners.
  - `ClinicalStatusChip`: Pill badges with clinical status colors (`cleared`, `review`, `urgent`).
  - `ClinicalVitalsTracker`: Gradient track progress meters for vital metrics (Heart Rate, Oxygen SpO2, Blood Pressure).
- **Internationalization & RTL**: Supports English, Urdu, and Roman Urdu. Uses `NotoNastaliqUrdu` font with automatic RTL text directional flipping when Urdu is active.

### 5.5 System Health Telemetry (`lib/features/status`)
- **`StatusScreen`**: Provides end-to-end verification calling `GET /v1/health`. Inspects and renders real-time status for:
  - NestJS REST Core (`/v1`)
  - Relational PostgreSQL Database
  - Mental Health AI Health Service

### 5.6 Personal Health Record / PHR (`lib/features/phr`)
- **Architecture**: Clean Layered Architecture (`domain`, `data`, `application`, `presentation`).
- **Data Models**: `PatientProfileModel`, `PatientIdentifierModel`, `ObservationModel` & `ObservationComponentModel` (Vitals & Labs), `ConditionModel`, `MedicationRequestModel`, `AllergyModel`, `DocumentReferenceModel`, `PhrPaginatedList` & `PhrMeta`.
- **Zero Client Trust**: All `/v1/phr/*` requests extract `patientId` server-side from JWT session tokens.
- **Controllers & State**:
  - `PatientProfileController`: Manages demographic profile updates & national identity credential (CNIC) registration.
  - `ObservationsController`: Manages vitals (Heart rate, Blood pressure, SpO2, Body temp) & lab findings with category filtering & pagination.
  - `ConditionsController`: Manages diagnoses & conditions list with clinical status filters (`active`, `resolved`).
  - `DocumentsController`: Handles clinical document references & multipart file uploads (PDF, JPEG, PNG) to Cloudflare R2 / S3 storage.
  - `MedicationsController` & `AllergiesController`: Manage prescriptions & allergy intolerances.
- **Screens**:
  - `BookOfLifeTabScreen`: Main longitudinal PHR hub displaying profile hero card, vitals telemetry cards, active conditions, documents, & quick action buttons.
  - `PatientProfileScreen`: Detailed patient demographics & identity credential registration.
  - `ObservationsListScreen` & `AddObservationScreen`: Paginated vitals & lab findings list + vital sign recording form.
  - `ConditionsListScreen`: Diagnoses & active conditions list + diagnosis recording form.
  - `DocumentsListScreen` & `UploadDocumentScreen`: Medical reports list + multipart report upload form.

### 5.7 Consent & Privacy Governance (`lib/features/consent`)
- **Zero-Trust Security**: Server-authoritative patient identity extraction from JWT session (`POST /v1/consents`, `GET /v1/consents/me`).
- **Data Models**: `ConsentModel` (grantee info, clinical data scope, authorized purpose, period start/end, status, withdrawal notes), `GranteeModel`, `AccessLogModel` (forensic audit events), `ConsentPaginatedList` & `ConsentMeta`.
- **Controllers**:
  - `MyConsentsController`: Manages consents list, status filtering (`active`, `withdrawn`, `expired`), pagination, and withdrawal revocation.
  - `GrantConsentController`: Handles time-bound, purpose-restricted access grant form submission.
  - `AccessLogController`: Manages append-only access audit trail with outcome filtering (`granted`, `denied`).
- **Screens**:
  - `MyConsentsScreen`: Patient consent policies list with status badges, status filter chips, and FAB to grant new access.
  - `GrantConsentScreen`: Form to grant access to practitioners or institutions with data scope, medical purpose, future expiry date picker, and UUID presets.
  - `ConsentDetailScreen`: Full detail view of a consent policy with red revocation button & confirmation modal (purges vector knowledge embeddings).
  - `AccessLogScreen`: Append-only forensic audit trail detailing all access checks, timestamps, actors, and outcomes.

---

## 6. Testing & Quality Assurance State

The codebase enforces strict code quality and includes 12 automated test suites:

```
test/
├── app_smoke_test.dart                            # Full widget tree smoke test
├── core/
│   ├── network/
│   │   ├── auth_interceptor_test.dart            # Silent 401 refresh, queuing, & token attach tests
│   │   └── error_mapper_test.dart                # DioException & backend JSON error mapping tests
│   └── utils/
│       └── auth_validator_test.dart              # E.164 phone, CNIC, email, & password strength tests
└── features/
    ├── auth/
    │   ├── auth_api_integration_test.dart        # End-to-end auth API flow integration tests
    │   ├── auth_controller_test.dart             # AuthController state transition unit tests
    │   ├── auth_repository_test.dart             # AuthRepository storage & network integration tests
    │   ├── login_screen_test.dart                # Login UI validation & submit tests
    │   ├── register_practitioner_screen_test.dart# Doctor registration widget tests
    │   ├── register_screen_test.dart             # Patient registration widget tests
    │   └── verify_otp_screen_test.dart           # OTP PIN input & resend timer widget tests
    └── status/
        └── status_screen_test.dart               # System status screen rendering & refresh tests
```

### Static Analysis
All code complies with the strict `very_good_analysis` linter rules (`flutter analyze`).

### Continuous Integration (CI)
GitHub Actions workflow (`.github/workflows/ci.yml`) automatically executes on every push and pull request:
1. Java 17 & Flutter SDK setup.
2. Localization & code generation (`build_runner`).
3. Static analysis (`flutter analyze`).
4. Automated unit/widget test suite execution with coverage (`flutter test --coverage`).
5. Web staging bundle compilation validation.
6. Dev debug APK build compilation validation.

---

## 7. Single Decision File Architecture

All architectural and security decision records are consolidated into a single decision file:
- **Decision File Path**: `docs/SECURITY_DECISIONS.md`
- **Contents**: Combines architectural decision records (ADRs 001–006) and security decision records (SDRs SEC-001–SEC-012), data classification matrix, threat mitigations, assumptions, and PR security checklists.

---

## 8. Summary of Active Application Status

| Module | Status | Verification Path |
| :--- | :--- | :--- |
| **Authentication & Auth State** | **Operational** | `test/features/auth/` |
| **Doctor/Practitioner Credentialing** | **Operational** | `test/features/auth/register_practitioner_screen_test.dart` |
| **Patient Registration & CNIC Validation** | **Operational** | `test/features/auth/register_screen_test.dart` |
| **6-Digit OTP Verification** | **Operational** | `test/features/auth/verify_otp_screen_test.dart` |
| **Network Tracing & Silent Refresh** | **Operational** | `test/core/network/` |
| **Secure Token Storage** | **Operational** | `lib/core/storage/secure_storage_service.dart` |
| **Clinical Vitality UI & Telemetry** | **Operational** | `lib/core/widgets/clinical_vitality_components.dart` |
| **Multilingual & Nastaliq RTL** | **Operational** | `lib/core/l10n/` |
| **System Health Check (GET /v1/health)** | **Operational** | `test/features/status/status_screen_test.dart` |
| **CI Build & Validation Pipeline** | **Operational** | `.github/workflows/ci.yml` |
