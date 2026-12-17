import { setApplicationCookie, wrongPortalDestination } from "@/lib/bff-application";
import { z } from "zod";
import { loginIdentifier } from "@/features/auth/field-rules";
import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import {
  applyNoStoreHeaders,
  clearAuthCookies,
  getBackendBaseUrl,
  isValidSameOrigin,
  setAuthCookies,
} from "@/lib/bff-cookies";

const payloadSchema = z.object({
  identifier: loginIdentifier,
  password: z.string().min(8),
  portal: z.enum(["doctor", "org"]).default("doctor"),
});

export async function POST(request: NextRequest) {
  if (!isValidSameOrigin(request)) {
    return applyNoStoreHeaders(
      NextResponse.json(
        {
          statusCode: 403,
          errorCode: "CSRF_FORBIDDEN",
          message: "Cross-origin request rejected.",
        },
        { status: 403 }
      )
    );
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return applyNoStoreHeaders(
      NextResponse.json(
        { statusCode: 400, errorCode: "BAD_REQUEST", message: "Invalid JSON payload." },
        { status: 400 }
      )
    );
  }

  const payload = payloadSchema.safeParse(body);
  if (!payload.success)
    return applyNoStoreHeaders(
      NextResponse.json({ errorCode: "BAD_REQUEST" }, { status: 400 })
    );

  const requestId = request.headers.get("x-request-id") || crypto.randomUUID();
  const baseUrl = getBackendBaseUrl();

  try {
    const backendRes = await fetch(`${baseUrl}/v1/auth/login`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
        "X-Request-Id": requestId,
      },
      body: JSON.stringify({ ...payload.data, platform: "web" }),
      cache: "no-store",
      redirect: "error",
    });

    const data = (await backendRes.json().catch(() => null)) as Record<
      string,
      unknown
    > | null;

    if (!backendRes.ok || !data) {
      const errorCode =
        typeof data?.errorCode === "string" ? data.errorCode : "AUTH_FAILED";
      const application =
        backendRes.status === 403 &&
        (errorCode === "PRACTITIONER_NOT_APPROVED" ||
          errorCode === "PRACTITIONER_REJECTED") &&
        typeof data?.applicationToken === "string" &&
        data.applicationToken.length > 0;
      const retryAfter =
        typeof data?.retryAfterSeconds === "number"
          ? data.retryAfterSeconds
          : Number(backendRes.headers.get("retry-after"));
      const errRes = NextResponse.json(
        {
          errorCode,
          requestId,
          ...(backendRes.status === 429 && Number.isFinite(retryAfter) && retryAfter > 0
            ? { retryAfterSeconds: retryAfter }
            : {}),
          ...(application ? { application: true } : {}),
          ...(errorCode === "WRONG_PORTAL"
            ? { destination: wrongPortalDestination(data?.destination) }
            : {}),
        },
        { status: backendRes.ok ? 502 : backendRes.status }
      );
      clearAuthCookies(errRes);
      if (application) setApplicationCookie(errRes, data.applicationToken as string);
      return applyNoStoreHeaders(errRes);
    }

    const accessToken = typeof data.accessToken === "string" ? data.accessToken : "";
    const refreshToken = typeof data.refreshToken === "string" ? data.refreshToken : "";

    if (!accessToken) {
      return applyNoStoreHeaders(
        NextResponse.json(
          {
            statusCode: 502,
            errorCode: "INVALID_AUTH_RESPONSE",
            message: "Missing token from backend.",
          },
          { status: 502 }
        )
      );
    }

    // Never expose raw accessToken or refreshToken to browser JavaScript
    const response = NextResponse.json({ user: data.user ?? null }, { status: 200 });
    setApplicationCookie(response, "");
    setAuthCookies(response, accessToken, refreshToken || undefined);
    return applyNoStoreHeaders(response);
  } catch {
    return applyNoStoreHeaders(
      NextResponse.json(
        {
          statusCode: 502,
          errorCode: "BACKEND_UNREACHABLE",
          message: "Unable to reach auth service.",
        },
        { status: 502 }
      )
    );
  }
}
