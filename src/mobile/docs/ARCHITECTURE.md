> Status: Current | Last updated: 2026-12-14

# Mobile architecture

Flutter and Dart deliver patient and practitioner workflows. GoRouter owns navigation, Riverpod owns session and feature state, Dio owns HTTP, and flutter_secure_storage stores session credentials. `lib/app` wires router and theme, `lib/core` owns configuration, networking, storage and l10n, and `lib/features` groups onboarding, auth, home, PHR, consent and diagnostics. Where present, presentation calls Riverpod controllers over domain interfaces, repositories and remote data sources.

## Routes and screens

Backend paths below are relative to the configured `/v1` base. Routes in the indexed shell share a bottom navigation view.

| Route | Purpose | Backend calls |
| --- | --- | --- |
| `/splash` | Startup and session restoration | `GET /auth/me` when restoring a session |
| `/onboarding` | Introduction | None |
| `/home` | Summary and workflow shortcuts | `GET /phr/me`, `GET /phr/observations` |
| `/book-of-life` | Patient health record overview (`Health record` tab), timeline, and FHIR export | `GET /phr/me`, `GET /phr/me/timeline`, `GET /phr/observations`, `GET /phr/conditions`, `GET /phr/documents`, `GET /fhir/me/$everything` |
| `/mental-health` | Local assessment UI | None. Backend mental-health integration is Planned (not implemented). |
| `/doctors` | Practitioner directory, booking shortcuts, and access to shared patients | `GET /directory/practitioners` |
| `/doctors/:id` | Doctor profile, day/night fees, and free future slots grouped by PKT day with booking & confirmation | `GET /directory/practitioners/:id`, `GET /directory/practitioners/:id/slots`, `POST /appointments` |
| `/appointments` | Patient upcoming and past appointments (`AppStatusChip`) with reason-required cancellation | `GET /appointments/me`, `POST /appointments/:id/cancel` |
| `/doctor/schedule` | Practitioner schedule management (single or bulk PKT slots) and free slot deletion | `GET /practitioners/me/slots`, `POST /practitioners/me/slots`, `DELETE /practitioners/me/slots/:id` |
| `/doctor/appointments` | Practitioner assigned appointments list with complete (after start) and cancel controls | `GET /practitioners/me/appointments`, `POST /appointments/:id/complete`, `POST /appointments/:id/cancel` |
| `/doctor/fees` | Practitioner day/night consultation fee (`feeAmount`, `feeNightAmount`) and service mode settings | `GET /practitioners/me`, `PATCH /practitioners/me` |
| `/profile` | Cached identity, language and theme preferences, logout and navigation | `POST /auth/logout` on sign-out |
| `/status` | Backend diagnostics, reachable via Profile | `GET /health` |
| `/phr/profile` | Personal details and identifiers | `GET/PATCH /phr/me`, `POST /phr/me/identifiers` |
| `/phr/observations` | List observations | `GET /phr/observations` |
| `/phr/observations/add` | Record a self-reported observation | `POST /phr/observations` |
| `/phr/conditions` | View and record conditions | `GET/POST /phr/conditions` |
| `/phr/medications` | View prescriptions and self-reported medication | `GET /phr/medication-requests`, `GET/POST /phr/medication-statements` |
| `/phr/allergies` | View and record allergies | `GET/POST /phr/allergies` |
| `/phr/documents` | View document metadata | `GET /phr/documents` |
| `/phr/documents/upload` | Submit a document through the backend | `POST /phr/documents` |
| `/phr/contacts` | Manage emergency contacts | `GET/POST /phr/me/contacts`, `PATCH/DELETE /phr/me/contacts/:id` |
| `/consent` | View granted consents | `GET /consents/me` |
| `/consent/received` | View received consents | `GET /consents/received` |
| `/consent/grant` | Choose a practitioner and grant consent | `GET /directory/practitioners`, `POST /consents` |
| `/consent/detail` | Display the passed consent and withdraw it | `POST /consents/:id/withdraw`. Missing route data displays the consent listing. |
| `/consent/access-log` | View the patient access history | `GET /access-log/me` |
| `/shared/patients` | List consent-scoped patients | `GET /shared/patients` |
| `/shared/patient-summary` | Display allowed clinical data for a selected patient | `GET /shared/patients/:id/summary` |
| `/auth/awaiting-approval` | Show pending or rejected practitioner approval | None |
| `/auth/login` | Sign in | `POST /auth/login` |
| `/auth/register` | Register patient | `POST /auth/register/patient` |
| `/auth/register-practitioner` | Register clinician | `POST /auth/register/practitioner` |
| `/auth/forgot-password` | Request recovery OTP | `POST /auth/forgot-password` |
| `/auth/reset-password` | Set a new password using OTP | `POST /auth/reset-password` |
| `/auth/verify-otp` | Verify or resend code | `POST /auth/verify-otp`, `POST /auth/resend-otp` |

## Session, state and testing

The [router](../lib/app/router/app_router.dart) subscribes to `AuthRouterNotifier`. Startup goes through splash, signed-out users are sent to sign-in for protected routes, and backend permissions apply to all data requests. Flutter secure storage explicitly uses iOS Keychain `first_unlock`. The Android plugin uses its defaults. See the [security register](SECURITY_DECISIONS.md).

Dio interceptors add trusted-origin bearer auth and request IDs, coordinate token refresh via `POST /auth/refresh`, replay eligible requests, and clear expired sessions when refresh fails. Riverpod exposes async loading/error/data state and local controllers own form input. Error mapping converts transport and backend failures to typed exceptions and preserves request IDs for tracing. The Flutter localization delegates support English and Urdu from ARB files, with automatic Urdu RTL. Translation coverage varies by screen.

Flutter unit and widget tests cover app and service behavior, including auth interception. Use `flutter analyze` and `flutter test`. A backend-built unified timeline and document download UI are Planned (not implemented).

## Diagnostics and request settings

The diagnostics screen shows backend, database and AI health from `GET /health`. It supports pull-to-refresh and a manual refresh button, with a retry affordance on failure. The main Dio client sets 15-second connect, receive and send timeouts. The separate refresh client uses 10-second connect and receive timeouts.

Startup checks session and onboarding status during the branded splash, which runs for at least 1.8 seconds. The three-page onboarding uses a page view with progress dots and Skip, Next and Get Started controls. Completion is persisted as `hd_onboarding_completed` through the secure-storage service. The drawer asks for confirmation on sign-out.

## Practitioner application and record forms

Backend development at `50f4488` documents application access on practitioner OTP and pending or rejected login responses. The awaiting-approval route uses the separate, restricted client in [Security decisions](SECURITY_DECISIONS.md) to read status and manage evidence. The PHR client uses picked clinical documents, allergy category, type and criticality, and LOINC/UCUM vital presets.

## U2 presentation conventions

Shared widgets consume design tokens and expose live semantics for loading and errors. Use the localized catalogue for remote errors and status labels. Presentation-only formatting masks CNICs before rendering and formats selected timestamps for Pakistan workflows. Keep these display values out of request bodies. Local mental health questionnaires have no persistence, and the UI labels this limitation.

Consent scope, purpose and grantee labels are resolved in the presentation layer. The shared confirmation dialog keeps input in memory through a failed mutation attempt and routes its error through the localized error mapper. These changes preserve existing endpoint paths and request fields.

U2 keeps authentication examples, profile fallbacks, known clinical-code labels and audit vocabulary in the presentation layer. Record labels preserve server-provided descriptions for unrecognized observations. The request models continue to carry their existing codes, values and units.

Book of Life loads the patient timeline from `GET /phr/me/timeline` using the PHR repository. The overview shows backend chronology, type filters and source attribution. Document entries open through the existing authenticated document detail and in-memory viewer flow.

## C1 contract integration

The mobile app uses the existing authenticated HTTP client for contact verification, profile changes, record history and corrections, and test payments. The public feature catalogue refreshes when the application starts and returns to the foreground. CNIC re-confirmation keeps the backend response in the protected Android view’s transient state, with masking managed by the view lifecycle. See [C1 requirements traceability](REQUIREMENTS_TRACEABILITY_MATRIX.md).
