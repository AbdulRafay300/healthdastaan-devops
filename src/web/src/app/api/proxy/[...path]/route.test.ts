import { ACCESS_TOKEN_COOKIE } from "@/lib/bff-cookies";
import { NextRequest } from "next/server";
import { afterEach, describe, expect, it, vi } from "vitest";
import { GET } from "./route";

describe("BFF proxy binary document streaming", () => {
  const patientId = "11111111-1111-4111-8111-111111111111";
  const docId = "22222222-2222-4222-8222-222222222222";

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("streams PDF/image bytes untouched without JSON parsing or UTF-8 text corruption", async () => {
    const rawPdfBytes = new Uint8Array([
      0x25, 0x50, 0x44, 0x46, 0x2d, 0x31, 0x2e, 0x35, 0xff, 0x00, 0xfe,
    ]);
    const fetchMock = vi.fn().mockResolvedValue(
      new Response(rawPdfBytes, {
        status: 200,
        headers: {
          "Content-Type": "application/pdf",
          "Content-Disposition": 'inline; filename="xray.pdf"',
          "X-Content-Type-Options": "nosniff",
        },
      })
    );
    vi.stubGlobal("fetch", fetchMock);

    const req = new NextRequest(
      `http://localhost:3000/api/proxy/v1/shared/patients/${patientId}/documents/${docId}/download`,
      {
        headers: {
          cookie: `${ACCESS_TOKEN_COOKIE}=access-token-1`,
        },
      }
    );
    const res = await GET(req, {
      params: Promise.resolve({
        path: ["v1", "shared", "patients", patientId, "documents", docId, "download"],
      }),
    });

    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toBe("application/pdf");
    expect(res.headers.get("content-disposition")).toBe('inline; filename="xray.pdf"');
    expect(res.headers.get("x-content-type-options")).toBe("nosniff");
    expect(res.headers.get("cache-control")).toContain("no-store");

    const received = new Uint8Array(await res.arrayBuffer());
    expect(Array.from(received)).toEqual(Array.from(rawPdfBytes));
  });
});
