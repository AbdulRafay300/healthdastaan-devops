import { describe, it, expect, beforeEach, afterEach } from "vitest";
import crypto from "node:crypto";
import {
  assertPortalRole,
  CookieReader,
  getProfileCompletionRedirect,
} from "./role-guard";

const TEST_JWT_SECRET = "vitest_zero_trust_guard_secret_32_chars_long";

function createSignedJwt(
  payload: Record<string, unknown>,
  secret = TEST_JWT_SECRET
): string {
  const header = Buffer.from(JSON.stringify({ alg: "HS256", typ: "JWT" })).toString(
    "base64url"
  );
  const payloadStr = Buffer.from(JSON.stringify(payload)).toString("base64url");
  const signature = crypto
    .createHmac("sha256", secret)
    .update(`${header}.${payloadStr}`)
    .digest("base64url");
  return `${header}.${payloadStr}.${signature}`;
}

function getRedirectUrl(error: unknown): string | null {
  if (!error || typeof error !== "object") return null;
  const e = error as { digest?: string; message?: string; url?: string };
  if (typeof e.url === "string") return e.url;
  if (typeof e.digest === "string" && e.digest.startsWith("NEXT_REDIRECT;")) {
    const parts = e.digest.split(";");
    return parts[2] || parts[1] || null;
  }
  if (typeof e.message === "string" && e.message.startsWith("NEXT_REDIRECT;")) {
    const parts = e.message.split(";");
    return parts[2] || parts[1] || null;
  }
  return null;
}

describe("Zero-Client-Trust Role Guard Verification", () => {
  let mockCookies: Record<string, string> = {};

  const cookieStore: CookieReader = {
    get: (name: string) => (mockCookies[name] ? { value: mockCookies[name] } : undefined),
  };

  const originalSecret = process.env.JWT_ACCESS_SECRET;

  beforeEach(() => {
    mockCookies = {};
    process.env.JWT_ACCESS_SECRET = TEST_JWT_SECRET;
  });

  afterEach(() => {
    if (originalSecret === undefined) {
      delete process.env.JWT_ACCESS_SECRET;
    } else {
      process.env.JWT_ACCESS_SECRET = originalSecret;
    }
  });

  it("blocks access when an attacker sets portal_role=org in cookies without a token", async () => {
    mockCookies["portal_role"] = "org"; // Spoofed cookie without token

    try {
      await assertPortalRole("org", cookieStore);
      expect.unreachable("Should have redirected");
    } catch (err) {
      expect(getRedirectUrl(err)).toBe("/login");
    }
  });

  it("blocks access when an attacker sets portal_role=doctor without a token", async () => {
    mockCookies["portal_role"] = "doctor"; // Spoofed cookie without token

    try {
      await assertPortalRole("doctor", cookieStore);
      expect.unreachable("Should have redirected");
    } catch (err) {
      expect(getRedirectUrl(err)).toBe("/login");
    }
  });

  it("blocks a doctor from accessing /org even if portal_role cookie is set to org", async () => {
    const validDoctorToken = createSignedJwt({
      sub: "usr-doc-999",
      roles: ["practitioner"],
      exp: Math.floor(Date.now() / 1000) + 3600,
    });

    mockCookies["hd_access_token"] = validDoctorToken;
    mockCookies["portal_role"] = "org"; // Attacker attempts role spoofing

    try {
      await assertPortalRole("org", cookieStore);
      expect.unreachable("Should have redirected");
    } catch (err) {
      expect(getRedirectUrl(err)).toBe("/unauthorized?required=org&current=doctor");
    }
  });

  it("permits access to /doctor when carrying a verified practitioner token", async () => {
    const validDoctorToken = createSignedJwt({
      sub: "usr-doc-999",
      roles: ["practitioner"],
      exp: Math.floor(Date.now() / 1000) + 3600,
    });

    mockCookies["hd_access_token"] = validDoctorToken;
    mockCookies["portal_role"] = "doctor";

    await expect(assertPortalRole("doctor", cookieStore)).resolves.toBeUndefined();
  });

  it("permits access to /org when carrying a verified organization token", async () => {
    const validOrgToken = createSignedJwt({
      sub: "usr-org-888",
      roles: ["org_admin"],
      exp: Math.floor(Date.now() / 1000) + 3600,
    });

    mockCookies["hd_access_token"] = validOrgToken;
    mockCookies["portal_role"] = "org";

    await expect(assertPortalRole("org", cookieStore)).resolves.toBeUndefined();
  });

  it("blocks an organization admin from accessing /doctor", async () => {
    const validOrgToken = createSignedJwt({
      sub: "usr-org-888",
      roles: ["org_admin"],
      exp: Math.floor(Date.now() / 1000) + 3600,
    });

    mockCookies["hd_access_token"] = validOrgToken;
    mockCookies["portal_role"] = "doctor"; // Attacker attempts to access doctor workspace

    try {
      await assertPortalRole("doctor", cookieStore);
      expect.unreachable("Should have redirected");
    } catch (err) {
      expect(getRedirectUrl(err)).toBe("/unauthorized?required=doctor&current=org");
    }
  });

  it("rejects an unsigned or forged token and redirects to /login", async () => {
    const forgedToken = createSignedJwt(
      {
        sub: "usr-attacker",
        roles: ["practitioner"],
        exp: Math.floor(Date.now() / 1000) + 3600,
      },
      "invalid_secret_key"
    );
    mockCookies["hd_access_token"] = forgedToken;
    mockCookies["hd_user_roles"] = encodeURIComponent(JSON.stringify(["practitioner"]));

    try {
      await assertPortalRole("doctor", cookieStore);
      expect.unreachable("Should have redirected");
    } catch (err) {
      expect(getRedirectUrl(err)).toBe("/login");
    }
  });

  it("rejects an expired token and forces redirect to /login", async () => {
    const expiredToken = createSignedJwt({
      sub: "usr-doc-expired",
      roles: ["practitioner"],
      exp: Math.floor(Date.now() / 1000) - 300, // Expired 5 minutes ago
    });

    mockCookies["hd_access_token"] = expiredToken;
    mockCookies["portal_role"] = "doctor";

    try {
      await assertPortalRole("doctor", cookieStore);
      expect.unreachable("Should have redirected");
    } catch (err) {
      expect(getRedirectUrl(err)).toBe("/login");
    }
  });

  it("enforces profile completion redirects for incomplete portals without looping on allowed routes", () => {
    expect(
      getProfileCompletionRedirect("/doctor/schedule", "incomplete", "complete")
    ).toBe("/doctor/profile/complete");
    expect(
      getProfileCompletionRedirect("/doctor/profile/complete", "incomplete", "complete")
    ).toBeNull();
    expect(
      getProfileCompletionRedirect("/doctor/settings", "incomplete", "complete")
    ).toBeNull();
    expect(
      getProfileCompletionRedirect("/doctor/schedule", "pending_review", "complete")
    ).toBeNull();
    expect(getProfileCompletionRedirect("/org/staff", "complete", "incomplete")).toBe(
      "/org/profile/complete"
    );
    expect(
      getProfileCompletionRedirect("/org/profile/complete", "complete", "incomplete")
    ).toBeNull();
  });
});
