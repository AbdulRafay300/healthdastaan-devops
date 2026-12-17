import { defineConfig, devices } from "@playwright/test";

import { signingKey, upstreamUrl } from "./e2e/fixture-session";

export default defineConfig({
  testDir: "./e2e",
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: "list",
  use: {
    baseURL: process.env.PLAYWRIGHT_TEST_BASE_URL || "http://127.0.0.1:3001",
    trace: "on-first-retry",
    headless: true,
  },
  projects: [
    {
      name: "chromium",
      use: { ...devices["Desktop Chrome"] },
    },
  ],
  webServer: [
    {
      command: "node e2e/fixture-upstream.mjs",
      url: upstreamUrl + "/ready",
      reuseExistingServer: false,
    },
    {
      env: { INTERNAL_API_BASE_URL: upstreamUrl, JWT_ACCESS_SECRET: signingKey },
      command: process.env.PLAYWRIGHT_USE_BUILD
        ? "npm run start -- -p 3001"
        : "npm run dev -- -p 3001",
      url: "http://127.0.0.1:3001",
      reuseExistingServer: false,
      timeout: 120000,
    },
  ],
});
