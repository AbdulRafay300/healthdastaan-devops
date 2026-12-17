import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import {
  ACCESS_TOKEN_COOKIE,
  REFRESH_TOKEN_COOKIE,
  applyNoStoreHeaders,
  clearAuthCookies,
  getBackendBaseUrl,
  refreshTokensWithBackend,
  setAuthCookies,
} from "@/lib/bff-cookies";

export async function GET(request: NextRequest) {
  let accessToken = request.cookies.get(ACCESS_TOKEN_COOKIE)?.value;
  const refreshToken = request.cookies.get(REFRESH_TOKEN_COOKIE)?.value;
  const requestId = request.headers.get("x-request-id") || crypto.randomUUID();
  const isBackgroundRequest = request.headers.get("x-background-request") === "1";
  const buildMeHeaders = (token: string): Record<string, string> => {
    const h: Record<string, string> = {
      Authorization: `Bearer ${token}`,
      Accept: "application/json",
      "X-Request-Id": requestId,
    };
    if (isBackgroundRequest) {
      h["X-Background-Request"] = "1";
    }
    return h;
  };
  const baseUrl = getBackendBaseUrl();

  let rotatedAccessToken: string | undefined;
  let rotatedTokens: { accessToken: string; refreshToken: string } | null = null;

  if (!accessToken && refreshToken) {
    const res = await refreshTokensWithBackend(refreshToken, requestId);
    if (res.ok) {
      rotatedTokens = { accessToken: res.accessToken, refreshToken: res.refreshToken };
      rotatedAccessToken = res.accessToken;
      accessToken = rotatedAccessToken;
    } else if (
      res.errorCode === "SESSION_IDLE_TIMEOUT" ||
      res.errorCode === "SESSION_EXPIRED"
    ) {
      const errRes = NextResponse.json(
        {
          statusCode: 401,
          errorCode: res.errorCode,
          message: "Session expired.",
          requestId,
        },
        { status: 401 }
      );
      clearAuthCookies(errRes);
      return applyNoStoreHeaders(errRes);
    }
  }

  if (!accessToken) {
    return applyNoStoreHeaders(
      NextResponse.json(
        { statusCode: 401, errorCode: "UNAUTHORIZED", message: "Not authenticated." },
        { status: 401 }
      )
    );
  }

  try {
    let backendRes = await fetch(`${baseUrl}/v1/auth/me`, {
      method: "GET",
      headers: buildMeHeaders(accessToken),
      cache: "no-store",
    });

    if (backendRes.status === 401 && refreshToken && !rotatedTokens) {
      const res = await refreshTokensWithBackend(refreshToken, requestId);
      if (res.ok) {
        rotatedTokens = { accessToken: res.accessToken, refreshToken: res.refreshToken };
        backendRes = await fetch(`${baseUrl}/v1/auth/me`, {
          method: "GET",
          headers: buildMeHeaders(res.accessToken),
          cache: "no-store",
        });
      }
    }

    const data = await backendRes.json().catch(() => null);
    if (!backendRes.ok || !data) {
      const errRes = NextResponse.json(
        data ?? {
          statusCode: backendRes.status,
          errorCode: "UNAUTHORIZED",
          message: "Session invalid.",
        },
        { status: backendRes.status }
      );
      if (backendRes.status === 401) {
        clearAuthCookies(errRes);
      }
      return applyNoStoreHeaders(errRes);
    }

    const response = NextResponse.json(data, { status: 200 });
    if (rotatedTokens) {
      setAuthCookies(response, rotatedTokens.accessToken, rotatedTokens.refreshToken);
    }
    return applyNoStoreHeaders(response);
  } catch {
    return applyNoStoreHeaders(
      NextResponse.json(
        {
          statusCode: 502,
          errorCode: "BACKEND_UNREACHABLE",
          message: "Unable to verify session.",
        },
        { status: 502 }
      )
    );
  }
}
