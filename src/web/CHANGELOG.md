> Status: Current | Last updated: 2026-12-18

# Web changelog

## 2026-12-18

- Added the localized public footer release-version indicator, initially `App Version: v1.0.0`, with a focused rendering test.

## 2026-12-15

- Updated `vercel.json` `X-Frame-Options` from `SAMEORIGIN` to `DENY`, disabled `X-Powered-By` via `poweredByHeader: false` in `next.config.ts`, and added `x-powered-by` header absence assertions in `e2e/cr02-refinement.spec.ts`.
- Fixed Blood Pressure (`120/80 mmHg`) display in `/doctor/records` and `/org/audits` via `formatVitalValue()` supporting systolic/diastolic `components`, added localized vital category and `Asia/Karachi` `effectiveTime` display, write-only consent empty handling, explicit record history error states, Dashboard Shared Patients navigation link, and patient search placeholder.
- Added `"cancelled"` tone to `StatusChip`, direct `"Request PMDC change"` trigger pre-selecting `registration_number`, PMDC format & reason-length validation, localized change-request field labels/modals, toast surfacing on save failures, and guidance removing broken credential upload for approved doctors.

## 2026-12-14

- Completed U1 cross-client contrast & UX heuristic polish: fixed light/dark WCAG contrast on landing CTA (`1.37:1` -> white/90 on `hd-primary`) and auth/status accents, fixed `SearchableSelect` focus ring, aligned `12px` control radii, 120/200/300/0ms motion tokens, `48px` primary button height, Urdu Nastaliq weight (`400`, `36px` line height), and `PasswordField` inline trailing toggle alignment.
- Aligned nav icons (`House`, `CalendarDays`, `FileText`), Urdu `"ہیلتھ داستان"` & `"مشترکہ مریض"` terminology, U-20 compact `BrandEmblem` vs Auth/Login full `BrandLogo` with light/dark swap, pre-hydration system theme script (`U-03`), `ErrorState` container hydration fix (`<div>`), and `StatusChip`/loading/retry states on `LockedChangeRequestsCard` and `CorrectionInboxPanel`.
- Expanded `e2e/u1-contrast-axe.spec.ts` to scan 56 route/locale/theme cases after session hydration and added the `Run Axe Contrast Checks` step to `.github/workflows/e2e-tests.yml`.
- Implemented dual-channel (phone and email) registration OTP steps, resend countdowns (including recovery flow), and inline 409 duplicate-account guidance with Sign in and Forgot password links.
- Added Zod schemas and input masks aligned with backend validation rules, searchable reference selects from `/v1/reference/*`, and field-level server error forwarding in the BFF proxy.
- Added `/doctor/profile/complete` and `/org/profile/complete`, middleware/layout profile-completion guards, completion/pending-review banners, and `PROFILE_INCOMPLETE` redirection.
- Added masked CNIC display with password-reconfirmed 30-second reveal (`POST /v1/me/identity/reveal`), authenticated phone/email verify & change OTP, and locked-field change requests with cancel and review-reset notices.
- Added clinician encounter/prescription amend modals, record version history and Edited markers, patient correction request inbox, and practitioner category capability gating.
- Added 30-minute idle timeout warning modal with BroadcastChannel multi-tab logout, `X-Background-Request: 1` polling, Active Sessions page (`/sessions`), `/v1/features` banner and nav disabling, Error reference labels, and clinic payment status / Mark paid at clinic on `/doctor/schedule`.
- Added strict CSP (`frame-ancestors 'none'`), HSTS, SSR `Cache-Control: no-store`, production console stripping, `.dockerignore` `.env`/`env/` exclusions (`CI-04`), UI contrast fixes (including enabling Axe on `/org/audits`), and documented the security headers decision in `docs/DECISIONS.md`.

## 2026-12-13

- Added Git hooks in `.githooks/`, hook setup scripts and the Commit Policy workflow, which reject automatic tool attribution, tool co-author trailers and unknown identities in new commits.
- Turned off automatic commit attribution in the shared editor and assistant settings, and pointed the assistant instruction files to `AGENTS.md`.
- Added the missing English and Urdu messages from the published API error catalogue and updated the standalone contract test catalogue.
- Fixed TypeScript configuration formatting.

## 2026-12-08

- Added refinement-phase rules to `AGENTS.md` and a `CLAUDE.md` pointer; updated the documentation index.
- Aligned sign-in and registration labels with the Doctor and Clinic/Hospital terminology in English and Urdu.
- Localized the current medications heading, distinguished Urdu Cancel from Revoke, and isolated example identifiers in Urdu authentication copy.

## 2026-12-05

- `bc715dc` Added secure BFF login and proxy, corrected professional shared-patient flows, and added Urdu RTL.
- `a7f57d1` Merged main into development.
- Reorganized the client documentation and archived historical guides.

## 2026-12-03

- `fff3ba8` Updated AGENTS and added GEMINI instructions.
- `29acb9b` Merged the Rafay branch.

- Added documentation update rules, a pull request checklist, and offline Markdown link CI. Reconciled the historical documentation with current guidance.

- Verified the documentation branch deployment checks and aligned CI with the documented test isolation and build configuration.

## 2026-12-06

- Added contract-driven organization verification and scoped practitioner onboarding with evidence actions.
- Added semantic web tokens and bilingual API error mapping.
- Replaced simulated dashboard and contact results with real figures or planned states.

## 2026-12-07

- Implemented M7-3 doctor scheduling on `/doctor/schedule` (PKT weekly view, single/bulk slot creation, free-slot deletion, appointment details modal, complete after start, cancel with required reason), added `feeNightAmount` to `/doctor/settings`, allowlisted the 6 M7 doctor appointment proxy routes in `src/lib/bff-allowlist.ts`, localized English/Urdu strings and M7 error codes (`SLOT_OVERLAP`, `SLOT_ALREADY_BOOKED`, `APPOINTMENT_NOT_CANCELLABLE`, `APPOINTMENT_NOT_COMPLETABLE`), and added Vitest + Playwright coverage.
- Fixed CI Prettier formatting drift across 12 source/test/doc files and replaced the dead `ClinicalTelemetryPreview.tsx` link in `docs/archive/HEALTHDASTAAN_PROJECT_EXPLANATION_WEB.md` so Documentation and Code Formatting CI pass.
- Applied the shared light and dark palette to public, authentication and portal routes. Bundled Plus Jakarta Sans and Noto Nastaliq Urdu and aligned the portal navigation with the shared sidebar pattern.
- Localized common navigation and form copy, added shared retry and feedback states, and standardized consent expiry and service check formats.
- Removed invented service uptime values. Added a required confirmation reason for credential deletion and API-client revocation.
- Added bilingual light and dark Playwright screenshots and axe checks using synthetic data and the existing role guards.

- Finished U3 form hint and error associations, numeric identifier masking, portal display labels, keyboard dialog handling and additional bilingual 360 px route verification.

## 2026-12-09

- Moved the Playwright API fixture to a Windows-available port and shared the port value between the fixture server and web app configuration.
- Recorded the Authorship guidance and standardized pull request template.
