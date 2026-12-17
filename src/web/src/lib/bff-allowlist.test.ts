import { describe, expect, it } from "vitest";
import { matchAllowlistedRoute } from "./bff-allowlist";
import { resolveRolesFromPayload } from "./jwt-auth";

describe("BFF Proxy Route Allowlist", () => {
  const sampleUuid = "11111111-1111-4111-8111-111111111111";

  it("allows documented doctor and org routes with exact methods", () => {
    expect(matchAllowlistedRoute(["v1", "shared", "patients"], "GET")).toEqual({
      allowed: true,
      normalizedPath: "/v1/shared/patients",
      requiresAuth: true,
    });

    expect(
      matchAllowlistedRoute(
        ["v1", "shared", "patients", sampleUuid, "observations"],
        "POST"
      )
    ).toEqual({
      allowed: true,
      normalizedPath: `/v1/shared/patients/${sampleUuid}/observations`,
      requiresAuth: true,
    });

    expect(matchAllowlistedRoute(["v1", "practitioners", "me"], "PATCH")).toEqual({
      allowed: true,
      normalizedPath: "/v1/practitioners/me",
      requiresAuth: true,
    });

    expect(
      matchAllowlistedRoute(["v1", "fhir", "patients", sampleUuid, "$everything"], "GET")
    ).toEqual({
      allowed: true,
      normalizedPath: `/v1/fhir/patients/${sampleUuid}/$everything`,
      requiresAuth: true,
    });

    expect(
      matchAllowlistedRoute(
        ["v1", "shared", "patients", sampleUuid, "documents", sampleUuid, "download"],
        "GET"
      )
    ).toEqual({
      allowed: true,
      normalizedPath: `/v1/shared/patients/${sampleUuid}/documents/${sampleUuid}/download`,
      requiresAuth: true,
    });
  });

  it("rejects non-allowlisted paths, wrong methods, traversal, and SSRF URLs", () => {
    expect(matchAllowlistedRoute(["v1", "admin", "users"], "GET").allowed).toBe(false);
    expect(matchAllowlistedRoute(["v1", "shared", "patients"], "DELETE").allowed).toBe(
      false
    );
    expect(
      matchAllowlistedRoute(["v1", "fhir", "Procedure", sampleUuid], "GET").allowed
    ).toBe(false);
    expect(matchAllowlistedRoute(["v1", "shared", "..", "admin"], "GET").allowed).toBe(
      false
    );
    expect(matchAllowlistedRoute(["https://evil.example", "v1"], "GET").allowed).toBe(
      false
    );
  });

  it("allows practitioner slots and appointments routes and rejects unsafe variants", () => {
    const sampleUuid = "550e8400-e29b-41d4-a716-446655440000";

    expect(
      matchAllowlistedRoute(["v1", "practitioners", "me", "slots"], "GET").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "practitioners", "me", "slots"], "POST").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "practitioners", "me", "slots"], "DELETE").allowed
    ).toBe(false);
    expect(
      matchAllowlistedRoute(["v1", "practitioners", "me", "slots", sampleUuid], "DELETE")
        .allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(
        ["v1", "practitioners", "me", "slots", "not-a-uuid"],
        "DELETE"
      ).allowed
    ).toBe(false);
    expect(
      matchAllowlistedRoute(["v1", "practitioners", "me", "appointments"], "GET").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "practitioners", "me", "appointments"], "POST").allowed
    ).toBe(false);
    expect(
      matchAllowlistedRoute(["v1", "appointments", sampleUuid, "cancel"], "POST").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "appointments", sampleUuid, "complete"], "POST")
        .allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "appointments", "not-a-uuid", "cancel"], "POST")
        .allowed
    ).toBe(false);
    expect(matchAllowlistedRoute(["v1", "appointments", "me"], "GET").allowed).toBe(
      false
    );
    expect(matchAllowlistedRoute(["v1", "appointments"], "POST").allowed).toBe(false);
  });

  it("allows CR-02 verification, sessions, CNIC reveal, change-requests, records amend, and payments routes cleanly", () => {
    const sampleUuid = "550e8400-e29b-41d4-a716-446655440000";

    expect(
      matchAllowlistedRoute(["v1", "auth", "me", "verify", "start"], "POST").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "auth", "me", "verify", "confirm"], "POST").allowed
    ).toBe(true);
    expect(matchAllowlistedRoute(["v1", "auth", "session"], "GET").allowed).toBe(true);
    expect(matchAllowlistedRoute(["v1", "auth", "sessions"], "GET").allowed).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "auth", "sessions", "sign-out-others"], "POST").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "auth", "sessions", sampleUuid], "DELETE").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "auth", "sessions", "bad-id"], "DELETE").allowed
    ).toBe(false);
    expect(
      matchAllowlistedRoute(["v1", "me", "identity", "reveal"], "POST").allowed
    ).toBe(true);
    expect(matchAllowlistedRoute(["v1", "me", "identity", "reveal"], "GET").allowed).toBe(
      false
    );
    expect(
      matchAllowlistedRoute(["v1", "me", "profile-change-requests"], "POST").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(
        ["v1", "me", "profile-change-requests", sampleUuid, "cancel"],
        "PATCH"
      ).allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "reference", "practitioner-categories"], "GET").allowed
    ).toBe(true);
    expect(matchAllowlistedRoute(["v1", "features"], "GET").allowed).toBe(true);
    expect(matchAllowlistedRoute(["v1", "phr", "encounters"], "POST").allowed).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "phr", "encounters", sampleUuid], "PATCH").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(["v1", "phr", "medication-requests"], "POST").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(
        ["v1", "phr", "records", "observation", sampleUuid, "history"],
        "GET"
      ).allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(
        ["v1", "phr", "records", "invalid_type", sampleUuid, "history"],
        "GET"
      ).allowed
    ).toBe(false);
    expect(
      matchAllowlistedRoute(["v1", "phr", "record-correction-requests"], "GET").allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(
        ["v1", "phr", "record-correction-requests", sampleUuid],
        "PATCH"
      ).allowed
    ).toBe(true);
    expect(
      matchAllowlistedRoute(
        ["v1", "payments", "appointments", sampleUuid, "paid-at-clinic"],
        "POST"
      ).allowed
    ).toBe(true);
  });
});

describe("Role Resolution Contract Alignment", () => {
  it("grants doctor role when verificationStatus is approved without legacy verified boolean", () => {
    const roles = resolveRolesFromPayload({
      roles: ["practitioner"],
      practitioner: { id: "prac-1", verificationStatus: "approved" },
    });
    expect(roles).toEqual(["doctor"]);
  });

  it("denies org role when organizations array has only pending organizations", () => {
    const roles = resolveRolesFromPayload({
      roles: ["org_staff"],
      organizations: [{ id: "org-1", role: "staff", status: "pending" }],
    });
    expect(roles).toEqual([]);
  });
});
