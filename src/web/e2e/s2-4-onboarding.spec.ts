import { expect, test } from "@playwright/test";

const challenge = "11111111-1111-4111-8111-111111111111";
test("practitioner stages signup and reaches the scoped application after OTP", async ({
  page,
}) => {
  await page.route("**/api/proxy/v1/auth/register/practitioner", (route) =>
    route.fulfill({
      status: 201,
      json: { challengeId: challenge, retryAfterSeconds: 60 },
    })
  );
  await page.route("**/api/proxy/v1/auth/verify-otp", (route) => {
    expect(route.request().postDataJSON()).toEqual({
      challengeId: challenge,
      code: "012345",
      purpose: "verify_account",
    });
    return route.fulfill({ json: { application: true, organization: false } });
  });
  await page.route("**/api/proxy/v1/practitioners/me/application", (route) =>
    route.fulfill({ json: { verificationStatus: "pending", credentials: [] } })
  );
  await page.goto("/signup");
  await page.locator("#signup-fullName").fill("Synthetic Practitioner");
  await page.locator("#signup-email").fill("practice@example.test");
  await page.locator("#signup-phone").fill("03001234567");
  await page.locator("#signup-regNum").fill("12345-P");
  await page.locator("#signup-password").fill("SyntheticPass123!");
  await page.getByRole("checkbox").check();
  await page.getByRole("button", { name: "Request Practitioner Access" }).click();
  await page.getByRole("link", { name: "Verify your account now" }).click();
  await page.locator("#otp-code").fill("012345");
  await page.getByRole("button", { name: "Verify Security Code" }).click();
  await expect(page).toHaveURL(/\/application$/);
  await expect(
    page.getByRole("heading", { name: "Practitioner application" })
  ).toBeVisible();
});

test("organization OTP leads to pending approval", async ({ page }) => {
  await page.route("**/api/proxy/v1/organizations/register", (route) =>
    route.fulfill({
      status: 201,
      json: { challengeId: challenge, retryAfterSeconds: 60 },
    })
  );
  await page.route("**/api/proxy/v1/auth/verify-otp", (route) => {
    expect(route.request().postDataJSON()).toMatchObject({
      challengeId: challenge,
      code: "012345",
    });
    return route.fulfill({ json: { application: false, organization: true } });
  });
  await page.goto("/organization/register");
  for (const [id, value] of Object.entries({
    "org-name": "Synthetic Clinic",
    "org-phone": "+924235889000",
    "org-email": "clinic@example.test",
    "org-admin-name": "Synthetic Owner",
    "org-admin-email": "owner@example.test",
    "org-admin-phone": "03121234567",
    "org-password": "SyntheticPass123!",
  })) {
    await page.locator("#" + id).fill(value);
  }
  await page.locator("form button[type=submit]").click();
  await page.getByRole("link", { name: "Verify Administrator Account" }).click();
  await page.locator("#otp-code").fill("012345");
  await page.getByRole("button", { name: "Verify Security Code" }).click();
  await expect(page).toHaveURL(/\/organization\/pending$/);
});

for (const [destination, path] of [
  ["mobile", "/mobile-app"],
  ["admin", "/wrong-portal?destination=admin"],
]) {
  test(
    "routes wrong-portal " + destination + " using the structured hint",
    async ({ page }) => {
      await page.route("**/api/auth/login", (route) =>
        route.fulfill({ status: 403, json: { errorCode: "WRONG_PORTAL", destination } })
      );
      await page.goto("/login");
      await page.locator("#email").fill("user@example.test");
      await page.locator("#password").fill("SyntheticPass123!");
      await page.locator("#login-submit-button").click();
      await expect(page).toHaveURL(new URL(path, page.url()).toString());
    }
  );
}

test("rejects unlisted application methods and invalid credential identifiers", async ({
  request,
}) => {
  expect(
    (await request.post("/api/proxy/v1/practitioners/me/application")).status()
  ).toBe(403);
  expect(
    (
      await request.delete("/api/proxy/v1/practitioners/me/credentials/not-a-uuid")
    ).status()
  ).toBe(403);
  expect((await request.get("/api/proxy/v1/practitioners/me/application")).status()).toBe(
    401
  );
});

for (const errorCode of ["PRACTITIONER_NOT_APPROVED", "PRACTITIONER_REJECTED"]) {
  test("routes limited login to the application for " + errorCode, async ({ page }) => {
    await page.route("**/api/auth/login", (route) =>
      route.fulfill({ status: 403, json: { errorCode, application: true } })
    );
    await page.route("**/api/proxy/v1/practitioners/me/application", (route) =>
      route.fulfill({ json: { verificationStatus: "pending", credentials: [] } })
    );
    await page.goto("/login");
    await page.locator("#email").fill("applicant@example.test");
    await page.locator("#password").fill("SyntheticPass123!");
    await page.locator("#login-submit-button").click();
    await expect(
      page.getByRole("heading", { name: "Practitioner application" })
    ).toBeVisible();
  });
}
