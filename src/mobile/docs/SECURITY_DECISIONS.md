> Status: Current | Last updated: 2026-12-13

# Architecture & Security Decisions (Unified Decision Register)

> **MANDATORY READING**: This document is mandatory reading for every developer and AI agent before making any change touching architecture, authentication, storage, networking, permissions, logging, dependencies, builds, file uploads, analytics, or health data.  
> **RULE**: If any proposed change, user request, or task conflicts with this document, **STOP IMMEDIATELY AND ASK THE OWNER**. Never silently weaken, bypass, or disable any architectural rule, security control, or constraint. Any new decision must be recorded here in the same PR.

---

## 1. Purpose & Scope

HealthDastaan is an interoperable Personal Health Record (PHR) and mental-health tracking application handling highly sensitive patient demographic, physiological, and psychological data across Android, iOS, Web, and CI pipelines.

This document serves as the **single authoritative decision file** for the project, combining Architectural Decision Records (ADRs) and Security Decision Records (SDRs), data classification levels, non-negotiable architectural constraints, threat mitigations, and compliance baselines (HIPAA, GDPR, and medical privacy principles).

---

## 2. Data Classification Matrix

| Classification Level | Examples | Allowed On-Device Storage | May Be Logged? | May Be Cached? | Third-Party Disclosure |
|---|---|---|---|---|---|
| **Level 4: Mental-Health & Sensitive Health Data (Highest)** | PHQ-9 & GAD-7 screening scores, affective wellness notes, clinical teleconsultation notes, psychiatric records | Transient in-memory Riverpod state only. **NEVER** in SharedPreferences, SQLite, or plain text files. | **NEVER** (Strictly forbidden in logs, console, crash reports, breadcrumbs) | Transient in-memory cache only; destroyed immediately on logout or session expiry | **NEVER** under any circumstance. Must not be transmitted to external analytics, crash reporting, or external AI services. |
| **Level 3: Protected Health Information (PHI) & Identifiers** | Full name, Pakistani CNIC / National ID, Phone (E.164), Email, Date of Birth, Gender, Medical council license number | Encrypted at rest via hardware Keystore / Secure Enclave (`flutter_secure_storage`). In-memory only in Web test build. | Masked only (e.g. `+92300*****67`, `42101-*******-1`). Raw values **NEVER** logged. | Cached encrypted session JSON in `flutter_secure_storage` | None. Strictly transmitted via TLS to `/v1` backend only. |
| **Level 2: Internal Tokens & Session Credentials** | JWT Access Token (15-min lifespan), Refresh Token (UUIDv4, 7-day lifespan), Session Expiry Notifiers | `flutter_secure_storage` (explicit AES-GCM storage and Android Keystore RSA-OAEP key wrapping on Android, `KeychainAccessibility.first_unlock` on iOS). In-memory fallback on web. | **NEVER**. Bearer tokens and refresh tokens must never appear in logcat, console, or error strings. | In `flutter_secure_storage` only | Full-session credentials retain their existing `/v1/auth/*` transmission rule. Limited application bearer credentials follow the exception in section 3.1. Credentials must never go to external or presigned storage URLs. |
| **Level 1: Internal Diagnostics & Telemetry State** | UUIDv4 `X-Request-Id`, HTTP status codes, error code enums (`BAD_REQUEST`, `UNAUTHORIZED`), connectivity flags | In-memory Riverpod state | Sanitized error codes and request IDs may be logged for debugging. | Transient in memory | May be reported in sanitized error boundaries |
| **Level 0: Public App Configuration** | `API_BASE_URL`, `ENV_NAME` (`dev`, `staging`, `prod`), UI locale codes (`en`, `ur`, `ur_Latn`), theme modes | `AppConfig` Dart defines, SharedPreferences (for theme/locale preferences) | Yes | Yes | Publicly inspectable |

---

## 3. Non-Negotiable Architectural & Security Rules (MUST / MUST NOT)

1. **API Boundary**: The mobile app **MUST ONLY** communicate with the trusted NestJS REST API gateway (`/v1`). It **MUST NOT** directly connect to PostgreSQL, Redis, Cloudflare R2, MinIO, or external AI services.
2. **Secrets Zero-Tolerance**: The app **MUST NOT** contain hardcoded API keys, database credentials, encryption master keys, or passwords. All dynamic configurations are injected via `--dart-define-from-file`.
3. **Secure Storage Only**: Access tokens, refresh tokens, and cached demographic sessions **MUST** reside exclusively in `flutter_secure_storage` with hardware-backed encryption (explicit AES-GCM storage and Android Keystore RSA-OAEP key wrapping on Android, `first_unlock` Keychain accessibility on iOS).
4. **Session Termination**: On explicit logout, 401 refresh failure, or account suspension/lockout, the client **MUST** wipe all tokens, session caches, and Riverpod auth states immediately.
5. **Logging Hygiene**: Developers and agents **MUST NOT** use `print()`, `debugPrint()`, or `LogInterceptor(responseBody: true)` in code paths handling tokens, request payloads, PII, or health records.
6. **Transport Encryption**: All network traffic outside local development/debug **MUST** use HTTPS with strict TLS 1.2+. Cleartext HTTP is allowed exclusively in `dev`/`debug` builds targeting `10.0.2.2:3000`, `localhost:3000`, or the isolated DevOps Kind ingress `localhost:8088`. The 8088 origin is a local synthetic-data browser demonstration only; it is not suitable for patient care or staging/production.
7. **Presigned Upload Isolation**: When uploading medical attachments to presigned Cloudflare R2 / S3 URLs, client interceptors **MUST NOT** attach `Authorization: Bearer <token>` or internal `X-Request-Id` headers.
8. **National ID / CNIC Display**: CNICs are masked by default. The sole full-display exception is CR-02-11 for the signed-in user's own CNIC after successful backend re-confirmation. Full display is limited to 30 seconds and requires Android `FLAG_SECURE` throughout. Keep the full value only in the transient reveal view. Never persist, cache, copy, log, or expose it elsewhere. Mask immediately on backgrounding, navigation, or session expiry. All other views continue to use only masked values or server-generated HMAC-SHA256 hashes.
9. **No Client-Side Authorization Decision**: The mobile client **MUST NOT** make security or authorization decisions locally. Client roles (`patient`, `practitioner`) control UI rendering only; all privilege enforcement is executed server-side on every request.
10. **Crisis Safety Screen Inviolability**: The mental health crisis safety screen, helpline directory, and emergency assistance mechanisms **CANNOT** be hidden, toggled off, or modified by dynamic backend configuration, feature flags, or AI outputs.
11. **Web Build Limitation**: The Flutter web compilation is strictly for local developer testing and staging demonstration. It **MUST NOT** be distributed or deployed for live patient care due to browser local-storage security limitations.
12. **Mobile Target Scope**: The mobile application is strictly dedicated to **Patients** and **Healthcare Practitioners (Doctors)**. Healthcare Organizations and Hospitals (`org_staff`) access HealthDastaan via the Web Portal at `healthdastaan.com`, while System Administrators (`admin`) access the Admin Portal at `admin.healthdastaan.com`.


### 3.1 Limited practitioner application bearer

The backend may issue a 10-minute applicationToken after practitioner registration OTP or pending or rejected sign-in. This credential allows applicants to view their own application and manage evidence before professional approval. Store it under a separate secure-storage key and keep it out of full-session refresh, routes, logs and telemetry.

| Method | Exact gateway endpoint |
| --- | --- |
| GET | /v1/practitioners/me/application |
| POST | /v1/practitioners/me/credentials |
| DELETE | /v1/practitioners/me/credentials/:id, where id is a UUID |
| POST | /v1/practitioners/me/application/resubmit |

The client checks method and path before reading the credential. It binds the request to the configured trusted API origin and disables redirects on native platforms. Application credentials are not persisted or sent by the Flutter web build. Other methods, paths and absolute URL inputs are denied. The credential grants no clinical, shared-patient, dashboard, profile or refresh access. The server remains responsible for ownership, live policy and expiry. Leaving the screen through Back to sign in clears the local credential. Full-session restrictions continue to apply.

Android reads selected content through a transient read-only document grant without making a file cache. iOS opens a security-scoped document in place. File buffers are size-bounded and remain in memory for validation and upload. The FHIR bundle is shown read-only with a privacy notice.

---

## 4. Master Architectural & Security Decision Register (ADR / SDR)

### 4.1 Architectural Decision Records (ADRs)

| ID | Area | Decision | Status | Reason | How to Verify |
|---|---|---|---|---|---|
| **ADR-001** | Architecture | Feature-First Clean Layer Architecture (`domain`, `data`, `application`, `presentation`). | **Decided** | Ensures modular separation across PHR, Mental Health, Doctors, and Profile features. UI screens contain zero API or storage logic. | Inspect directory structure in `lib/features/`. |
| **ADR-002** | Naming | Base App ID `com.healthdastaan.app`, flavor IDs (`.dev`, `.staging`), Dart package `healthdastaan`. | **Decided** | Provides clean flavor isolation on Android and iOS while allowing clean relative imports (`package:healthdastaan/...`). | Check `pubspec.yaml` and `android/app/build.gradle.kts`. |
| **ADR-003** | Config | Environment handling via `--dart-define-from-file` (`env/dev.json`, `env/staging.json`, `env/prod.json`). | **Decided** | Prevents committing credentials while enabling dev emulator loopback (`10.0.2.2:3000`) and CORS web proxy. | Inspect `lib/core/config/app_config.dart`. |
| **ADR-004** | Localization | English (`en`) and Urdu (`ur`, RTL) are implemented. Roman Urdu is planned. | **Decided** | Meets accessibility needs for Pakistani patients with automatic layout direction flipping for Urdu. | Inspect `lib/core/l10n/` and `app_theme.dart`. |
| **ADR-005** | Error Mapping | Backend error mapping (`ErrorMapper`, `AppException`) with `X-Request-Id` tracing. | **Decided** | Converts Dio and backend JSON errors into typed domain exceptions (`ApiException`, `UnauthorizedException`) carrying tracing request IDs. | Inspect `lib/core/network/error_mapper.dart`. |
| **ADR-006** | Cleartext HTTP | Cleartext HTTP allowed strictly in `dev` and `debug` build manifests for local testing. | **Decided** | Permits Android emulator access to local backend (`http://10.0.2.2:3000`) while enforcing HTTPS in release builds. | Check `android/app/src/dev/AndroidManifest.xml`. |

### 4.2 Security Decision Records (SDRs)

| ID | Area | Decision | Status | Reason | How to Verify |
|---|---|---|---|---|---|
| **SEC-001** | Architecture | Mobile client restricts all outbound traffic to NestJS `/v1` gateway. | **Decided** | Prevents direct data exfiltration, bypass of RBAC, and credential leakage. | Code inspection of all Dio clients in `lib/core/network/`. |
| **SEC-002** | Storage | Use `flutter_secure_storage` for tokens & session caching. | **Decided** | Protects JWTs against physical device theft and application sandbox escape. | Verify `SecureStorage` implementation in `secure_storage_service.dart`. |
| **SEC-003** | Storage | Android AES-GCM storage with Android Keystore RSA-OAEP (SHA-256) key wrapping and iOS Keychain first_unlock. | **Decided** | flutter_secure_storage 11.2.0 removed Jetpack EncryptedSharedPreferences. Explicitly select the supported ciphers. | Inspect secure_storage_service.dart. |
| **SEC-004** | Network | Cleartext HTTP restricted strictly to debug and dev flavors. | **Decided** | Prevents Man-in-the-Middle (MitM) attacks on live patient data while permitting emulator dev (`10.0.2.2`). | Inspect `android/app/src/main/AndroidManifest.xml` (no `usesCleartextTraffic`). |
| **SEC-005** | Auth | Silent refresh on 401 via `QueuedInterceptor` with session wipe on refresh failure. | **Decided** | Prevents concurrent refresh races, loops, and gracefully purges revoked sessions. | `test/core/network/auth_interceptor_test.dart`. |
| **SEC-006** | Auth | Route protection via GoRouter auth redirect guard. | **Active** | AuthRouterNotifier drives the router-wide redirect and sends signed-out users to login for protected routes. | Inspect `lib/app/router/app_router.dart` redirect logic. |
| **SEC-007** | Screen Privacy | Enable `FLAG_SECURE` on Android and screenshot shield on iOS. | **Accepted** | Prevents automated screenshot scrapers, malicious overlay apps, and OS app-switcher thumbnail leakage of psychiatric records. | Verify `MainActivity.kt` and iOS scene lifecycle window protection. |
| **SEC-008** | Backup | Explicitly disable Android OS backups (`android:allowBackup="false"`). | **Accepted** | Default `allowBackup="true"` allows ADB extraction of application sandbox data on unencrypted user backups. | Inspect `AndroidManifest.xml` `android:allowBackup`. |
| **SEC-009** | Build | Build Android releases with Dart symbol obfuscation and keep split debug information outside distributed artifacts. | **Release procedure documented** | Store debugging symbols privately for the matching build. | Use the [local release command](LOCAL_DEVELOPMENT.md#android-release-verification). |
| **SEC-010** | Error Handling | Sanitize global error boundary to never render raw exception stack traces to users. | **Accepted** | Prevents leaking raw exception stack traces, endpoint paths, or memory dumps to users in release builds. | Inspect `lib/core/utils/global_error_boundary.dart`. |
| **SEC-011** | Network | Use platform TLS validation. Defer certificate pinning to FYP-II. | **Deferred** | Pinning requires a tested certificate rotation and recovery plan. | Record the rotation procedure before adopting pins. |
| **SEC-012** | CI/CD | Pin GitHub Actions to immutable full commit SHAs and add `dart pub audit`. | **Proposed** | Protects CI pipeline against upstream tag hijacking and vulnerable transitive dependencies. | Inspect `.github/workflows/ci.yml`. |

---

## 5. Current Gaps Matrix

| Gap ID | Area | Severity | Description | Evidence / Code Path | Status / Remediation |
|---|---|---|---|---|---|
| **GAP-01** | Data Protection | **High** | Android OS backup is enabled by default (`allowBackup` not explicitly set to `false`). | `android/app/src/main/AndroidManifest.xml` line 3 | **Closed** - Set `android:allowBackup="false"` and `android:fullBackupContent="false"`. |
| **GAP-02** | Screen Privacy | **High** | No screenshot prevention or app-switcher privacy blur (`FLAG_SECURE` missing). | `android/app/src/main/kotlin/com/healthdastaan/app/MainActivity.kt` | **Closed** - Set `FLAG_SECURE` in Android `MainActivity` and privacy blur overlay in iOS `AppDelegate`. |
| **GAP-03** | Storage | **High** | Android cipher selection relied on plugin defaults. | lib/core/storage/secure_storage_service.dart | **Addressed in code** - explicitly configures AES-GCM and Android Keystore RSA-OAEP. |
| **GAP-04** | Navigation | **Medium** | GoRouter previously lacked a global auth-state redirect. | `lib/app/router/app_router.dart` and `auth_guard.dart` | **Closed** - GoRouter uses AuthRouterNotifier.redirect and refreshListenable. |
| **GAP-05** | Error Exposure | **Medium** | `GlobalErrorBoundary` renders raw exception strings directly to the user screen. | `lib/core/utils/global_error_boundary.dart:74-82` | **Closed** - Sanitized raw exception details in non-debug release builds. |
| **GAP-06** | Network Isolation | **Medium** | Outbound requests do not strip `Authorization` / `X-Request-Id` when targeting presigned non-API URLs. | `lib/core/network/auth_interceptor.dart:48-53` | **Closed** - Added domain whitelist check stripping credentials on non-API/presigned URLs. |
| **GAP-07** | Keyboard Privacy | **Low** | Registration & demographics text fields do not explicitly disable autocomplete/suggestions on sensitive fields. | `lib/features/auth/presentation/register_screen.dart` | **Open** - Set `autocorrect: false` and `enableSuggestions: false` on national ID, phone, and clinical inputs. |
| **GAP-08** | CI Hardening | **Low** | GitHub Actions workflows use floating version tags (e.g. `@v4`, `@v2`) and lack dependency vulnerability audit. | `.github/workflows/ci.yml:22,31` | **Open** - Pin actions to immutable full SHAs and add `dart pub audit` step. |

---

## 6. Assumptions the App Depends On (Backend Owned)

The mobile client operates under the strict assumption that the NestJS backend enforces the following controls:
1. **Server-Side Authorization**: Every endpoint verifies JWT authenticity, user existence, status (`active` vs `suspended`/`blocked`), and role privileges.
2. **Rate Limiting & Lockout**: Brute-force throttling (5 failed attempts locks account for 15 minutes) is enforced by the backend.
3. **Audit Trail**: Every read and mutation of patient clinical records, prescriptions, and demographic data generates an immutable server-side audit log.
4. **Data Masking**: National identifiers (CNIC) and confidential demographic fields are masked or hashed server-side prior to JSON transmission.
5. **Feature Flag Immutability for Crisis**: Backend configuration services will never disable emergency psychological helplines or crisis safety indicators.
6. **Token Expiry**: Strict 15-minute expiration on JWT access tokens and 7-day rotation on refresh tokens with automatic family revocation on reuse.

---

## 7. Pull Request Security & Architecture Checklist

Every PR touching the mobile repository must be verified against this checklist before merging:

- [ ] **No Secrets**: No API keys, passwords, private keys, or tokens committed in code, configs, or tests.
- [ ] **Logging Clean**: Zero `print()`, `debugPrint()`, or Dio body logging on clinical or credential paths.
- [ ] **Dependencies Audited**: New dependencies reviewed for maintenance, license, and minimal scope (`dart pub audit`).
- [ ] **Permissions Justified**: No new Android permissions or iOS Info.plist strings added without explicit sign-off.
- [ ] **HTTPS Enforced**: All endpoints use TLS outside local dev emulator mappings.
- [ ] **Storage Enforced**: Sensitive tokens and PII cached only in `flutter_secure_storage`.
- [ ] **Localization Kept Safe**: No sensitive medical data or PII hardcoded in ARB string keys.
- [ ] **Automated Tests**: Unit/widget tests added covering positive and negative security/validation paths.
- [ ] **Documentation Updated**: If any architecture rule or security decision changes, `docs/SECURITY_DECISIONS.md` is updated in the same PR.

---

## 8. Dependency Policy & Release Baseline

- **Package Vetting**: Only packages with active maintenance, compatible open-source licenses (MIT, Apache 2.0, BSD), and zero open high-severity CVEs may be introduced.
- **Lockfile Integrity**: `pubspec.lock` **MUST** remain committed in version control.
- **Zero Third-Party AI / Analytics SDKs**: No third-party SDKs (e.g. Facebook SDK, Firebase Analytics, external telemetry trackers) that can ingest or snoop user interaction strings are permitted without cryptographic pseudonymization.
- **Release Compilation Flags**: Production Android APKs and App Bundles must be compiled with:
  ```bash
  flutter build appbundle --release --flavor prod -t lib/main.dart --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=symbols/
  ```
- **Web Build Restriction**: Web compilation is barred from production patient usage.

---

## 9. Secret-Leak Incident Response Protocol

If a credential, token, or private key is accidentally detected in commit history:
1. **Immediate Revocation**: Notify the backend and infrastructure owners to rotate the exposed secret immediately.
2. **Git History Scrub**: Clean the commit from all branches using `git filter-repo` or BFG Repo-Cleaner. Never rely on a forward commit that merely deletes the secret.
3. **Audit & Notification**: Inspect server access logs for any activity matching the compromised key between exposure and revocation.

---

## 10. Open Questions & Change Log

### Open Questions
1. **Biometric App Lock**: Should the mobile app require local fingerprint/FaceID re-authentication after 5 minutes of app backgrounding?
2. **Certificate Pinning**: Does the production infrastructure team support automated domain certificate rotation with backup pin sets, or will pinning risk bricking mobile clients during emergency cert renewals?
3. **Offline Caching Scope**: If offline access to longitudinal records is introduced in future milestones, what local encrypted database (e.g., SQLCipher via Drift) should be standardized?

### Change Log
- **2026-12-13**: Added commit authorship controls: local Git hooks, an allowed-identities list and the Commit Policy workflow reject automatic tool authors, tool co-author trailers and unknown identities in new commits. See [GIT_GOVERNANCE.md](GIT_GOVERNANCE.md).
- **2026-12-06**: Documented limited application bearer access, Android cipher settings, and in-memory file selection.
- **2026-12-05**: Verified the active GoRouter auth guard and reopened GAP-03 to reflect Android plugin defaults.
- **2026-11-13**: Closed high-severity mobile security gaps (GAP-01, GAP-02, GAP-05, GAP-06).
  - Disabled Android OS backup (`allowBackup="false"`, `fullBackupContent="false"`)
  - Enabled `FLAG_SECURE` on Android + iOS screen privacy blur overlay (`AppDelegate.swift`)
  - The earlier entry reported explicit Android encryptedSharedPreferences. The current constructor does not supply it.
  - Hardened AuthInterceptor against leaking tokens to presigned R2/S3 storage URLs
  - Sanitized GlobalErrorBoundary against raw stack trace leaks in release builds
- **2026-11-01**: Consolidated ADR-001 through ADR-006 into `SECURITY_DECISIONS.md` as the single authoritative decision file. Initial security architecture baseline, data classification matrix, and threat analysis established (SEC-001 through SEC-012).
