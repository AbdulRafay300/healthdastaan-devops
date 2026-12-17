> ARCHIVED on 2026-12-05 – replaced by docs/ARCHITECTURE.md. Kept for history; do not use for development.

# HealthDastaan Web — Project Architecture & Codebase Guide

Welcome to **HealthDastaan Web Client**! This document provides a comprehensive explanation of the entire codebase prepared so far by your friend. It explains the project's purpose, architectural decisions, every directory and file, what is currently implemented vs. what is mocked, and step-by-step instructions on how to continue developing.

---

## 📑 Table of Contents

1. [Project Overview & Core Mission](#1-project-overview--core-mission)
2. [Tech Stack & Key Libraries](#2-tech-stack--key-libraries)
3. [Core Architectural Concepts](#3-core-architectural-concepts)
   - [Unified Multi-Portal Architecture](#unified-multi-portal-architecture)
   - [Single Source of Truth (Backend Authority)](#single-source-of-truth-backend-authority)
   - [Dual-URL System (Browser vs. Docker SSR)](#dual-url-system-browser-vs-docker-ssr)
   - [Developer Mock Role & Auth System](#developer-mock-role--auth-system)
   - [Internationalization (i18n) & RTL Layout](#internationalization-i18n--rtl-layout)
4. [Complete Directory & File Breakdown](#4-complete-directory--file-breakdown)
   - [Root Configuration & Tooling](#root-configuration--tooling)
   - [Documentation (`docs/`)](#documentation-docs)
   - [Localization Strings (`messages/`)](#localization-strings-messages)
   - [End-to-End & Unit Tests (`e2e/`, `tests/`)](#end-to-end--unit-tests-e2e-tests)
   - [Source Code Deep Dive (`src/`)](#source-code-deep-dive-src)
     - [`src/middleware.ts`](#srcmiddlewarets)
     - [`src/types/`](#srctypes)
     - [`src/lib/` (Utilities & Client)](#srclib-utilities--client)
     - [`src/i18n/`](#srci18n)
     - [`src/components/ui/` (Design System Primitives)](#srccomponentsui-design-system-primitives)
     - [`src/components/layout/` & `src/components/landing/`](#srccomponentslayout--srccomponentslanding)
     - [`src/features/` (Domain Logic & Forms)](#srcfeatures-domain-logic--forms)
     - [`src/app/` (Next.js App Router Routes)](#srcapp-nextjs-app-router-routes)
5. [What is Completed vs. What Needs Your Work (Next Steps)](#5-what-is-completed-vs-what-needs-your-work-next-steps)
6. [How to Add a New Page / Feature](#6-how-to-add-a-new-page--feature)
7. [Running & Testing the Project](#7-running--testing-the-project)

---

## 1. Project Overview & Core Mission

**HealthDastaan** is an open-source, federated **Personal Health Record (PHR)** platform with an integrated mental-health telemetry module. It connects patients, medical professionals, and healthcare institutions while maintaining strict patient data privacy, consent enforcement, and HL7 FHIR interoperability.

This web application repository (`healthdastaanweb`) is a **single Next.js frontend application** that hosts **three distinct role-based portals** under one domain:

1. **Clinician / Doctor Portal** (`/doctor`): For physicians to view patient health records, vital stats, mental-health telemetry, and verified consent tokens.
2. **Healthcare Organization Portal** (`/org`): For hospital and clinic administrators to manage staff, clinical departments, and HL7 FHIR R4 interoperability federation nodes.
3. **Platform Superadmin Console** (`/admin`): For platform operators to audit security logs, monitor cluster metrics, and enforce multi-factor authentication (MFA).

---

## 2. Tech Stack & Key Libraries

| Category                 | Technology                                                                | Version           | Purpose                                                         |
| :----------------------- | :------------------------------------------------------------------------ | :---------------- | :-------------------------------------------------------------- |
| **Framework**            | [Next.js](https://nextjs.org/) (App Router)                               | `16.4.3`          | React full-stack framework with Server & Client components      |
| **Core UI**              | [React](https://react.dev/) & React-DOM                                   | `19.3.0`          | Modern component library with actions & transitions             |
| **Language**             | TypeScript                                                                | `^5`              | Strict static typing across components, APIs, and models        |
| **Styling**              | [Tailwind CSS v4](https://tailwindcss.com/)                               | `^4.3.3`          | Utility-first CSS with CSS variables and clinical design tokens |
| **Icons**                | [Lucide React](https://lucide.dev/)                                       | `^1.61.0`         | Comprehensive medical & UI icon set                             |
| **Internationalization** | [next-intl](https://next-intl-docs.vercel.app/)                           | `^4.14.9`         | English (LTR) and Urdu (RTL) language catalog management        |
| **Forms & Validation**   | [React Hook Form](https://react-hook-form.com/) + [Zod](https://zod.dev/) | `^7.91` / `^3.25` | Schema-driven form handling and error validation                |
| **CSS Utilities**        | `clsx` + `tailwind-merge`                                                 | `^2.1` / `^3.7`   | Safe conflict-free class combining (`cn()` helper)              |
| **Unit Testing**         | [Vitest](https://vitest.dev/) + React Testing Library                     | `^5.0` / `^16.3`  | Fast unit & component testing                                   |
| **E2E Testing**          | [Playwright](https://playwright.dev/)                                     | `^1.64`           | Browser automation & smoke testing across all routes            |
| **Containerization**     | Docker & Docker Compose                                                   | Multi-stage       | Production standalone runner & hot-reload dev containers        |

---

## 3. Core Architectural Concepts

Your friend implemented several key architectural patterns to ensure this project runs smoothly in production and development:

### Unified Multi-Portal Architecture

Instead of building three separate web applications, all three roles (`/doctor`, `/org`, `/admin`) are hosted in one single Next.js project. Each portal has its own layout (`src/app/doctor/layout.tsx`, `src/app/org/layout.tsx`, `src/app/admin/layout.tsx`) that wraps pages with a customized sidebar, role badges, and security checks.

### Single Source of Truth (Backend Authority)

The frontend's route guards (`middleware.ts` and `assertPortalRole`) are strictly for **user experience and navigation convenience**.

- **Important:** The NestJS backend (running at `/v1` or `api.healthdastaan.com`) is the ultimate cryptographic authority.
- Even if a user bypasses client navigation, the backend will verify JWT tokens, permissions, and patient consent contracts on **every single API request**.

### Dual-URL System (Browser vs. Docker SSR)

When Next.js runs inside a Docker container, it needs two different URLs to talk to the backend:

1. `NEXT_PUBLIC_API_BASE_URL`: Used by client-side JavaScript executing in the user's browser (e.g. `http://localhost:3000` or `https://api.healthdastaan.com`). The browser cannot access Docker network names.
2. `INTERNAL_API_BASE_URL`: Used by Server Components, Route Handlers, and SSR code running inside the container. It communicates directly over the Docker network bridge (e.g. `http://backend:3000`).
   The helper `getApiBaseUrl()` in `src/lib/config.ts` automatically switches between these based on whether code runs in the browser or on the server.

### Developer Mock Role & Auth System

Because the full NestJS authentication module is still being connected:

- The login page (`/login`) includes **Developer Fast-Track** buttons.
- Clicking **"Test as Doctor"**, **"Test as Org Admin"**, or **"Test as Platform Admin"** sets a `mock_role` cookie (`doctor`, `org`, or `admin`).
- The middleware and portal layouts check this cookie to let you immediately view and develop the dashboards without needing live backend user accounts.
- Signing out clears this cookie.

### Internationalization (i18n) & RTL Layout

- The app supports English (`en`) and Urdu (`ur`).
- When switching to Urdu, the top `<html>` tag automatically changes to `dir="rtl"`, flipping layouts correctly for right-to-left reading.
- The language preference is saved in the `NEXT_LOCALE` cookie.
- UI strings are externalized in `messages/en.json` and `messages/ur.json`.

---

## 4. Complete Directory & File Breakdown

### Root Configuration & Tooling

- [`.env.example`](../../.env.example): Template defining required environment variables (`NEXT_PUBLIC_API_BASE_URL`, `INTERNAL_API_BASE_URL`, `NEXT_PUBLIC_DEFAULT_LOCALE`, `NODE_ENV`).
- `.env.local`: Local environment configuration file containing active dev variables.
- [`package.json`](../../package.json): Lists all npm scripts (`dev`, `build`, `test`, `typecheck`, `docker:dev`, etc.) and dependencies.
- [`next.config.ts`](../../next.config.ts): Configures Next.js with `output: "standalone"` (for lightweight Docker builds) and wraps it with `next-intl/plugin`.
- [`tsconfig.json`](../../tsconfig.json): TypeScript configuration with path alias `@/*` mapped to `./src/*`.
- [`Dockerfile`](../../Dockerfile): Multi-stage Docker build:
  1. `deps`: Caches dependencies using `npm ci`.
  2. `builder`: Compiles Next.js standalone output.
  3. `runner`: Ultra-lightweight production image running under non-root user `nextjs`.
- [`docker-compose.yml`](../../docker-compose.yml): Production Docker compose running container on port `3001:3000` connected to `healthdastaan-net` network.
- [`docker-compose.dev.yml`](../../docker-compose.dev.yml): Development override with hot-reloading bind mounts.
- [`Makefile`](../../Makefile): Shortcuts for common commands (`make dev`, `make test`, `make docker-up`).
- [`vitest.config.mts`](../../vitest.config.mts): Test runner config for unit tests using jsdom.
- [`playwright.config.ts`](../../playwright.config.ts): End-to-end browser testing config.
- [`eslint.config.mjs`](../../eslint.config.mjs): ESLint 9 configuration with Next.js rules.
- [`.nvmrc`](../../.nvmrc): Specifies Node.js version `22.14.0` (LTS).

---

### Documentation (`docs/`)

- [`docs/DECISIONS.md`](../../docs/DECISIONS.md): Architectural Decision Records (ADRs) explaining why custom UI components were chosen over CLI generators, the dual-URL API system, next-intl RTL setup, role-guards, and Node 22 pinning.
- [`docs/DEPLOYMENT.md`](../../docs/DEPLOYMENT.md): Production deployment guide covering Nginx reverse proxy configuration, SSL certificates, staging setup, and internal Docker networking.

---

### Localization Strings (`messages/`)

- [`messages/en.json`](../../messages/en.json): All English strings for common elements, landing page, login form, portals, and system status.
- [`messages/ur.json`](../../messages/ur.json): Complete Urdu translation of all keys for RTL testing and native language support.

---

### End-to-End & Unit Tests (`e2e/`, `tests/`)

- [`e2e/smoke.spec.ts`](../../e2e/smoke.spec.ts): 5 Playwright smoke tests that verify:
  1. Landing page loads with branding, hero, and login CTA.
  2. `/login` renders form fields and submit button.
  3. Accessing `/doctor` without role cookie redirects to `/unauthorized`.
  4. Accessing `/doctor` with valid cookie displays portal layout.
  5. Switching to Urdu flips HTML `dir` attribute to `rtl`.
- [`tests/setup.ts`](../../tests/setup.ts): Vitest setup file extending `@testing-library/jest-dom` matchers and mocking `next/navigation`.
- [`tests/preload-zstd.cjs`](../../tests/preload-zstd.cjs): Compatibility patch for zstd compression support in test environments.

---

### Source Code Deep Dive (`src/`)

#### [`src/middleware.ts`](../../src/middleware.ts)

- Edge-level middleware executing before requests reach page handlers.
- Intercepts paths starting with `/doctor`, `/org`, and `/admin`.
- Checks for the `mock_role` cookie. If the user does not have the required role, redirects to `/unauthorized?required=[role]&current=[role]`.

#### [`src/types/`](../../src/types/index.ts)

- `index.ts`: Central TypeScript interfaces:
  - `UserRole`: `"doctor" | "org" | "admin"`
  - `UserSession`: User object shape (`id`, `email`, `name`, `role`, `organizationId`)
  - `BackendErrorPayload`: Standard NestJS error response contract (`statusCode`, `errorCode`, `message`, `requestId`)
  - `BackendHealthResponse` & `ServiceHealthIndicator`: Types for `/v1/health` diagnostics
  - `NavItem`: Navigation items for portal sidebars.

#### [`src/lib/` (Utilities & Client)](#srclib-utilities--client)

- [`config.ts`](../../src/lib/config.ts): Validates environment variables using Zod. Exports `env` and `getApiBaseUrl()`, switching between internal Docker URL and browser public URL.
- [`api-client.ts`](../../src/lib/api-client.ts): A robust typed fetch wrapper:
  - Automatically attaches `X-Request-Id`, `Content-Type: application/json`, and `Accept: application/json`.
  - Normalizes server errors into a custom `ApiError` class with `statusCode`, `errorCode`, and `requestId`.
  - Exports shorthand methods: `apiClient.get()`, `apiClient.post()`, `apiClient.put()`, `apiClient.delete()`.
- [`api-client.test.ts`](../../src/lib/api-client.test.ts): Unit tests validating header attachment, error normalization, and JSON parsing.
- [`role-guard.ts`](../../src/lib/role-guard.ts): Exports `assertPortalRole(requiredRole)`. Used in Server Component layouts (`layout.tsx`) as a secondary server-side check alongside the middleware.
- [`utils.ts`](../../src/lib/utils.ts): Standard `cn(...inputs)` utility combining `clsx` and `tailwind-merge` to resolve conflicting Tailwind classes.

#### [`src/i18n/`](../../src/i18n/request.ts)

- `request.ts`: Server-side configuration for `next-intl`. Reads the `NEXT_LOCALE` cookie (defaults to `"en"`), loads `messages/en.json` or `messages/ur.json`, and exports `isRtlLocale()` which identifies Urdu as RTL.

#### [`src/components/ui/` (Design System Primitives)](#srccomponentsui-design-system-primitives)

Custom-built, clean, accessible UI components following Shadcn conventions without external bloat:

- [`button.tsx`](../../src/components/ui/button.tsx): Variants (`default`, `secondary`, `outline`, `ghost`, `destructive`, `gradient`, `link`) and sizes (`sm`, `default`, `lg`, `icon`).
- [`card.tsx`](../../src/components/ui/card.tsx): Card container with clinical telemetry accent borders (`cleared` green, `monitoring` teal, `attention` navy, `critical` red).
- [`badge.tsx`](../../src/components/ui/badge.tsx): Status pills (`primary`, `secondary`, `outline`, `cleared`, `monitoring`, `attention`, `critical`).
- [`input.tsx`](../../src/components/ui/input.tsx): Styled accessible input with focus rings and disabled states.
- [`label.tsx`](../../src/components/ui/label.tsx): Form field label wrapper.
- [`alert.tsx`](../../src/components/ui/alert.tsx): Callout messages (`default`, `destructive`).
- [`brand-emblem.tsx`](../../src/components/ui/brand-emblem.tsx): The official SVG emblem logo for HealthDastaan (shield + medical cross + neural pulses).

#### [`src/components/layout/` & `src/components/landing/`](#srccomponentslayout--srccomponentslanding)

- [`PortalLayout.tsx`](../../src/components/layout/PortalLayout.tsx): The unified master layout for `/doctor`, `/org`, and `/admin`. Includes responsive mobile sidebar, desktop navigation, role indicator badges, user profile dropdown, and sign-out handler.
- `LanguageSwitcher.tsx`: One-click toggle button between English and Urdu. Sets the `NEXT_LOCALE` cookie and refreshes the page to toggle LTR/RTL layout.
- `ClinicalTelemetryPreview.tsx` _(archived/removed)_: Previously rendered a sample telemetry preview widget on the landing page (replaced during U3 cleanup so the public site renders real status checks only).

#### [`src/features/` (Domain Logic & Forms)](#srcfeatures-domain-logic--forms)

- **`src/features/auth/`**:
  - [`login-schema.ts`](../../src/features/auth/login-schema.ts): Zod validation schema requiring valid email and min 6-char password.
  - [`auth-service.ts`](../../src/features/auth/auth-service.ts): Authentication service stub with `login()`, `setDevMockRole()`, and `clearDevMockRole()`. When the backend auth endpoint is ready, you will connect `apiClient.post('/v1/auth/login')` here.
  - [`LoginForm.tsx`](../../src/features/auth/LoginForm.tsx): Complete login form using `react-hook-form` + `zodResolver`, with built-in Developer Fast-Track buttons for rapid role switching.
  - [`login-form.test.tsx`](../../src/features/auth/login-form.test.tsx): Unit tests verifying form validation, invalid emails, short passwords, and submission.
- **`src/features/doctor/index.ts`**: Clinician feature types (`DoctorPatientSummary`).
- **`src/features/org/index.ts`**: Organization feature types (`ClinicDepartmentSummary`).
- **`src/features/admin/index.ts`**: Admin feature types (`SystemAuditSummary`).

#### [`src/app/` (Next.js App Router Routes)](#srcapp-nextjs-app-router-routes)

- [`layout.tsx`](../../src/app/layout.tsx): Root layout. Dynamically injects `lang={locale}` and `dir={dir}` (`ltr` or `rtl`) into `<html>` and wraps the app with `NextIntlClientProvider`.
- [`globals.css`](../../src/app/globals.css): Clinical Vitality design system tokens (Deep Navy `#002654`, Clinical Teal `#00A896`, Emerald `#00875A`, Alert Red `#BA1A1A`), dark mode color variables, and elevation shadows.
- [`page.tsx`](../../src/app/page.tsx): Main public landing page with header, hero banner, feature highlights, live telemetry preview, and portal entry cards.
- [`login/page.tsx`](../../src/app/login/page.tsx): Authentication page hosting `LoginForm`.
- [`status/`](../../src/app/status/page.tsx): Live diagnostic probe page. `StatusClient.tsx` pings `GET /v1/health` and shows whether backend, database, and AI telemetry engines are up, degraded, or unreachable.
- [`unauthorized/page.tsx`](../../src/app/unauthorized/page.tsx): 403 Forbidden page displayed when a user visits a portal without the proper role cookie. Explains required vs. current role.
- [`not-found.tsx`](../../src/app/not-found.tsx): Custom branded 404 page.
- **Portals**:
  - [`src/app/doctor/`](../../src/app/doctor/layout.tsx): `layout.tsx` checks `assertPortalRole("doctor")` and renders clinician navigation. `page.tsx` renders patient record tables, vital signs, and mental health tracking.
  - [`src/app/org/`](../../src/app/org/layout.tsx): `layout.tsx` checks `assertPortalRole("org")` and renders organization navigation. `page.tsx` renders staff metrics and HL7 FHIR nodes.
  - `src/app/admin/`: `layout.tsx` checks `assertPortalRole("admin")` and renders superadmin navigation with 2FA/MFA warning. `page.tsx` renders system audit metrics.

---

## 5. What is Completed vs. What Needs Your Work (Next Steps)

### ✅ Completed Work (Already in place)

1. **Foundation & Structure**: Complete Next.js 16 App Router setup with TypeScript and Tailwind CSS v4.
2. **Internationalization & Accessibility**: English + Urdu with dynamic LTR/RTL switching and externalized string catalogs.
3. **Design System**: Handcrafted UI primitives (`Button`, `Card`, `Badge`, `Input`, `Label`, `Alert`, `BrandEmblem`) with a medical/clinical color palette and dark mode support.
4. **Three Portals & Navigation**: Common responsive `PortalLayout` configured with custom sidebar navigation for `/doctor`, `/org`, and `/admin`.
5. **Route Protection**: Edge middleware (`middleware.ts`) and layout guards (`role-guard.ts`) with quick-testing mock roles.
6. **Robust API Client**: Typed `apiClient` supporting custom headers, `X-Request-Id` tracing, normalized errors, and dual-URL resolution for Docker and browser.
7. **Diagnostics & Status**: Complete `/status` page to check connectivity with NestJS `GET /v1/health`.
8. **Testing & CI**: Playwright smoke tests, Vitest unit tests, and GitHub Actions CI workflow.

---

### 🔨 What Needs Your Work (Your Roadmap)

Here is where you can pick up and continue the work:

1. **Connect Real Authentication (`src/features/auth/auth-service.ts`)**:
   - Replace the simulated timeout in `authService.login()` with a real call:
     ```ts
     const res = await apiClient.post<LoginResponse>("/v1/auth/login", credentials);
     ```
   - Store the real JWT token and session securely.
2. **Implement Real Backend API Endpoints for Portals**:
   - In `/doctor/page.tsx`: Fetch real patient lists from `GET /v1/doctor/patients`.
   - In `/org/page.tsx`: Fetch actual clinical departments and FHIR nodes from `GET /v1/org/departments`.
   - In `/admin/page.tsx`: Fetch live audit trails from `GET /v1/admin/audit-logs`.
3. **Build Sub-Pages for Each Portal**:
   - **Doctor Portal**: Add sub-routes like `/doctor/patients/[id]`, `/doctor/consultations`, `/doctor/prescriptions`.
   - **Org Portal**: Add sub-routes like `/org/staff`, `/org/fhir-nodes`, `/org/billing`.
   - **Admin Portal**: Add sub-routes like `/admin/users`, `/admin/audit-logs`, `/admin/settings`.
4. **Patient Consent Contracts & Telemetry Charts**:
   - Integrate visualization charts (e.g., using Tremor, Recharts, or Chart.js) for longitudinal mental health score trends (PHQ-9, GAD-7).

---

## 6. How to Add a New Page / Feature

Adding a new sub-page is straightforward:

### Example: Adding a "Consultations" page to the Doctor Portal

1. **Create the Page File**:
   Create `src/app/doctor/consultations/page.tsx`:
   ```tsx
   import { Card, CardHeader, CardTitle, CardContent } from "@/components/ui/card";
   import { apiClient } from "@/lib/api-client";

   export default async function ConsultationsPage() {
     // Optional: fetch backend data
     // const consultations = await apiClient.get('/v1/doctor/consultations');

     return (
       <div className="space-y-6">
         <h1 className="text-2xl font-extrabold text-[#002654]">
           Upcoming Consultations
         </h1>
         <Card>
           <CardHeader>
             <CardTitle>Schedule</CardTitle>
           </CardHeader>
           <CardContent>
             <p className="text-sm text-gray-600">
               List of scheduled consultations will appear here.
             </p>
           </CardContent>
         </Card>
       </div>
     );
   }
   ```
2. **Add to the Portal Sidebar Navigation**:
   In `src/app/doctor/layout.tsx`, add your new link to the `navItems` array:
   ```ts
   {
     title: "Consultations",
     href: "/doctor/consultations",
     iconName: "calendar",
   }
   ```
3. **Translate Any Strings**:
   Add relevant translation keys in `messages/en.json` and `messages/ur.json`.

---

## 7. Running & Testing the Project

### Running Locally with Node/npm

```bash
# 1. Install dependencies
npm install

# 2. Start development server (http://localhost:3000)
npm run dev

# 3. Run typecheck & unit tests
npm run typecheck
npm run test

# 4. Run end-to-end smoke tests (starts Playwright)
npm run test:e2e
```

### Running with Docker

```bash
# 1. Ensure external shared network exists (needed to connect to NestJS backend)
docker network create healthdastaan-net

# 2. Run with Docker Compose (serves on http://localhost:3001)
npm run docker:up

# Or run with dev hot-reloading:
npm run docker:dev

# To stop containers:
npm run docker:down
```

### Quick Developer Testing

1. Go to `http://localhost:3000/login`.
2. Under **Developer Fast-Track Roles**, click:
   - **Test as Doctor** ➡️ Opens `/doctor`
   - **Test as Org Admin** ➡️ Opens `/org`
   - **Test as Platform Admin** ➡️ Opens `/admin`
3. Click the **Language Switcher** button in the header to preview Urdu RTL mode.
4. Visit `http://localhost:3000/status` to test connectivity with your backend API.

---

_This document was generated to give you a complete, clear understanding of everything built so far. You are now ready to extend the application with confidence!_
