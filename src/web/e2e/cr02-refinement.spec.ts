import AxeBuilder from "@axe-core/playwright";
import { expect, test } from "@playwright/test";
import { createFixtureToken } from "./fixture-session";

const CHALLENGE_ID = "11111111-1111-4111-8111-111111111111";
const PATIENT_ID = "550e8400-e29b-41d4-a716-446655440010";
const CORR_ID = "550e8400-e29b-41d4-a716-446655440020";
const CHANGE_REQ_ID = "550e8400-e29b-41d4-a716-446655440030";
const APPT_ID = "550e8400-e29b-41d4-a716-446655440040";
const SESSION_OTHER_ID = "550e8400-e29b-41d4-a716-446655440050";

test.describe("CR-02 refinement verification suite", () => {
  test("security headers, CSP, HSTS, and unknown BFF allowlist rejections", async ({
    page,
    request,
  }) => {
    const homeRes = await request.get("/");
    expect(homeRes.status()).toBe(200);
    const headers = homeRes.headers();
    expect(headers["content-security-policy"]).toContain("frame-ancestors 'none'");
    expect(headers["content-security-policy"]).toContain("default-src 'self'");
    expect(headers["strict-transport-security"]).toContain("max-age=31536000");
    expect(headers["x-frame-options"]).toBe("DENY");
    expect(headers["x-content-type-options"]).toBe("nosniff");
    expect(headers["referrer-policy"]).toBe("strict-origin-when-cross-origin");
    expect(headers["permissions-policy"]).toContain("camera=()");
    expect(headers["x-powered-by"]).toBeUndefined();

    const token = createFixtureToken("practitioner");
    await page.context().addCookies([
      {
        name: "hd_access_token",
        value: token,
        url: "http://127.0.0.1:3002",
        httpOnly: true,
        sameSite: "Lax",
      },
    ]);

    const blockedUnknown = await page.request.get("/api/proxy/v1/admin/users");
    expect(blockedUnknown.status()).toBe(403);
    expect((await blockedUnknown.json()).errorCode).toBe("PROXY_ROUTE_NOT_ALLOWED");

    const blockedRevealGet = await page.request.get("/api/proxy/v1/me/identity/reveal");
    expect(blockedRevealGet.status()).toBe(403);

    const doctorPageRes = await page.request.get("/doctor");
    expect(doctorPageRes.headers()["cache-control"]).toContain("no-store");
  });

  test("dual-OTP registration, inline 409 links, and validation hints", async ({
    page,
  }) => {
    await page.route("**/api/proxy/v1/reference/**", (route) =>
      route.fulfill({ json: { success: true, data: [] } })
    );

    let failDuplicateOnce = true;
    await page.route("**/api/proxy/v1/auth/register/practitioner", (route) => {
      if (failDuplicateOnce) {
        failDuplicateOnce = false;
        return route.fulfill({
          status: 409,
          json: {
            statusCode: 409,
            errorCode: "EMAIL_ALREADY_REGISTERED",
            requestId: "req-dup-409",
          },
        });
      }
      return route.fulfill({
        status: 201,
        json: {
          challengeId: CHALLENGE_ID,
          userId: CHALLENGE_ID,
          retryAfterSeconds: 60,
          unverifiedChannels: ["email", "phone"],
        },
      });
    });

    await page.route("**/api/proxy/v1/auth/verify-otp", (route) => {
      const body = route.request().postDataJSON() as { channel?: string };
      if (body.channel === "email") {
        return route.fulfill({
          status: 200,
          json: {
            userId: CHALLENGE_ID,
            unverifiedChannels: ["phone"],
          },
        });
      }
      return route.fulfill({
        status: 200,
        json: { application: true, organization: false },
      });
    });

    await page.route("**/api/proxy/v1/practitioners/me/application", (route) =>
      route.fulfill({ json: { verificationStatus: "pending", credentials: [] } })
    );

    await page.goto("/signup");

    // Validation message check on invalid PMDC format
    await page.locator("#signup-fullName").fill("Dr. Test Clinician");
    await page.locator("#signup-email").fill("clinician@example.test");
    await page.locator("#signup-phone").fill("03001234567");
    await page.locator("#signup-regNum").fill("INVALID");
    await page.locator("#signup-regNum").blur();
    await expect(page.locator("#signup-regNum-error")).toContainText(/12345-P/);

    await page.locator("#signup-regNum").fill("12345-P");
    await page.locator("#signup-password").fill("SyntheticPass123!");
    await page.getByRole("checkbox").check();

    // 409 duplicate check renders inline Sign in & Forgot password links next to email
    await page.getByRole("button", { name: "Request Practitioner Access" }).click();
    await expect(page.getByRole("link", { name: "Sign in" }).first()).toBeVisible();
    await expect(page.getByRole("link", { name: "Forgot password" })).toBeVisible();

    // Retry registration -> dual OTP two-step verification
    await page.getByRole("button", { name: "Request Practitioner Access" }).click();
    await page.getByRole("link", { name: "Verify your account now" }).click();
    await expect(page.getByText("Step 1 of 2: Email Verification")).toBeVisible();

    await page.locator("#otp-code").fill("111111");
    await page.getByRole("button", { name: "Verify Email Code" }).click();

    await expect(page.getByText("Step 2 of 2: Phone Verification")).toBeVisible();
    await page.locator("#otp-code").fill("222222");
    await page.getByRole("button", { name: "Verify Phone Code" }).click();
    await expect(page).toHaveURL(/\/application$/);
  });

  test("profile redirect, CNIC reveal, locked-field change request, records amend, idle timeout, and disabled feature banner", async ({
    page,
    baseURL,
  }) => {
    const token = createFixtureToken("practitioner");
    await page.context().addCookies([
      {
        name: "hd_access_token",
        value: token,
        url: baseURL || "http://127.0.0.1:3002",
        httpOnly: true,
        sameSite: "Lax",
      },
    ]);

    let profileCompleteState: "incomplete" | "complete" = "incomplete";
    let changeRequestsState = [
      {
        id: CHANGE_REQ_ID,
        role: "practitioner",
        field: "registration_number",
        status: "pending" as const,
        reason: "Updated PMDC certificate renewal",
        createdAt: "2026-12-10T09:00:00.000Z",
      },
    ];
    let correctionStatus: "pending" | "approved" = "pending";
    let clinicPaidStatus: "pending" | "paid" = "pending";

    const buildMePayload = () => ({
      id: "doc-1",
      roles: ["practitioner"],
      role: "practitioner",
      fullName: "Dr. Ayesha Khan",
      email: "ayesha@example.test",
      phone: "+923001234567",
      identityNumberMasked: "12345-*******-1",
      practitioner: {
        id: "prac-1",
        verified: true,
        verificationStatus: "approved",
        category: "clinical_psychologist",
        registrationNumber: "12345-P",
      },
      profile: {
        status: profileCompleteState,
        missingFields: profileCompleteState === "incomplete" ? ["fee"] : [],
      },
      profilesByRole: {
        practitioner: {
          status: profileCompleteState,
          missingFields: profileCompleteState === "incomplete" ? ["fee"] : [],
        },
      },
      unverifiedChannels: [],
    });

    await page.route("**/api/auth/me", (route) =>
      route.fulfill({ json: buildMePayload() })
    );

    await page.route("**/api/proxy/v1/**", async (route) => {
      const req = route.request();
      const path = new URL(req.url()).pathname.replace(/^\/api\/proxy/, "");
      const method = req.method();

      if (path === "/v1/auth/me" && method === "GET") {
        return route.fulfill({ json: buildMePayload() });
      }

      if (path === "/v1/features" && method === "GET") {
        return route.fulfill({
          json: [{ key: "mental_health", enabled: false, message: null }],
        });
      }

      if (path === "/v1/reference/practitioner-categories" && method === "GET") {
        return route.fulfill({
          json: {
            success: true,
            data: [
              {
                code: "clinical_psychologist",
                display: "Clinical Psychologist",
                canPrescribeMedicines: false,
                canOrderLabTests: false,
                canRecordDiagnoses: true,
                canWriteClinicalNotes: true,
                qualifications: [],
                specializations: [],
              },
            ],
          },
        });
      }

      if (path === "/v1/practitioners/me" && method === "GET") {
        return route.fulfill({
          json: {
            success: true,
            data: {
              id: "prac-1",
              verificationStatus: "approved",
              category: "clinical_psychologist",
              registrationNumber: "12345-P",
              qualification: "MS Clinical Psychology",
              feeAmount: 2000,
              feeNightAmount: 2500,
              feeCurrency: "PKR",
            },
          },
        });
      }

      if (path === "/v1/me/identity/reveal" && method === "POST") {
        return route.fulfill({
          json: {
            identityType: "cnic",
            issuingCountry: "PK",
            value: "12345-6789012-1",
          },
        });
      }

      if (path === "/v1/me/profile-change-requests" && method === "GET") {
        return route.fulfill({ json: { success: true, data: changeRequestsState } });
      }
      if (path === "/v1/me/profile-change-requests" && method === "POST") {
        const body = req.postDataJSON() as { field: string; reason: string };
        const created = {
          id: "550e8400-e29b-41d4-a716-446655440031",
          role: "practitioner",
          field: body.field,
          status: "pending" as const,
          reason: body.reason,
          createdAt: "2026-12-14T10:00:00.000Z",
        };
        changeRequestsState = [created, ...changeRequestsState];
        return route.fulfill({ status: 201, json: { success: true, data: created } });
      }
      if (
        path.startsWith("/v1/me/profile-change-requests/") &&
        path.endsWith("/cancel") &&
        method === "PATCH"
      ) {
        changeRequestsState = changeRequestsState.map((r) => ({
          ...r,
          status: "pending" as const,
        }));
        return route.fulfill({
          json: { success: true, data: { id: CHANGE_REQ_ID, status: "cancelled" } },
        });
      }

      if (path === "/v1/shared/patients" && method === "GET") {
        return route.fulfill({
          json: {
            success: true,
            data: [
              {
                patientId: PATIENT_ID,
                patientReference: "PAT-01",
                givenName: "Zainab",
                familyName: "Malik",
                dataTypes: ["all"],
                accessTypes: ["read", "write"],
                expiresAt: "2026-12-30T00:00:00.000Z",
              },
            ],
          },
        });
      }

      if (path === `/v1/shared/patients/${PATIENT_ID}/summary` && method === "GET") {
        return route.fulfill({
          json: {
            success: true,
            data: {
              allergies: [],
              activeConditions: [],
              latestVitals: [
                {
                  id: "vital-bp-1",
                  category: "vital_signs",
                  code: "85354-9",
                  codeDisplay: "Blood pressure",
                  valueNumeric: null,
                  valueString: null,
                  unit: "mmHg",
                  effectiveTime: "2026-12-15T06:00:00.000Z",
                  components: [
                    { code: "8480-6", valueNumeric: 120, unit: "mmHg" },
                    { code: "8462-4", valueNumeric: 80, unit: "mmHg" },
                  ],
                },
              ],
              currentMedications: { statements: [], prescriptions: [] },
            },
          },
        });
      }

      if (path === "/v1/phr/record-correction-requests" && method === "GET") {
        return route.fulfill({
          json: {
            success: true,
            data: [
              {
                id: CORR_ID,
                patientId: PATIENT_ID,
                recordType: "observation",
                recordId: "550e8400-e29b-41d4-a716-446655440099",
                reason: "Recorded reading was 120/80 not 140/90",
                status: correctionStatus,
                createdAt: "2026-12-13T10:00:00.000Z",
              },
            ],
          },
        });
      }

      if (
        path === `/v1/phr/record-correction-requests/${CORR_ID}` &&
        method === "PATCH"
      ) {
        correctionStatus = "approved";
        return route.fulfill({
          json: { success: true, data: { id: CORR_ID, status: "approved" } },
        });
      }

      if (path === "/v1/practitioners/me/slots" && method === "GET") {
        return route.fulfill({
          json: {
            success: true,
            data: [],
            meta: { total: 0, page: 1, limit: 200, totalPages: 0 },
          },
        });
      }
      if (path === "/v1/practitioners/me/appointments" && method === "GET") {
        const now = new Date();
        return route.fulfill({
          json: {
            success: true,
            data: [
              {
                id: APPT_ID,
                organizationId: "org-1",
                patientId: PATIENT_ID,
                practitionerRoleId: "role-1",
                status: "booked",
                appointmentType: "in_person",
                startTime: new Date(now.getTime() + 60 * 60_000).toISOString(),
                endTime: new Date(now.getTime() + 90 * 60_000).toISOString(),
                feeAmount: 2000,
                feeCurrency: "PKR",
                feeBand: "day",
                paymentMethod: "pay_at_clinic",
                paymentStatus: clinicPaidStatus,
                patient: { id: PATIENT_ID, givenName: "Zainab", familyName: "Malik" },
              },
            ],
            meta: { total: 1, page: 1, limit: 100, totalPages: 1 },
          },
        });
      }

      if (
        path === `/v1/payments/appointments/${APPT_ID}/paid-at-clinic` &&
        method === "POST"
      ) {
        clinicPaidStatus = "paid";
        return route.fulfill({ json: { success: true, data: { status: "paid" } } });
      }

      if (path === "/v1/auth/sessions" && method === "GET") {
        return route.fulfill({
          json: [
            {
              id: "550e8400-e29b-41d4-a716-446655440051",
              device: "Current Chrome Browser",
              createdAt: "2026-12-14T08:00:00.000Z",
              lastActiveAt: "2026-12-14T09:00:00.000Z",
              current: true,
            },
            {
              id: SESSION_OTHER_ID,
              device: "Other Desktop Browser",
              createdAt: "2026-12-13T08:00:00.000Z",
              lastActiveAt: "2026-12-13T10:00:00.000Z",
              current: false,
            },
          ],
        });
      }
      if (path === "/v1/auth/sessions/sign-out-others" && method === "POST") {
        return route.fulfill({ json: { revokedCount: 1 } });
      }

      return route.fulfill({ json: { success: true, data: {} } });
    });

    // Incomplete profile triggers client guard redirect to /doctor/profile/complete
    await page.goto("/doctor");
    await expect(page).toHaveURL(/\/doctor\/profile\/complete$/);
    await expect(
      page.getByRole("heading", { name: "Complete your profile" })
    ).toBeVisible();

    // Mark profile complete for remaining portal scenarios
    profileCompleteState = "complete";

    // /doctor/settings: feature-disabled banner + CNIC reveal (not in storage) + locked-field change request
    await page.goto("/doctor/settings");
    await expect(
      page.getByText(/Some portal capabilities are temporarily disabled: mental_health/i)
    ).toBeVisible();
    await expect(page.locator("#doc-cnic")).toHaveValue("12345-*******-1");
    await page.getByRole("button", { name: "Show" }).click();
    await page.locator("#cnic-reveal-password").fill("SyntheticPass123!");
    await page.getByRole("button", { name: "Verify and show CNIC" }).click();
    await expect(page.locator("#doc-cnic")).toHaveValue("12345-6789012-1");
    const storageCheck = await page.evaluate(() => ({
      ls: JSON.stringify(localStorage),
      ss: JSON.stringify(sessionStorage),
    }));
    expect(storageCheck.ls).not.toContain("12345-6789012-1");
    expect(storageCheck.ss).not.toContain("12345-6789012-1");

    await page.getByRole("button", { name: "Request PMDC change" }).click();
    await expect(page.locator("#change-req-field")).toHaveValue("registration_number");
    await page.locator("#change-req-new-value").fill("BAD");
    await page.locator("#change-req-reason").fill("Correcting typo");
    await page.getByRole("button", { name: "Submit" }).click();
    await expect(
      page.getByText("Enter a valid PMDC number (e.g. 12345-P).")
    ).toBeVisible();
    await page.getByRole("button", { name: "Cancel", exact: true }).click();

    await page.getByRole("button", { name: "Request change" }).click();
    await page.locator("#change-req-new-value").fill("psychiatrist");
    await page.locator("#change-req-reason").fill("Completed FCPS Psychiatry fellowship");
    await page.getByRole("button", { name: "Submit" }).click();
    await expect(page.getByText("Completed FCPS Psychiatry fellowship")).toBeVisible();

    // /doctor/records: capability hiding + component vital BP 120/80 mmHg + correction inbox amend + Axe light/dark check
    await page.goto("/doctor/records");
    await expect(page.getByText("120/80 mmHg")).toBeVisible();
    await expect(page.getByRole("button", { name: "New prescription" })).toHaveCount(0);
    await expect(page.getByText("Recorded reading was 120/80 not 140/90")).toBeVisible();
    await page.getByRole("button", { name: "Amend" }).first().click();
    await page.locator("#corr-field-val").fill("120/80 mmHg");
    await page.locator("#corr-note").fill("Corrected per patient BP log");
    await page.getByRole("button", { name: "Save amendment" }).click();
    await expect(page.getByText("Approved", { exact: true })).toBeVisible();

    const axeLight = await new AxeBuilder({ page }).analyze();
    expect(
      axeLight.violations.filter((v) => v.impact === "serious" || v.impact === "critical")
    ).toEqual([]);

    // /doctor/schedule: Pay at clinic status & Mark paid at clinic
    await page.goto("/doctor/schedule");
    await expect(page.getByText(/Pay at clinic • Pending/)).toBeVisible();
    await page.getByRole("button", { name: "Mark paid at clinic" }).click();
    await expect(page.getByText(/Pay at clinic • Paid/)).toBeVisible();

    // /sessions: Active sessions list & Sign out others
    await page.goto("/sessions");
    await expect(page.getByText("Other Desktop Browser")).toBeVisible();
    await page.getByRole("button", { name: "Sign out others" }).click();
    await expect(page.getByText("Signed out of all other sessions.")).toBeVisible();

    // Dark-mode Axe check on /doctor/settings
    await page.emulateMedia({ colorScheme: "dark" });
    await page.goto("/doctor/settings");
    const axeDarkSettings = await new AxeBuilder({ page }).analyze();
    expect(
      axeDarkSettings.violations.filter(
        (v) => v.impact === "serious" || v.impact === "critical"
      )
    ).toEqual([]);
  });

  test("idle timeout 401 SESSION_IDLE_TIMEOUT forces sign-out to /login?reason=idle", async ({
    page,
    baseURL,
  }) => {
    const token = createFixtureToken("practitioner");
    await page.context().addCookies([
      {
        name: "hd_access_token",
        value: token,
        url: baseURL || "http://127.0.0.1:3002",
        httpOnly: true,
        sameSite: "Lax",
      },
    ]);

    await page.route("**/api/auth/me", (route) =>
      route.fulfill({
        json: {
          id: "doc-1",
          roles: ["practitioner"],
          role: "practitioner",
          practitioner: { verificationStatus: "approved" },
        },
      })
    );
    await page.route("**/api/proxy/v1/features", (route) => route.fulfill({ json: [] }));
    await page.route("**/api/proxy/v1/practitioners/me", (route) =>
      route.fulfill({
        status: 401,
        json: {
          statusCode: 401,
          errorCode: "SESSION_IDLE_TIMEOUT",
          requestId: "req-idle-1",
        },
      })
    );

    await page.goto("/doctor/settings");
    await expect(page).toHaveURL(/\/login\?reason=idle$/);
    await expect(page.getByText("Your session ended due to inactivity.")).toBeVisible();
  });

  test("idle warning modal appears before timeout and allows Stay signed in", async ({
    page,
    baseURL,
  }) => {
    const token = createFixtureToken("practitioner");
    await page.context().addCookies([
      {
        name: "hd_access_token",
        value: token,
        url: baseURL || "http://127.0.0.1:3002",
        httpOnly: true,
        sameSite: "Lax",
      },
    ]);

    let sessionPollHeaders: Record<string, string> = {};
    let refreshed = false;

    await page.route("**/api/auth/me", (route) => {
      refreshed = true;
      return route.fulfill({
        json: {
          id: "doc-1",
          roles: ["practitioner"],
          role: "practitioner",
          practitioner: { verificationStatus: "approved" },
        },
      });
    });
    await page.route("**/api/proxy/v1/features", (route) => route.fulfill({ json: [] }));
    await page.route("**/api/proxy/v1/auth/session", (route) => {
      sessionPollHeaders = route.request().headers();
      return route.fulfill({
        json: {
          idleRemainingSeconds: 45,
        },
      });
    });
    await page.route("**/api/proxy/v1/practitioners/me", (route) =>
      route.fulfill({
        json: {
          id: "doc-1",
          fullName: "Dr. Idle Test",
          email: "idle@example.test",
          verificationStatus: "approved",
          profileStatus: "complete",
          missingFields: [],
        },
      })
    );
    await page.route("**/api/proxy/v1/me/profile-change-requests", (route) =>
      route.fulfill({ json: [] })
    );

    await page.clock.install();
    await page.goto("/doctor/settings");
    await page.clock.runFor(1_000);
    await expect(
      page.getByRole("heading", { name: "Practitioner Profile & Verification Status" })
    ).toBeVisible();
    await expect(page.getByText("Approved", { exact: true })).toBeVisible();
    await page.clock.runFor(31_000);
    await expect(
      page.getByRole("heading", { name: "Session expiring soon" })
    ).toBeVisible();
    expect(sessionPollHeaders["x-background-request"]).toBe("1");

    await page.getByRole("button", { name: "Stay signed in" }).click();
    await expect(
      page.getByRole("heading", { name: "Session expiring soon" })
    ).toHaveCount(0);
    expect(refreshed).toBe(true);
  });
});
