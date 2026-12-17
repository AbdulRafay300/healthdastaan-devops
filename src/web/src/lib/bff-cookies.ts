import { setApplicationCookie } from "@/lib/bff-application";
import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";

export const ACCESS_TOKEN_COOKIE = "hd_access_token";
export const REFRESH_TOKEN_COOKIE = "hd_refresh_token";

export function getBackendBaseUrl(): string {
  const raw =
    process.env.INTERNAL_API_BASE_URL ||
    process.env.NEXT_PUBLIC_API_BASE_URL ||
    "http://127.0.0.1:3000";
  return raw.replace(/\/+$/, "").replace(/\/v1$/, "");
}

export function setAuthCookies(
  response: NextResponse,
  accessToken: string,
  refreshToken?: string
): void {
  response.cookies.set(ACCESS_TOKEN_COOKIE, accessToken, {
    httpOnly: true,
    secure: true,
    sameSite: "strict",
    path: "/",
    maxAge: 60 * 15, // 15 minutes
  });

  if (refreshToken) {
    response.cookies.set(REFRESH_TOKEN_COOKIE, refreshToken, {
      httpOnly: true,
      secure: true,
      sameSite: "strict",
      path: "/",
      maxAge: 60 * 60 * 24 * 7, // 7 days
    });
  }
}

export function clearAuthCookies(response: NextResponse): void {
  setApplicationCookie(response, "");
  const expired = {
    httpOnly: true,
    secure: true,
    sameSite: "strict" as const,
    path: "/",
    maxAge: 0,
  };
  response.cookies.set(ACCESS_TOKEN_COOKIE, "", expired);
  response.cookies.set(REFRESH_TOKEN_COOKIE, "", expired);
  response.cookies.set("portal_role", "", { path: "/", maxAge: 0 });
  response.cookies.set("hd_user_roles", "", { path: "/", maxAge: 0 });
}

export function applyNoStoreHeaders(response: NextResponse): NextResponse {
  response.headers.set("Cache-Control", "no-store, no-cache, must-revalidate, private");
  response.headers.set("Pragma", "no-cache");
  response.headers.set("Expires", "0");
  return response;
}

/**
 * Verifies same-origin CSRF protection for state-changing requests.
 */
export function isValidSameOrigin(request: NextRequest): boolean {
  const method = request.method.toUpperCase();
  if (method === "GET" || method === "HEAD" || method === "OPTIONS") {
    return true;
  }

  // A standalone server behind the local gateway may see its internal port.
  const expectedOrigin = process.env.WEB_PUBLIC_ORIGIN || request.nextUrl.origin;
  const origin = request.headers.get("origin");
  if (origin) {
    return origin === expectedOrigin;
  }

  const referer = request.headers.get("referer");
  if (referer) {
    try {
      return new URL(referer).origin === expectedOrigin;
    } catch {
      return false;
    }
  }

  // Same-origin fetch without Origin header is allowed only in non-browser/test callers
  // when Sec-Fetch-Site is absent or same-origin.
  const secFetchSite = request.headers.get("sec-fetch-site");
  if (secFetchSite && secFetchSite !== "same-origin" && secFetchSite !== "none") {
    return false;
  }

  return true;
}

export type RefreshBackendResult =
  | { ok: true; accessToken: string; refreshToken: string }
  | { ok: false; errorCode?: string };

export async function refreshTokensWithBackend(
  refreshToken: string,
  requestId: string
): Promise<RefreshBackendResult> {
  const baseUrl = getBackendBaseUrl();
  try {
    const res = await fetch(`${baseUrl}/v1/auth/refresh`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
        "X-Request-Id": requestId,
        "X-Background-Request": "1",
      },
      body: JSON.stringify({ refreshToken }),
      cache: "no-store",
      redirect: "error",
    });

    const data = (await res.json().catch(() => null)) as {
      accessToken?: string;
      refreshToken?: string;
      errorCode?: string;
    } | null;

    if (!res.ok) {
      return {
        ok: false,
        errorCode: typeof data?.errorCode === "string" ? data.errorCode : undefined,
      };
    }
    if (!data?.accessToken || !data?.refreshToken) {
      return { ok: false, errorCode: "REFRESH_FAILED" };
    }
    return {
      ok: true,
      accessToken: data.accessToken,
      refreshToken: data.refreshToken,
    };
  } catch {
    return { ok: false };
  }
}
