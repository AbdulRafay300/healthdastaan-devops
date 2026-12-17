> ARCHIVED on 2026-12-05 – replaced by docs/ARCHITECTURE.md. Kept for history; do not use for development.

# HealthDastaan Web — Details, Current State & Full Implementation Plan

## 1. Purpose

This document is the working source of truth for the HealthDastaan web client. It records:

- what is currently implemented;
- what is still mocked or incomplete;
- how the web client communicates with the backend;
- reusable rules for adding future features safely;
- code complexity and API utilization standards (ADR-021 & DEC-030); and
- the complete order of work for delivering the production-ready application.

The web client is a single Next.js App Router application containing the doctor and organization portals. This website is for professional users (practitioners, specialists, clinics, hospitals, laboratories); patients use the supported patient mobile channel rather than this website. The backend remains the authority for authentication, authorization, consent, patient data, auditability, and business rules.

---

## 2. Current Web State

### 2.1 Implemented Foundation & Live Authentication

- **Next.js App Router & Build**: Next.js 16 (Turbopack) with strict TypeScript (`tsconfig.json`), ESLint, and a standalone Docker build.
- **Portals (Professional Scope)**:
  - `/doctor` for clinicians and specialists (clinical dashboard, patient list, appointments, medical records, mental health module).
  - `/org` for healthcare organizations (organization overview, clinicians & staff, facility reports, consent audits, FHIR interoperability nodes).
- **Public & Onboarding Routes**:
  - `/` (landing page with clinical telemetry preview, dual-role onboarding links).
  - `/about`, `/services`, `/contact`, `/mobile-app`.
  - `/login` (supporting email and Pakistani E.164 phone numbers with rate-limit and lockout messaging).
  - `/doctor/signup` (practitioner registration with PMDC license verification and category enums).
  - `/org/signup` (healthcare facility onboarding for hospitals, clinics, labs).
  - `/verify-otp` (6-digit OTP verification with search parameter pre-fill and direct navigation).
  - `/forgot-password` (anti-enumeration password reset dispatch).
  - `/reset-password` (6-digit OTP reset with token family revocation).
  - `/unauthorized` and custom 404 page.
- **Production-Ready Professional Authentication**:
  - `auth-contracts.ts`: Fully typed DTOs for login, practitioner registration, organization onboarding, OTP verification, password recovery/reset, token rotation, and logout.
  - `auth-service.ts`: Live integration with backend `/v1/auth/*` and `/v1/organizations/*` endpoints.
  - `session-store.ts`: In-memory and session-storage tokens with concurrency-safe refresh token locking to eliminate token family reuse race conditions.
  - Complete cookie lifecycle: `portal_role` cookie set on login and purged on `logout()`.
  - Dynamic dual-role resolution: smooth handling of accounts holding both doctor and organization roles (`["practitioner", "org_owner"]`).
- **Shared UI & Primitives**: Lightweight hand-written component library in `src/components/ui/` (`Button`, `Input`, `Label`, `Card`, `Badge`, `Alert`, `BrandEmblem`) styled with Tailwind CSS.
- **Official Branding**: Centralized official SVG/PNG logos (`logo.png`, `logo-black.png`, `logo-white.png`) and generated `favicon.ico`.
- **Localization (i18n)**: English (`en`) and Urdu (`ur`) message catalogs in `messages/` with cookie-backed language switching and dynamic `dir="rtl"` layout direction.
- **API Transport**: Centralized typed `apiClient` with base-URL selection, JSON serialization, query parameter handling, `X-Request-Id` correlation, and normalized `ApiError` / `ApiTransportError`.
- **Automated Verification**:
  - 100% passing Vitest test suites (32 tests across 3 suites).
  - 100% passing Playwright smoke tests (5 tests covering public landing, auth form shells, onboarding routes, 403 guards, and Urdu RTL flipping).
  - 0 TypeScript compilation errors (`tsc --noEmit`).
  - 0 ESLint warnings or errors (`eslint .`).
  - 100% successful Next.js production build (27 static and dynamic routes generated).
- **Session & Navigation Refinements**:
  - Authenticated session redirection: visiting `/` while logged in automatically routes to the user's active portal dashboard (`/doctor` or `/org`).
  - Active session detection on `/login`: authenticated users see their active session workspace card with quick access to their dashboard and a "Sign Out / Switch Account" button while the raw sign-in input form remains cleanly hidden.
  - Reactive header & portal controls: `PublicHeader` and `PortalLayout` both surface prominent "Sign Out" actions and dashboard navigation dynamically synchronized across tabs and windows using `useSyncExternalStore`.
  - Confirmed Session Termination: all "Sign Out" actions trigger an accessible `LogoutConfirmDialog` modal. Confirming invokes `POST /v1/auth/logout` sending `{ refreshToken }` to revoke credentials on the backend before clearing browser state.
  - Dedicated Role Boundaries: platform admins (`admin`) and patients (`patient`) are blocked from logging in with helpful instructions (patients are guided to download the mobile app; admins are directed to infrastructure tools).
  - OTP-Only Password Recovery: password reset requires only the 6-digit verification code and new password, removing all user UUID inputs.
  - Active Rate Limiting: 60-second cooldown timer activates upon 5 failed login attempts or backend HTTP 429 response, displaying a real-time countdown.
  - Complete Edge Route Matrix: authenticated users attempting to access guest auth routes (`/login`, `/signup`, `/doctor/signup`, `/org/signup`, `/forgot-password`, `/reset-password`) are seamlessly redirected to their respective dashboard (`/doctor` or `/org`). Cross-portal access between Doctor and Organization routes is strictly blocked.

### 2.2 Deliberate Portal Stubs & Backend Contract Boundaries

The following items are intentional boundaries pending backend clinical feature integration:

- Portal pages display protected dashboard shells and honest contract-pending states rather than fabricated clinical or staff records.
- Complete appointments, staff invitation mutations, and clinical records DTOs await backend domain feature deployment.
- Public-facing copy avoids internal engineering terms and explains privacy, sharing choices, and connected care in plain language.
- Professional-only web scope is strictly observed: patient web onboarding is disabled; patients use the mobile client.

---

## 3. Backend Details and Integration Contract

### 3.1 Backend Responsibilities

The NestJS backend is the sole authority for:

- credential verification and dual-token issuance;
- constant-time bcrypt verification and anti-enumeration defenses;
- token signature, expiry validation, and replay family revocation;
- role and organization membership authorization;
- patient consent and purpose-of-use enforcement;
- FHIR interoperability and multi-tenant isolation; and
- rate limiting (5 req/min on `/v1/auth/login`) and security audit logging.

### 3.2 Transport and URL Rules

| Context             | Configuration              | Expected Use                                                                    |
| :------------------ | :------------------------- | :------------------------------------------------------------------------------ |
| Browser/client code | `NEXT_PUBLIC_API_BASE_URL` | Public backend URL (`https://api.healthdastaan.com` or `http://localhost:3000`) |
| Next.js server code | `INTERNAL_API_BASE_URL`    | Docker-network backend URL (`http://backend:3000`)                              |
| Backend API version | `/v1`                      | Prepend to all relative endpoint paths                                          |
| Tracing             | `X-Request-Id`             | Unique UUID sent with every request; preserved in `ApiError`                    |

### 3.3 Verified Authentication & Organization Endpoints

| Method   | Endpoint                               | Auth   | Description                                                              |
| :------- | :------------------------------------- | :----- | :----------------------------------------------------------------------- |
| `POST`   | `/v1/auth/login`                       | None   | Authenticate with email or phone & password (5 req/min rate limit)       |
| `POST`   | `/v1/auth/register/practitioner`       | None   | Register doctor, PMDC license, category; auto-provisions clinic practice |
| `POST`   | `/v1/organizations/register`           | None   | Register hospital/clinic/lab; sets status to `pending`                   |
| `POST`   | `/v1/auth/verify-otp`                  | None   | Verify 6-digit code for account activation or password reset             |
| `POST`   | `/v1/auth/forgot-password`             | None   | Request password reset code (anti-enumeration safe)                      |
| `POST`   | `/v1/auth/reset-password`              | None   | Set new password with 6-digit OTP code                                   |
| `POST`   | `/v1/auth/refresh`                     | None   | Rotate refresh token with replay theft detection                         |
| `POST`   | `/v1/auth/logout`                      | Bearer | Revoke active refresh token and terminate session                        |
| `GET`    | `/v1/auth/me`                          | Bearer | Retrieve authenticated profile with dynamic `roles` & `organizations`    |
| `GET`    | `/v1/organizations/me/api-clients`     | Bearer | List facility OAuth2 API integration clients                             |
| `POST`   | `/v1/organizations/me/api-clients`     | Bearer | Provision new OAuth2 API client credentials                              |
| `DELETE` | `/v1/organizations/me/api-clients/:id` | Bearer | Revoke facility OAuth2 API client credentials                            |
| `POST`   | `/v1/auth/client-credentials`          | Secret | Exchange OAuth2 client credentials for machine-to-machine JWT            |

---

## 4. Reusable Engineering Rules (ADR-021 & DEC-030 Alignment)

### 4.1 Algorithmic Efficiency & Performance

- Prioritize $O(1)$ HashSets/Maps and $O(n \log n)$ algorithms over nested loops.
- Prevent unnecessary React re-renders by structuring state cleanly and avoiding unneeded watchers.
- Concurrency-safe API operations: all token refresh operations use promise deduplication to eliminate race conditions.

### 4.2 Efficient API Utilization

- Use `apiClient` for all backend calls.
- Submit only fields defined in backend DTOs; trim strings and omit unsupported empty optional properties.
- Preserve `ApiError` fields and display safe, user-friendly messages.
- Never log credentials, tokens, CNICs, or patient data to console or external monitoring.

### 4.3 Zero-Client-Trust Security

- Frontend route guards and middleware are UX convenience aids only.
- The backend independently validates tokens, roles, and consent on every request.
- On logout or session expiry, purge all tokens and role cookies immediately.

---

## 5. Automated Verification Checklist

All commands executed and verified locally:

1. **TypeScript Typecheck**:
   ```bash
   npm run typecheck
   # Output: tsc --noEmit (0 errors)
   ```
2. **ESLint**:
   ```bash
   npm run lint
   # Output: eslint . (0 errors, 0 warnings)
   ```
3. **Unit Tests (Vitest)**:
   ```bash
   npm run test
   # Output: 3 test files passed, 32 tests passed
   ```
4. **Code Formatting**:
   ```bash
   npm run format:check
   # Output: All matched files use Prettier code style!
   ```
5. **Next.js Production Build**:
   ```bash
   npm run build
   # Output: Compiled successfully, 27 routes generated
   ```
