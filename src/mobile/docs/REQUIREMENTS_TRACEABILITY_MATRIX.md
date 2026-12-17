# Mobile C1 requirements traceability

## DevOps local Kind endpoint (2026-12-17)

| Requirement | Mobile implementation | Evidence and remaining verification |
| --- | --- | --- |
| Local development transport | `AppConfig` permits the isolated `localhost:8088` HTTP ingress only when `ENV_NAME=dev`; HTTPS remains required otherwise. | `test/core/config/app_config_test.dart`: dev endpoint accepted and staging endpoint rejected. Task evidence: [Phase 2 Task 2.3](../../../evidence/phase-2-task-2.3.md). This browser web build remains a synthetic local demonstration, not a patient-care deployment. |

Reviewed 2026-12-17 against backend `development` at `818a6d8`. This matrix records mobile coverage. Backend rollout and device verification are tracked separately.

| Requirement | Mobile implementation | Evidence and remaining verification |
| --- | --- | --- |
| CR-02-01 | Signup verification uses a separate phone and email challenge state, resend timer and input. Signed-in contact verification sends the proposed change and confirms it separately. | OTP widgets and auth API tests. Delivery and prior-contact notices require an approved environment. |
| CR-02-02 | Registration associates structured duplicate codes with phone, email or national identity fields and offers account recovery links. | Registration widgets and API fixtures. Live duplicate matching remains a backend check. |
| CR-02-03 | The router uses the server's status and missing fields. A denied profile-dependent action opens the same completion screen. Users can continue later and home shows the applicable reminder. | Routing widget with a synthetic account. Check patient and practitioner remediation on a phone. |
| CR-02-06 / U-17 / U-25 | Shared English and Urdu error catalogue, sanitized request reference, distinct transport errors, and startup/resume feature catalogue. Payments require an explicit enabled flag. | Catalogue and feature fixtures. Verify hosted flag changes and UI wording in both locales. |
| CR-02-07 | Clinic payment and mock checkout use the appointment hold and server fees. Simulations use the documented outcome endpoint with a stable checkout key. Appointment cards show payment and refund status. | Isolated mock checkout widgets. Live hold expiry, concurrent booking and refund execution require backend verification. |
| CR-02-09 | Shared contact, identity, names, dates, PMDC, fee, qualification year and vital validators. Searchable picks use active reference mappings when available. | Boundary and reference tests. Backend reference seed and approved unusual-value warning thresholds remain pending. |
| CR-02-11 | Android own-CNIC re-confirmation uses a transient, nonselectable view, with a 30-second maximum and immediate masking on lifecycle or session changes. | Synthetic reveal widget. Verify Android capture, recording and app-switcher behavior on a physical device. |
| CR-02-12 | Record provenance drives edit, removal and correction affordances. Requests target the recorded author. Version history uses the documented endpoint. | Isolated provenance and correction request widgets. Verify live RLS, version snapshots and FHIR after backend rollout. |
| CR-02-13 | Locked fields link to the backend profile change request flow with a reason, optional existing evidence and review status. | Locked-field widget. Approval and change effects require backend rollout. |
| Mobile security | Secure credential storage, global Android window protection, explicit release transport and backup policy, terminal-session cleanup and release build flags. | See [security decisions](SECURITY_DECISIONS.md). Verify the merged Android manifest and device behavior in the release build. |
| Mobile UI | Current mobile dispositions for U-09, U-12, U-21, U-24 and U-27. | See [mobile defects](DEFECTS.md). |

## Local verification

- Flutter analysis and the web release build passed using a synthetic API origin.
- The Android production release build passed with Dart obfuscation and split debug information. Passing `-Dorg.gradle.project.kotlin.incremental=false` through `GRADLE_OPTS` resolved the Windows cross-drive Kotlin cache failure.
- The affected suites passed 53 tests. The follow-up smoke, auth and PHR run passed 31 tests, and the final C1 widget run passed 10 tests. Practitioner and patient registration checks passed after the narrow-layout fix, including the two 410 px cases.
- All 51 internal Markdown links resolved, and `git diff --check` passed.

Physical-device checks remain open for Android capture protection and CNIC masking, touch targets, keyboard focus and contrast in both themes. Live OTP delivery, payment holds and refunds, signed document storage, RLS and FHIR require an approved backend environment. Practitioner reference seed data and unusual-vital warning thresholds still require approval.
