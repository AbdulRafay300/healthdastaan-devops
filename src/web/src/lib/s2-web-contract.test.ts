import snapshot from "../../tests/s2-error-codes.json";
import { readFileSync, existsSync } from "node:fs";
import { expect, it } from "vitest";
import en from "../../messages/en.json";
import ur from "../../messages/ur.json";
import { loginIdentifier, otpCode, strongPassword } from "@/features/auth/field-rules";
import { matchAllowlistedRoute } from "./bff-allowlist";

it("covers the registered error catalogue in English and Urdu", () => {
  const registry = "../healthdastaanbackend/docs/03-api/error-codes.json";
  const codes: { code: string }[] = existsSync(registry)
    ? JSON.parse(readFileSync(registry, "utf8")).codes
    : snapshot.map((code) => ({ code }));
  for (const { code } of codes) {
    expect(en.apiErrors).toHaveProperty(code, expect.any(String));
    expect(ur.apiErrors).toHaveProperty(code, expect.any(String));
  }
});
it("validates OTP and passwords without discarding leading zeros or accepting weak passwords", () => {
  expect(otpCode.parse("012345")).toBe("012345");
  expect(otpCode.safeParse("12345").success).toBe(false);
  expect(strongPassword.safeParse("password123").success).toBe(false);
  expect(loginIdentifier.parse("03001234567")).toBe("+923001234567");
});
it("scopes limited session access to exact methods and paths", () => {
  const match = (path: string, method: string) =>
    matchAllowlistedRoute(path.split("/"), method);
  expect(match("v1/practitioners/me/application", "GET")).toMatchObject({
    allowed: true,
    application: true,
  });
  expect(match("v1/practitioners/me/application", "POST")).toEqual({ allowed: false });
  expect(match("v1/practitioners/me/credentials/bad-id", "DELETE")).toEqual({
    allowed: false,
  });
  expect(match("v1/shared/patients", "GET")).not.toHaveProperty("application");
});
