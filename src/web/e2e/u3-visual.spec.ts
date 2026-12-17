import AxeBuilder from "@axe-core/playwright";
import { expect, test } from "@playwright/test";
import { createFixtureToken } from "./fixture-session";

const patient = {
  patientId: "11111111-1111-4111-8111-111111111111",
  patientReference: "Patient/synthetic",
  givenName: "Synthetic",
  familyName: "Patient",
  age: 42,
  gender: "female",
  accessTypes: ["read"],
  dataTypes: ["observation"],
  purposes: ["treatment"],
  expiresAt: "2027-01-05T12:00:00Z",
};

for (const locale of ["en", "ur"] as const) {
  for (const theme of ["light", "dark"] as const) {
    for (const screen of [
      { name: "login", path: "/login", role: null },
      { name: "doctor-patients", path: "/doctor/patients", role: "practitioner" },
      { name: "org-audits", path: "/org/audits", role: "org_owner" },
    ] as const) {
      test(`${screen.name} in ${theme} and ${locale}`, async ({
        page,
        context,
        baseURL,
      }, testInfo) => {
        if (!baseURL) throw new Error("Expected a Playwright base URL");
        await page.setViewportSize({ width: 360, height: 820 });
        await context.addCookies([{ name: "hd_locale", value: locale, url: baseURL }]);
        await page.addInitScript(
          (preference) => localStorage.setItem("healthdastaan-theme", preference),
          theme
        );
        if (screen.role) {
          await context.addCookies([
            {
              name: "hd_access_token",
              value: createFixtureToken(screen.role),
              url: baseURL,
              httpOnly: true,
            },
          ]);
          await page.route("**/api/proxy/v1/shared/patients", (route) =>
            route.fulfill({ json: [patient] })
          );
          await page.route("**/api/proxy/v1/shared/patients/*/summary", (route) =>
            route.fulfill({
              json: {
                patientId: patient.patientId,
                allergies: [],
                activeConditions: [],
                currentMedications: { statements: [], prescriptions: [] },
                latestVitals: [],
              },
            })
          );
        }
        await page.goto(screen.path);
        await expect(page).toHaveURL(new RegExp(screen.path + "$"));
        await expect(page.getByRole("heading", { level: 1 })).toBeVisible();
        if (screen.role)
          await expect(
            page.getByText("Synthetic Patient", { exact: true })
          ).toBeVisible();
        await expect(page.locator("html")).toHaveAttribute("lang", locale);
        await expect(page.locator("html")).toHaveAttribute(
          "dir",
          locale === "ur" ? "rtl" : "ltr"
        );
        if (theme === "dark") await expect(page.locator("html")).toHaveClass(/\bdark\b/);
        else await expect(page.locator("html")).not.toHaveClass(/\bdark\b/);
        await page.evaluate(() => document.fonts.ready);
        expect(
          await page.evaluate(() => document.documentElement.scrollWidth)
        ).toBeLessThanOrEqual(360);
        const path = testInfo.outputPath("screen.png");
        await page.screenshot({ path, fullPage: true, animations: "disabled" });
        await testInfo.attach("screen", { path, contentType: "image/png" });

        if (screen.role) {
          const opener = page.getByRole("button", {
            name: locale === "ur" ? "نیویگیشن کھولیں" : "Open navigation",
          });
          await opener.focus();
          await page.keyboard.press("Enter");
          await expect(page.getByRole("dialog")).toBeVisible();
          await page.keyboard.press("Escape");
          await expect(page.getByRole("dialog")).toBeHidden();
          await expect(opener).toBeFocused();
        }

        const { violations } = await new AxeBuilder({ page }).analyze();
        expect(
          violations
            .filter(({ impact }) => impact === "serious" || impact === "critical")
            .map(({ id, nodes }) => ({
              id,
              elements: nodes.map(({ target, failureSummary }) => ({
                target,
                failureSummary,
              })),
            }))
        ).toEqual([]);
        await page.setViewportSize({ width: 1280, height: 900 });
        const desktop = testInfo.outputPath("desktop.png");
        await page.screenshot({ path: desktop, fullPage: true, animations: "disabled" });
        await testInfo.attach("desktop", { path: desktop, contentType: "image/png" });
      });
    }
  }
}

for (const locale of ["en", "ur"] as const) {
  test(`remaining U3 routes reflow in ${locale}`, async ({ page, context, baseURL }) => {
    if (!baseURL) throw new Error("Expected a Playwright base URL");
    test.setTimeout(120_000);
    await context.addCookies([{ name: "hd_locale", value: locale, url: baseURL }]);
    await page.setViewportSize({ width: 360, height: 820 });
    await page.route("**/api/proxy/**", (route) => route.fulfill({ json: [] }));
    for (const path of [
      "/",
      "/about",
      "/services",
      "/contact",
      "/mobile-app",
      "/status",
      "/signup",
      "/organization/register",
      "/verify-otp",
      "/forgot-password",
      "/reset-password",
      "/unauthorized",
      "/wrong-portal",
      "/organization/pending",
      "/u3-not-found",
    ]) {
      await page.goto(path);
      await expect(page.getByRole("heading", { level: 1 })).toBeVisible();
      await page.evaluate(() => document.fonts.ready);
      expect(
        await page.evaluate(() => document.documentElement.scrollWidth),
        path
      ).toBeLessThanOrEqual(360);
    }
    for (const [role, paths] of [
      [
        "practitioner",
        [
          "/doctor",
          "/doctor/records",
          "/doctor/settings",
          "/doctor/schedule",
          "/doctor/mental-health",
        ],
      ],
      [
        "org_owner",
        ["/org", "/org/staff", "/org/nodes", "/org/settings", "/org/reports"],
      ],
    ] as const) {
      await context.addCookies([
        {
          name: "hd_access_token",
          value: createFixtureToken(role),
          url: baseURL,
          httpOnly: true,
        },
      ]);
      for (const path of paths) {
        await page.goto(path);
        await expect(page.getByRole("heading", { level: 1 })).toBeVisible();
        await page.evaluate(() => document.fonts.ready);
        expect(
          await page.evaluate(() => document.documentElement.scrollWidth),
          path
        ).toBeLessThanOrEqual(360);
      }
    }
  });

  test(`API client dialog retains keyboard focus in ${locale}`, async ({
    page,
    context,
    baseURL,
  }) => {
    if (!baseURL) throw new Error("Expected a Playwright base URL");
    await context.addCookies([
      { name: "hd_locale", value: locale, url: baseURL },
      {
        name: "hd_access_token",
        value: createFixtureToken("org_owner"),
        url: baseURL,
        httpOnly: true,
      },
    ]);
    await page.route("**/api/proxy/v1/organizations/me/api-clients", (route) =>
      route.fulfill({ json: [] })
    );
    await page.goto("/org/nodes");
    const opener = page.getByRole("button", {
      name: locale === "en" ? "Provision Client" : "کلائنٹ بنائیں",
      exact: true,
    });
    await expect(opener).toBeVisible();
    await opener.focus();
    await page.keyboard.press("Enter");
    const dialog = page.getByRole("dialog");
    await expect(dialog).toBeVisible();
    await expect(dialog.getByRole("textbox")).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(dialog.getByRole("checkbox").first()).toBeFocused();
    await page.keyboard.press("Escape");
    await expect(dialog).toHaveCount(0);
    await expect(opener).toBeFocused();
  });
}
