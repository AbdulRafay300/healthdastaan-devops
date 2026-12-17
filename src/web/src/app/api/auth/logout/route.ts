import { APPLICATION_COOKIE } from "@/lib/bff-application";
import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import {
  ACCESS_TOKEN_COOKIE,
  REFRESH_TOKEN_COOKIE,
  applyNoStoreHeaders,
  clearAuthCookies,
  getBackendBaseUrl,
  isValidSameOrigin,
} from "@/lib/bff-cookies";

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

  const accessToken = request.cookies.get(ACCESS_TOKEN_COOKIE)?.value;
  const refreshToken = request.cookies.get(REFRESH_TOKEN_COOKIE)?.value;
  const requestId = request.headers.get("x-request-id") || crypto.randomUUID();
  const baseUrl = getBackendBaseUrl();

  const applicationToken = request.cookies.get(APPLICATION_COOKIE)?.value;
  const bearer = accessToken ?? applicationToken;
  if (bearer || refreshToken) {
    try {
      await fetch(`${baseUrl}/v1/auth/logout`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Accept: "application/json",
          ...(bearer ? { Authorization: "Bearer " + bearer } : {}),
          "X-Request-Id": requestId,
        },
        body: JSON.stringify({ refreshToken }),
        cache: "no-store",
        redirect: "error",
      });
    } catch {
      // Best-effort revocation; cookies are always cleared locally
    }
  }

  const response = NextResponse.json(
    { message: "Logged out successfully." },
    { status: 200 }
  );
  clearAuthCookies(response);
  return applyNoStoreHeaders(response);
}
