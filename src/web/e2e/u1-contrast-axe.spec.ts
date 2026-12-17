import AxeBuilder from "@axe-core/playwright";
import { expect, test } from "@playwright/test";
import fs from "node:fs";
import path from "node:path";
import { createFixtureToken } from "./fixture-session";

const captureStage = process.env.U1_CAPTURE_STAGE; // "before" | "after"
const captureDir =
  process.env.U1_CAPTURE_DIR ||
  path.resolve(
    __dirname,
    "../../healthdastaanbackend/docs/05-quality/reports/ui-review/u1"
  );
const auditOnly = process.env.U1_AUDIT_ONLY === "1";

async function captureIfRequested(
  page: import("@playwright/test").Page,
  name: string,
  locale: string,
  theme: string
) {
  if (!captureStage) return;
  fs.mkdirSync(captureDir, { recursive: true });
  const filePath = path.join(
    captureDir,
    `web-${captureStage}-${name}-${locale}-${theme}.png`
  );
  await page.screenshot({ path: filePath, fullPage: true, animations: "disabled" });
}

function mockDoctorRoutes(page: import("@playwright/test").Page) {
  const patient = {
    patientId: "11111111-1111-4111-8111-111111111111",
    patientReference: "Patient/synthetic",
    givenName: "Ayesha",
    familyName: "Khan",
    age: 34,
    gender: "female",
    accessTypes: ["read", "write"],
    dataTypes: ["observation", "condition"],
    purposes: ["treatment"],
    expiresAt: "2027-01-05T12:00:00Z",
  };

  return Promise.all([
    page.route("**/api/proxy/v1/features", (route) =>
      route.fulfill({
        json: [
          { key: "appointments", enabled: true },
          { key: "payments", enabled: true },
        ],
      })
    ),
    page.route("**/api/proxy/v1/auth/session", (route) =>
      route.fulfill({
        json: { idleTimeoutSeconds: 1800, remainingSeconds: 1750 },
      })
    ),
    page.route("**/api/proxy/v1/auth/sessions", (route) =>
      route.fulfill({
        json: {
          items: [
            {
              id: "sess-1",
              deviceSummary: "Chrome on Windows 11",
              createdAt: "2026-12-14T09:00:00Z",
              lastActiveAt: "2026-12-14T14:00:00Z",
              current: true,
            },
          ],
        },
      })
    ),
    page.route("**/api/proxy/v1/reference/**", (route) =>
      route.fulfill({
        json: {
          items: [
            { code: "medical_doctor", label: "Medical doctor" },
            { code: "mbbs", label: "MBBS" },
            { code: "general_medicine", label: "General Medicine" },
          ],
        },
      })
    ),
    page.route("**/api/proxy/v1/practitioners/me", (route) =>
      route.fulfill({
        json: {
          id: "prac-1",
          fullName: "Dr. Nadia Hussain",
          category: "medical_doctor",
          verificationStatus: "approved",
          registrationAuthority: "PMDC",
          registrationNumber: "12345-P",
          feeAmount: 1500,
          feeNightAmount: 2500,
          feeCurrency: "PKR",
          maskedIdentityNumber: "*****-*******-3",
        },
      })
    ),
    page.route("**/api/proxy/v1/practitioners/me/slots**", (route) =>
      route.fulfill({
        json: {
          items: [
            {
              id: "slot-1",
              startTime: "2026-12-15T10:00:00+05:00",
              endTime: "2026-12-15T10:30:00+05:00",
              type: "online",
              status: "free",
              feeAmount: 1500,
              feeBand: "day",
            },
          ],
        },
      })
    ),
    page.route("**/api/proxy/v1/practitioners/me/appointments**", (route) =>
      route.fulfill({
        json: {
          items: [
            {
              id: "apt-1",
              patientName: "Ayesha Khan",
              startTime: "2026-12-15T15:00:00+05:00",
              endTime: "2026-12-15T15:30:00+05:00",
              status: "booked",
              slotType: "in_person",
              feeAmount: 1500,
              paymentMethod: "pay_at_clinic",
              paymentStatus: "pending",
              reason: "Follow-up blood pressure check",
            },
          ],
        },
      })
    ),
    page.route("**/api/proxy/v1/practitioners/me/profile-completion", (route) =>
      route.fulfill({
        json: { complete: true, status: "approved", missingFields: [] },
      })
    ),
    page.route("**/api/proxy/v1/profile-change-requests**", (route) =>
      route.fulfill({
        json: {
          items: [
            {
              id: "cr-1",
              fieldName: "registrationNumber",
              status: "pending",
              reason: "Updated annual renewal certificate",
              createdAt: "2026-12-13T10:00:00Z",
            },
          ],
        },
      })
    ),
    page.route("**/api/proxy/v1/shared/patients", (route) =>
      route.fulfill({ json: [patient] })
    ),
    page.route("**/api/proxy/v1/shared/patients/*/summary", (route) =>
      route.fulfill({
        json: {
          patientId: patient.patientId,
          allergies: [],
          activeConditions: [
            {
              id: "cond-1",
              display: "Essential hypertension",
              verificationStatus: "confirmed",
              recordedDate: "2026-12-10",
            },
          ],
          currentMedications: { statements: [], prescriptions: [] },
          latestVitals: [
            {
              id: "obs-1",
              display: "Blood pressure",
              value: "120/80 mmHg",
              effectiveDateTime: "2026-12-14T11:30:00+05:00",
            },
          ],
        },
      })
    ),
    page.route("**/api/proxy/v1/shared/correction-requests**", (route) =>
      route.fulfill({ json: { items: [] } })
    ),
    page.route("**/api/proxy/v1/organizations/me**", (route) =>
      route.fulfill({
        json: {
          id: "org-1",
          name: "City Care Clinic",
          type: "clinic",
          status: "verified",
          staff: [],
          nodes: [],
          audits: [],
        },
      })
    ),
    page.route("**/api/proxy/v1/org/**", (route) =>
      route.fulfill({
        json: { items: [], meta: { page: 1, limit: 20, total: 0, totalPages: 0 } },
      })
    ),
  ]);
}

const routes: ReadonlyArray<{
  name: string;
  path: string;
  role: "practitioner" | "org_owner" | null;
}> = [
  { name: "landing", path: "/", role: null },
  { name: "login", path: "/login", role: null },
  { name: "signup", path: "/signup?role=doctor", role: null },
  {
    name: "verify-otp",
    path: "/verify-otp?challengeId=c1&userId=u1&channel=phone&role=practitioner&maskedTo=%2B92%20300%201234567",
    role: null,
  },
  { name: "forgot-password", path: "/forgot-password", role: null },
  { name: "doctor-dashboard", path: "/doctor", role: "practitioner" },
  {
    name: "doctor-profile-complete",
    path: "/doctor/profile/complete",
    role: "practitioner",
  },
  { name: "doctor-patients", path: "/doctor/patients", role: "practitioner" },
  { name: "doctor-records", path: "/doctor/records", role: "practitioner" },
  { name: "doctor-schedule", path: "/doctor/schedule", role: "practitioner" },
  { name: "doctor-settings", path: "/doctor/settings", role: "practitioner" },
  { name: "org-dashboard", path: "/org", role: "org_owner" },
  { name: "org-audits", path: "/org/audits", role: "org_owner" },
  { name: "sessions", path: "/sessions", role: "practitioner" },
];

test.describe("U1 contrast and visual audit @axe", () => {
  for (const locale of ["en", "ur"] as const) {
    for (const theme of ["light", "dark"] as const) {
      for (const route of routes) {
        test(`@axe ${route.name} (${locale}, ${theme})`, async ({
          page,
          context,
          baseURL,
        }) => {
          if (!baseURL) throw new Error("Missing Playwright baseURL");
          test.setTimeout(90_000);
          await page.setViewportSize({ width: 1280, height: 900 });
          await context.addCookies([{ name: "hd_locale", value: locale, url: baseURL }]);
          await page.addInitScript(
            (pref) => localStorage.setItem("healthdastaan-theme", pref),
            theme
          );
          await mockDoctorRoutes(page);
          if (route.role) {
            await context.addCookies([
              {
                name: "hd_access_token",
                value: createFixtureToken(route.role),
                url: baseURL,
                httpOnly: true,
              },
            ]);
          }
          await page.goto(route.path, { waitUntil: "load" });
          await page.waitForFunction(
            () =>
              !document.body.innerText.includes("Verifying your session") &&
              !document.body.innerText.includes("آپ کے سیشن کی تصدیق"),
            { timeout: 20_000 }
          );
          await page.waitForLoadState("networkidle").catch(() => {});
          await expect(page.getByRole("heading", { level: 1 }).first()).toBeVisible({
            timeout: 15_000,
          });
          await page.evaluate(() => document.fonts.ready);
          await expect(page.locator("html")).toHaveAttribute("lang", locale);
          if (theme === "dark") {
            await expect(page.locator("html")).toHaveClass(/\bdark\b/);
          }
          await captureIfRequested(page, route.name, locale, theme);

          const results = await new AxeBuilder({ page })
            .withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa"])
            .analyze();
          const contrastOrSerious = results.violations.filter(
            (v) =>
              v.id === "color-contrast" ||
              v.impact === "serious" ||
              v.impact === "critical"
          );
          if (contrastOrSerious.length > 0) {
            console.log(
              `[AXE VIOLATION] web ${route.name} (${locale}, ${theme}):`,
              JSON.stringify(
                contrastOrSerious.map((v) => ({
                  id: v.id,
                  impact: v.impact,
                  nodes: v.nodes.map((n) => ({
                    target: n.target,
                    failureSummary: n.failureSummary,
                  })),
                })),
                null,
                2
              )
            );
          }
          if (!auditOnly) {
            expect(contrastOrSerious).toEqual([]);
          }
        });
      }
    }
  }
});
