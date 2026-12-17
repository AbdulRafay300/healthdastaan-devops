import { describe, it, expect } from "vitest";
import crypto from "node:crypto";
import {
  parseJwtPayload,
  verifyAccessToken,
  verifyAccessTokenCrypto,
  isAuthorizedForPortalRole,
} from "./jwt-auth";

const TEST_HMAC_SECRET = "vitest_unit_jwt_access_secret_32_chars_min!";

function createSignedJwt(
  payload: Record<string, unknown>,
  secret = TEST_HMAC_SECRET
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

describe("jwt-auth Zero-Client-Trust verification", () => {
  it("returns null for malformed tokens", () => {
    expect(parseJwtPayload(null)).toBeNull();
    expect(parseJwtPayload("")).toBeNull();
    expect(parseJwtPayload("invalid-token")).toBeNull();
    expect(parseJwtPayload("a.b")).toBeNull();
    expect(verifyAccessToken("not.a.token").isValid).toBe(false);
  });

  it("verifies a valid practitioner token for doctor role", () => {
    const futureExp = Math.floor(Date.now() / 1000) + 3600;
    const token = createSignedJwt({
      sub: "usr-doc-123",
      email: "doc@healthdastaan.com",
      roles: ["practitioner"],
      exp: futureExp,
    });

    const result = verifyAccessToken(token);
    expect(result.isValid).toBe(true);
    expect(result.isExpired).toBe(false);
    expect(result.userId).toBe("usr-doc-123");
    expect(result.verifiedRoles).toEqual(["doctor"]);

    expect(isAuthorizedForPortalRole(token, "doctor")).toBe(true);
    expect(isAuthorizedForPortalRole(token, "org")).toBe(false);
  });

  it("verifies an organization admin token for org role", () => {
    const futureExp = Math.floor(Date.now() / 1000) + 3600;
    const token = createSignedJwt({
      sub: "usr-org-456",
      email: "admin@hospital.com",
      roles: ["org_admin"],
      exp: futureExp,
    });

    const result = verifyAccessToken(token);
    expect(result.isValid).toBe(true);
    expect(result.verifiedRoles).toEqual(["org"]);

    expect(isAuthorizedForPortalRole(token, "doctor")).toBe(false);
    expect(isAuthorizedForPortalRole(token, "org")).toBe(true);
  });

  it("verifies dual-role tokens for both doctor and org", () => {
    const futureExp = Math.floor(Date.now() / 1000) + 3600;
    const token = createSignedJwt({
      sub: "usr-dual-789",
      roles: ["doctor", "org_staff"],
      exp: futureExp,
    });

    const result = verifyAccessToken(token);
    expect(result.isValid).toBe(true);
    expect(result.verifiedRoles).toContain("doctor");
    expect(result.verifiedRoles).toContain("org");

    expect(isAuthorizedForPortalRole(token, "doctor")).toBe(true);
    expect(isAuthorizedForPortalRole(token, "org")).toBe(true);
  });

  it("detects expired tokens and denies authorization", () => {
    const pastExp = Math.floor(Date.now() / 1000) - 60; // 1 minute ago
    const expiredToken = createSignedJwt({
      sub: "usr-doc-expired",
      roles: ["practitioner"],
      exp: pastExp,
    });

    const result = verifyAccessToken(expiredToken);
    expect(result.isValid).toBe(false);
    expect(result.isExpired).toBe(true);
    expect(result.verifiedRoles).toEqual([]);

    expect(isAuthorizedForPortalRole(expiredToken, "doctor")).toBe(false);
  });

  it("denies access to patient-only or admin-only tokens", () => {
    const futureExp = Math.floor(Date.now() / 1000) + 3600;
    const patientToken = createSignedJwt({
      sub: "usr-patient-111",
      roles: ["patient"],
      exp: futureExp,
    });

    expect(isAuthorizedForPortalRole(patientToken, "doctor")).toBe(false);
    expect(isAuthorizedForPortalRole(patientToken, "org")).toBe(false);
  });

  it("rejects tampered HMAC signatures in cryptographic verification", async () => {
    const futureExp = Math.floor(Date.now() / 1000) + 3600;
    const validToken = createSignedJwt({
      sub: "usr-doc-valid",
      roles: ["practitioner"],
      exp: futureExp,
    });

    const validRes = await verifyAccessTokenCrypto(validToken, TEST_HMAC_SECRET);
    expect(validRes.isValid).toBe(true);
    expect(validRes.verifiedRoles).toEqual(["doctor"]);

    const forgedToken = createSignedJwt(
      {
        sub: "usr-attacker",
        roles: ["practitioner"],
        exp: futureExp,
      },
      "wrong_signing_secret"
    );
    const forgedRes = await verifyAccessTokenCrypto(forgedToken, TEST_HMAC_SECRET);
    expect(forgedRes.isValid).toBe(false);
    expect(forgedRes.verifiedRoles).toEqual([]);
  });

  it("does not grant org access for pending or rejected organizations", () => {
    const futureExp = Math.floor(Date.now() / 1000) + 3600;
    const pendingOrgToken = createSignedJwt({
      sub: "usr-org-pending",
      roles: ["patient"],
      organizations: [{ id: "org-1", status: "pending" }],
      exp: futureExp,
    });

    const result = verifyAccessToken(pendingOrgToken);
    expect(result.verifiedRoles).toEqual([]);
  });
});
