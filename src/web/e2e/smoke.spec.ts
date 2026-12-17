import { test, expect } from "@playwright/test";

test.describe("HealthDastaan Platform Smoke Tests", () => {
  test("1. Home page loads with branding and public navigation", async ({ page }) => {
    await page.goto("/");

    // Verify brand presence
    await expect(page.getByText("HealthDastaan").first()).toBeVisible();

    await expect(page.getByRole("link", { name: /^Home$/i }).first()).toBeVisible();
    await expect(
      page.getByRole("link", { name: /For care teams/i }).first()
    ).toBeVisible();
    await expect(page.getByRole("link", { name: /Mobile app/i }).first()).toBeVisible();
  });

  test("2. /login route renders form shell with email, password, and submit button", async ({
    page,
  }) => {
    await page.goto("/login");

    // Verify form fields
    const emailInput = page.locator("#email");
    const passwordInput = page.locator("#password");
    const submitButton = page.locator("#login-submit-button");

    await expect(emailInput).toBeVisible();
    await expect(passwordInput).toBeVisible();
    await expect(submitButton).toBeVisible();
    await expect(page.getByRole("link", { name: /Forgot password/i })).toBeVisible();
    await expect(
      page.getByRole("link", { name: "Register as a Doctor", exact: true })
    ).toBeVisible();
  });

  test("3. account creation and password recovery pages render", async ({ page }) => {
    await page.goto("/doctor/signup");
    await expect(
      page.getByRole("heading", { name: "Register as a Doctor", exact: true })
    ).toBeVisible();
    await expect(page.locator("#signup-fullName")).toBeVisible();

    await page.goto("/forgot-password");
    await expect(
      page.getByRole("heading", { name: /Forgot your password/i })
    ).toBeVisible();
    await expect(page.locator("#forgot-identifier")).toBeVisible();
  });

  test("4. /doctor route enforces Zero-Client-Trust redirection without a verified session", async ({
    page,
    context,
  }) => {
    await context.clearCookies();

    await page.goto("/doctor");

    // Unauthenticated attempts are redirected to /login immediately
    await expect(page).toHaveURL(/\/login/);

    // Visiting /unauthorized displays the clinical access restriction notice
    await page.goto("/unauthorized?required=doctor&current=unauthorized");
    await expect(page.getByText(/Access Restricted/i)).toBeVisible();
  });

  test("5. English language and LTR direction consistency", async ({ page }) => {
    await page.goto("/");

    // Verify HTML dir and lang attributes are strictly English and LTR
    const html = page.locator("html");
    await expect(html).toHaveAttribute("dir", "ltr");
    await expect(html).toHaveAttribute("lang", "en");
  });
});
