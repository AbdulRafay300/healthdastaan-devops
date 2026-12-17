import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import {
  REFRESH_TOKEN_COOKIE,
  applyNoStoreHeaders,
  clearAuthCookies,
  isValidSameOrigin,
  refreshTokensWithBackend,
  setAuthCookies,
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

  const refreshToken = request.cookies.get(REFRESH_TOKEN_COOKIE)?.value;
  if (!refreshToken) {
    const res = NextResponse.json(
      { statusCode: 401, errorCode: "NO_REFRESH_TOKEN", message: "Session expired." },
      { status: 401 }
    );
    clearAuthCookies(res);
    return applyNoStoreHeaders(res);
  }

  const requestId = request.headers.get("x-request-id") || crypto.randomUUID();
  const rotated = await refreshTokensWithBackend(refreshToken, requestId);

  if (!rotated.ok) {
    const code = rotated.errorCode || "REFRESH_FAILED";
    const res = NextResponse.json(
      {
        statusCode: 401,
        errorCode: code,
        message: "Session expired.",
        requestId,
      },
      { status: 401 }
    );
    clearAuthCookies(res);
    return applyNoStoreHeaders(res);
  }

  const response = NextResponse.json({ ok: true }, { status: 200 });
  setAuthCookies(response, rotated.accessToken, rotated.refreshToken);
  return applyNoStoreHeaders(response);
}
