import { expect, test } from "@playwright/test";
import { createFixtureToken } from "./fixture-session";

const SLOT_ID_1 = "550e8400-e29b-41d4-a716-446655440001";
const APPT_FUTURE_ID = "550e8400-e29b-41d4-a716-446655440010";
const APPT_PAST_ID = "550e8400-e29b-41d4-a716-446655440011";

function pktDayKey(date: Date): string {
  const parts = new Intl.DateTimeFormat("en-CA", {
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    timeZone: "Asia/Karachi",
    numberingSystem: "latn",
  }).formatToParts(date);
  const y = parts.find((p) => p.type === "year")?.value ?? "2026";
  const m = parts.find((p) => p.type === "month")?.value ?? "12";
  const d = parts.find((p) => p.type === "day")?.value ?? "07";
  return `${y}-${m}-${d}`;
}

test.describe("M7-3 doctor schedule and allowlist", () => {
  test("BFF enforces session and allowlist for appointment endpoints", async ({
    page,
  }) => {
    const unauthSlots = await page.request.get("/api/proxy/v1/practitioners/me/slots");
    expect(unauthSlots.status()).toBe(401);

    const unauthAppts = await page.request.get(
      "/api/proxy/v1/practitioners/me/appointments"
    );
    expect(unauthAppts.status()).toBe(401);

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

    const blockedPatientBook = await page.request.post("/api/proxy/v1/appointments", {
      data: { slotId: SLOT_ID_1, reason: "checkup" },
    });
    expect(blockedPatientBook.status()).toBe(403);
    expect((await blockedPatientBook.json()).errorCode).toBe("PROXY_ROUTE_NOT_ALLOWED");

    const blockedPatientList = await page.request.get("/api/proxy/v1/appointments/me");
    expect(blockedPatientList.status()).toBe(403);
    expect((await blockedPatientList.json()).errorCode).toBe("PROXY_ROUTE_NOT_ALLOWED");

    const blockedBadSlotId = await page.request.delete(
      "/api/proxy/v1/practitioners/me/slots/not-a-uuid"
    );
    expect(blockedBadSlotId.status()).toBe(403);
    expect((await blockedBadSlotId.json()).errorCode).toBe("PROXY_ROUTE_NOT_ALLOWED");

    const blockedBadCancelId = await page.request.post(
      "/api/proxy/v1/appointments/not-a-uuid/cancel",
      { data: { reason: "test" } }
    );
    expect(blockedBadCancelId.status()).toBe(403);
    expect((await blockedBadCancelId.json()).errorCode).toBe("PROXY_ROUTE_NOT_ALLOWED");
  });

  test("doctor creates slot, deletes free slot, cancels future and completes started appointment", async ({
    page,
  }) => {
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

    const todayKey = pktDayKey(new Date());
    const futureStart = new Date(Date.now() + 10 * 60_000);
    const futureEnd = new Date(Date.now() + 40 * 60_000);
    const pastStart = new Date(Date.now() - 30 * 60_000);
    const pastEnd = new Date(Date.now() - 5 * 60_000);

    const slotsState: Array<{
      id: string;
      startTime: string;
      endTime: string;
      slotType: "in_person" | "online";
      isBooked: boolean;
      feeAmount: number;
      feeCurrency: string;
      feeBand: "day" | "night";
    }> = [];

    const appointmentsState = [
      {
        id: APPT_FUTURE_ID,
        patientId: "pat-1",
        startTime: futureStart.toISOString(),
        endTime: futureEnd.toISOString(),
        status: "booked",
        appointmentType: "online" as const,
        reason: "Follow-up consultation",
        feeAmount: 2000,
        feeCurrency: "PKR",
        feeBand: "night" as const,
        meetingLink: "https://meet.example/room-42",
        patient: { givenName: "Amina", familyName: "Tariq" },
      },
      {
        id: APPT_PAST_ID,
        patientId: "pat-2",
        startTime: pastStart.toISOString(),
        endTime: pastEnd.toISOString(),
        status: "booked",
        appointmentType: "in_person" as const,
        reason: "Blood pressure check",
        feeAmount: 1500,
        feeCurrency: "PKR",
        feeBand: "day" as const,
        patient: { givenName: "Bilal", familyName: "Ahmed" },
      },
    ];

    let failOverlapOnce = false;

    await page.route("**/api/proxy/v1/**", async (route) => {
      const req = route.request();
      const url = new URL(req.url());
      const path = url.pathname.replace(/^\/api\/proxy/, "");
      const method = req.method();

      if (path === "/v1/auth/me" && method === "GET") {
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            success: true,
            data: {
              id: "doc-1",
              role: "practitioner",
              givenName: "Dr",
              familyName: "Khan",
            },
          }),
        });
      }

      if (path === "/v1/practitioners/me" && method === "GET") {
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            success: true,
            data: {
              id: "prac-1",
              verificationStatus: "approved",
              feeAmount: 1500,
              feeNightAmount: 2000,
              feeCurrency: "PKR",
            },
          }),
        });
      }

      if (path === "/v1/practitioners/me/slots" && method === "GET") {
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            success: true,
            data: slotsState,
            meta: { total: slotsState.length, page: 1, limit: 200, totalPages: 1 },
          }),
        });
      }

      if (path === "/v1/practitioners/me/slots" && method === "POST") {
        if (failOverlapOnce) {
          failOverlapOnce = false;
          return route.fulfill({
            status: 409,
            contentType: "application/json",
            body: JSON.stringify({
              success: false,
              errorCode: "SLOT_OVERLAP",
              message: "Slot overlaps existing availability",
            }),
          });
        }
        const body = req.postDataJSON() as
          | {
              slots?: Array<{
                startTime: string;
                endTime: string;
                slotType: "in_person" | "online";
              }>;
            }
          | { startTime: string; endTime: string; slotType: "in_person" | "online" };
        const incoming =
          "slots" in body && Array.isArray(body.slots)
            ? body.slots
            : [
                body as {
                  startTime: string;
                  endTime: string;
                  slotType: "in_person" | "online";
                },
              ];
        const created = incoming.map((item, idx) => ({
          id: idx === 0 ? SLOT_ID_1 : `550e8400-e29b-41d4-a716-44665544009${idx}`,
          startTime: item.startTime,
          endTime: item.endTime,
          slotType: item.slotType,
          isBooked: false,
          feeAmount: 1500,
          feeCurrency: "PKR",
          feeBand: "day" as const,
        }));
        slotsState.push(...created);
        return route.fulfill({
          status: 201,
          contentType: "application/json",
          body: JSON.stringify({ success: true, data: created }),
        });
      }

      if (path === `/v1/practitioners/me/slots/${SLOT_ID_1}` && method === "DELETE") {
        const idx = slotsState.findIndex((s) => s.id === SLOT_ID_1);
        if (idx >= 0) slotsState.splice(idx, 1);
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({ success: true, data: { deleted: true } }),
        });
      }

      if (path === "/v1/practitioners/me/appointments" && method === "GET") {
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            success: true,
            data: appointmentsState,
            meta: { total: appointmentsState.length, page: 1, limit: 100, totalPages: 1 },
          }),
        });
      }

      if (path === `/v1/appointments/${APPT_FUTURE_ID}/cancel` && method === "POST") {
        const body = req.postDataJSON() as { reason?: string };
        appointmentsState[0] = {
          ...appointmentsState[0],
          status: "cancelled",
          ...(body.reason ? { reason: appointmentsState[0].reason } : {}),
        };
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({ success: true, data: appointmentsState[0] }),
        });
      }

      if (path === `/v1/appointments/${APPT_PAST_ID}/complete` && method === "POST") {
        appointmentsState[1] = {
          ...appointmentsState[1],
          status: "fulfilled",
        };
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            success: true,
            data: { ...appointmentsState[1], encounterId: "enc-1" },
          }),
        });
      }

      return route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({ success: true, data: {} }),
      });
    });

    await page.goto("/doctor/schedule");

    await expect(page.getByText("Amina Tariq")).toBeVisible();
    await expect(page.getByText("Bilal Ahmed")).toBeVisible();
    await expect(page.getByText(/Night • Rs 2,000/)).toBeVisible();

    // Create single availability slot for today in PKT
    await page.locator("#slot-date").fill(todayKey);
    await page.locator("#slot-start").fill("14:00");
    await page.locator("#slot-end").fill("15:00");
    await page.locator("#slot-type").selectOption("in_person");

    const createReqPromise = page.waitForRequest(
      (r) =>
        r.url().includes("/api/proxy/v1/practitioners/me/slots") && r.method() === "POST"
    );
    await page.getByRole("button", { name: "Create slot(s)" }).click();
    const createReq = await createReqPromise;
    expect(createReq.postDataJSON()).toEqual({
      startTime: new Date(`${todayKey}T09:00:00.000Z`).toISOString(),
      endTime: new Date(`${todayKey}T10:00:00.000Z`).toISOString(),
      slotType: "in_person",
    });

    // Newly created free slot is shown with PKT time range and PKR fee
    await expect(page.getByText(/2:00 PM .* 3:00 PM PKT/)).toBeVisible();
    await expect(page.getByText("Free", { exact: true })).toBeVisible();
    await expect(page.getByText(/Day • Rs 1,500/).first()).toBeVisible();

    // Error mapping test: overlap 409 shows bilingual mapped error message
    failOverlapOnce = true;
    await page.getByRole("button", { name: "Create slot(s)" }).click();
    await expect(page.locator("p[role='alert']")).toContainText(
      "This time slot overlaps with an existing availability slot."
    );

    // Delete the free slot via confirmation dialog
    await page.getByRole("button", { name: "Delete slot" }).click();
    const deleteDialog = page.getByRole("dialog");
    await expect(deleteDialog).toBeVisible();
    await deleteDialog.getByRole("button", { name: "Delete slot" }).click();
    await expect(page.getByText("Free", { exact: true })).toHaveCount(0);

    // Cancel the future booked appointment with a required reason
    const futureCard = page
      .locator("div.rounded-hd-field")
      .filter({ hasText: "Amina Tariq" });
    await futureCard.getByRole("button", { name: "Cancel appointment" }).click();
    const cancelDialog = page.getByRole("dialog");
    await expect(cancelDialog).toBeVisible();
    await cancelDialog.locator("textarea, input").first().fill("Hospital emergency");

    const cancelReqPromise = page.waitForRequest(
      (r) =>
        r.url().includes(`/api/proxy/v1/appointments/${APPT_FUTURE_ID}/cancel`) &&
        r.method() === "POST"
    );
    await cancelDialog.getByRole("button", { name: "Cancel appointment" }).click();
    const cancelReq = await cancelReqPromise;
    expect(cancelReq.postDataJSON()).toEqual({ reason: "Hospital emergency" });
    await expect(futureCard.getByText("Cancelled", { exact: true })).toBeVisible();

    // Complete the started appointment with consultation notes
    const pastCard = page
      .locator("div.rounded-hd-field")
      .filter({ hasText: "Bilal Ahmed" });
    await pastCard.getByRole("button", { name: "Complete appointment" }).click();
    const completeDialog = page.getByRole("dialog");
    await expect(completeDialog).toBeVisible();
    await completeDialog
      .locator("textarea")
      .fill("Vitals stable; advised follow-up in 2 weeks.");
    await completeDialog.getByRole("button", { name: "Confirm completion" }).click();
    await expect(pastCard.getByText("Completed", { exact: true })).toBeVisible();
  });

  test("doctor updates day and night consultation fees in settings", async ({ page }) => {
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

    let patchedBody: Record<string, unknown> | null = null;

    await page.route("**/api/proxy/v1/**", async (route) => {
      const req = route.request();
      const url = new URL(req.url());
      const path = url.pathname.replace(/^\/api\/proxy/, "");
      const method = req.method();

      if (path === "/v1/auth/me" && method === "GET") {
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            success: true,
            data: {
              id: "doc-1",
              role: "practitioner",
              givenName: "Dr",
              familyName: "Khan",
            },
          }),
        });
      }

      if (path === "/v1/practitioners/me" && method === "GET") {
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            success: true,
            data: {
              id: "prac-1",
              verificationStatus: "approved",
              feeAmount: 1500,
              feeNightAmount: 2000,
              feeCurrency: "PKR",
            },
          }),
        });
      }

      if (path === "/v1/practitioners/me" && method === "PATCH") {
        patchedBody = req.postDataJSON() as Record<string, unknown>;
        return route.fulfill({
          status: 200,
          contentType: "application/json",
          body: JSON.stringify({
            success: true,
            data: {
              id: "prac-1",
              verificationStatus: "approved",
              feeAmount: patchedBody.feeAmount,
              feeNightAmount: patchedBody.feeNightAmount,
              feeCurrency: patchedBody.feeCurrency ?? "PKR",
            },
          }),
        });
      }

      return route.fulfill({
        status: 200,
        contentType: "application/json",
        body: JSON.stringify({ success: true, data: {} }),
      });
    });

    await page.goto("/doctor/settings");
    const nightInput = page.locator("#doc-fee-night");
    await expect(nightInput).toHaveValue("2000");
    await nightInput.fill("2500");

    const patchPromise = page.waitForRequest(
      (r) => r.url().includes("/api/proxy/v1/practitioners/me") && r.method() === "PATCH"
    );
    await page.getByRole("button", { name: /Save/i }).first().click();
    const patchReq = await patchPromise;
    expect(patchReq.postDataJSON()).toMatchObject({
      feeNightAmount: 2500,
    });
  });
});
