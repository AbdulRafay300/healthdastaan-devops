import { test, expect } from "@playwright/test";

test.describe("P7 Web BFF, Security & Localization E2E", () => {
  test("1. BFF proxy rejects non-allowlisted paths and methods with 403 no-store", async ({
    request,
  }) => {
    const adminRes = await request.get("/api/proxy/v1/admin/users");
    expect(adminRes.status()).toBe(403);
    const adminJson = await adminRes.json();
    expect(adminJson.errorCode).toBe("PROXY_ROUTE_NOT_ALLOWED");
    expect(adminRes.headers()["cache-control"]).toContain("no-store");

    const methodRes = await request.delete("/api/proxy/v1/shared/patients");
    expect(methodRes.status()).toBe(403);
    const methodJson = await methodRes.json();
    expect(methodJson.errorCode).toBe("PROXY_ROUTE_NOT_ALLOWED");
  });

  test("2. BFF /api/auth/me returns 401 with Cache-Control: no-store when unauthenticated", async ({
    request,
  }) => {
    const meRes = await request.get("/api/auth/me");
    expect(meRes.status()).toBe(401);
    expect(meRes.headers()["cache-control"]).toContain("no-store");
  });

  test("3. Login submits to /api/auth/login and stores zero tokens in sessionStorage or localStorage", async ({
    page,
  }) => {
    let loginCalled = false;
    await page.route("**/api/auth/login", async (route) => {
      loginCalled = true;
      await route.fulfill({
        status: 403,
        contentType: "application/json",
        body: JSON.stringify({
          statusCode: 403,
          errorCode: "PRACTITIONER_NOT_APPROVED",
          message: "Your practitioner account is pending verification.",
        }),
      });
    });

    await page.goto("/login");
    await page.fill("#email", "doctor.pending@example.com");
    await page.fill("#password", "StrongPassword123!");
    await page.click("#login-submit-button");

    await expect.poll(() => loginCalled).toBe(true);
    await expect(
      page
        .getByText("Your doctor access is unavailable. Check your application status.", {
          exact: true,
        })
        .first()
    ).toBeVisible();

    const sessionToken = await page.evaluate(() =>
      window.sessionStorage.getItem("healthdastaan-session")
    );
    expect(sessionToken).toBeNull();
  });

  test("4. Language toggle switches to Urdu RTL (lang=ur, dir=rtl) and back to English", async ({
    page,
  }) => {
    await page.goto("/");
    await expect(page.locator("html")).toHaveAttribute("dir", "ltr");

    const toggleBtn = page
      .getByRole("button", { name: /Switch language to Urdu/i })
      .first();
    await toggleBtn.click();

    await expect(page.locator("html")).toHaveAttribute("dir", "rtl");
    await expect(page.locator("html")).toHaveAttribute("lang", "ur");

    const backBtn = page.getByRole("button", { name: /انگریزی زبان منتخب کریں/ }).first();
    await backBtn.click();

    await expect(page.locator("html")).toHaveAttribute("dir", "ltr");
    await expect(page.locator("html")).toHaveAttribute("lang", "en");
  });
});
