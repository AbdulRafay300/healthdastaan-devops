import { NextRequest } from "next/server";
import { afterEach, describe, expect, it, vi } from "vitest";
import { POST as login } from "@/app/api/auth/login/route";
import { GET as proxy } from "@/app/api/proxy/[...path]/route";

const host = "http://localhost";
const credential = "fixture-application-credential";

afterEach(() => vi.unstubAllGlobals());

describe("scoped application BFF", () => {
  it("consumes the pending-login credential without returning it to browser JavaScript", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValue(
        new Response(
          JSON.stringify({
            errorCode: "PRACTITIONER_NOT_APPROVED",
            applicationToken: credential,
            practitionerStatus: "pending",
            message: "raw diagnostic",
          }),
          { status: 403 }
        )
      )
    );
    const request = new NextRequest(host + "/api/auth/login", {
      method: "POST",
      body: JSON.stringify({
        identifier: "applicant@example.test",
        password: "FixturePassword123!",
        portal: "doctor",
      }),
    });
    const response = await login(request);
    expect(response.status).toBe(403);
    const json = await response.json();
    expect(json).toMatchObject({
      errorCode: "PRACTITIONER_NOT_APPROVED",
      application: true,
    });
    expect(json).not.toHaveProperty("applicationToken");
    expect(json).not.toHaveProperty("message");
    const cookie = response.cookies.get("hd_application_token");
    expect(cookie).toMatchObject({
      value: credential,
      httpOnly: true,
      secure: true,
      sameSite: "strict",
      maxAge: 600,
    });
  });

  it("attaches the limited bearer for application status and denies access to shared patients", async () => {
    const request = (path: string) =>
      new NextRequest(host + "/api/proxy/" + path, {
        headers: { cookie: "hd_application_token=" + credential },
      });
    const upstream = vi.fn().mockResolvedValue(
      new Response(
        JSON.stringify({ data: { verificationStatus: "pending", credentials: [] } }),
        {
          headers: { "content-type": "application/json" },
        }
      )
    );
    vi.stubGlobal("fetch", upstream);
    const profile = "v1/practitioners/me/application";
    const application = await proxy(request(profile), {
      params: Promise.resolve({ path: profile.split("/") }),
    });
    expect(application.status).toBe(200);
    expect(upstream).toHaveBeenCalledWith(
      expect.stringMatching(/\/v1\/practitioners\/me\/application$/),
      expect.objectContaining({
        headers: expect.objectContaining({ Authorization: "Bearer " + credential }),
        redirect: "error",
      })
    );
    const shared = "v1/shared/patients";
    const denied = await proxy(request(shared), {
      params: Promise.resolve({ path: shared.split("/") }),
    });
    expect(denied.status).toBe(401);
    expect(upstream).toHaveBeenCalledTimes(1);
  });
});
