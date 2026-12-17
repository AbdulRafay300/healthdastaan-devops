import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import { verifyServerAccessToken, type TokenVerificationResult } from "@/lib/jwt-auth";
import { getProfileCompletionRedirect } from "@/lib/profile-guard";
import { applyNoStoreHeaders } from "@/lib/bff-cookies";

function withNoStore(pathname: string, response: NextResponse): NextResponse {
  if (
    pathname === "/doctor" ||
    pathname.startsWith("/doctor/") ||
    pathname === "/org" ||
    pathname.startsWith("/org/") ||
    pathname === "/sessions" ||
    pathname.startsWith("/sessions/") ||
    pathname === "/application" ||
    pathname.startsWith("/application/")
  ) {
    return applyNoStoreHeaders(response);
  }
  return response;
}

/**
 * Middleware enforcing Zero-Client-Trust across all routes.
 *
 * Verifies backend JWT tokens (`hd_access_token`) and live backend approval
 * status via `/v1/auth/me` before granting access to `/doctor` or `/org`.
 * Never trusts client-mutable cookies (`portal_role`, `hd_user_roles`).
 */
export async function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;
  const token = request.cookies.get("hd_access_token")?.value;

  const isProtectedPortal =
    pathname === "/doctor" ||
    pathname.startsWith("/doctor/") ||
    pathname === "/org" ||
    pathname.startsWith("/org/") ||
    pathname === "/sessions" ||
    pathname.startsWith("/sessions/") ||
    pathname === "/admin" ||
    pathname.startsWith("/admin/");

  const isGuestAuthRoute =
    pathname === "/login" ||
    pathname === "/signup" ||
    pathname === "/doctor/signup" ||
    pathname === "/org/signup" ||
    pathname === "/organization/register" ||
    pathname === "/forgot-password" ||
    pathname === "/reset-password";

  const isSwitchingAccount = request.nextUrl.searchParams.get("switch") === "true";
  const isIdleSignOut = request.nextUrl.searchParams.get("reason") === "idle";

  // Keep onboarding URLs aligned with the workspace that owns each account type
  if (isGuestAuthRoute && (isSwitchingAccount || isIdleSignOut)) {
    const response = NextResponse.next();
    response.cookies.delete("portal_role");
    response.cookies.delete("hd_access_token");
    response.cookies.delete("hd_refresh_token");
    response.cookies.delete("hd_user_roles");
    return response;
  }

  // Verify token only on protected or guest-redirect routes to avoid needless auth calls
  const auth: TokenVerificationResult =
    (isProtectedPortal || isGuestAuthRoute) && token
      ? await verifyServerAccessToken(token)
      : {
          isValid: false,
          isExpired: false,
          verifiedRoles: [],
          practitionerStatus: undefined,
        };

  // Block platform-administration portal on web client (managed via dedicated admin app)
  if (pathname === "/admin" || pathname.startsWith("/admin/")) {
    const unauthorizedUrl = new URL("/unauthorized", request.url);
    unauthorizedUrl.searchParams.set("required", "doctor");
    unauthorizedUrl.searchParams.set(
      "current",
      auth.verifiedRoles[0] || "unauthenticated"
    );
    return NextResponse.redirect(unauthorizedUrl);
  }

  if (
    isGuestAuthRoute &&
    !isSwitchingAccount &&
    !isIdleSignOut &&
    auth.isValid &&
    !auth.isExpired
  ) {
    if (auth.verifiedRoles.includes("doctor")) {
      return NextResponse.redirect(new URL("/doctor", request.url));
    }
    if (auth.verifiedRoles.includes("org")) {
      return NextResponse.redirect(new URL("/org", request.url));
    }
  }

  if (pathname === "/doctor/signup") {
    return NextResponse.rewrite(new URL("/signup", request.url));
  }
  if (pathname === "/org/signup") {
    return NextResponse.rewrite(new URL("/organization/register", request.url));
  }

  if (pathname === "/doctor" || pathname.startsWith("/doctor/")) {
    if (!auth.isValid || auth.isExpired) {
      const loginUrl = new URL("/login", request.url);
      const response = NextResponse.redirect(loginUrl);
      if (token) {
        response.cookies.delete("hd_access_token");
        response.cookies.delete("portal_role");
        response.cookies.delete("hd_user_roles");
      }
      return response;
    }

    if (!auth.verifiedRoles.includes("doctor")) {
      const unauthorizedUrl = new URL("/unauthorized", request.url);
      unauthorizedUrl.searchParams.set("required", "doctor");
      if (
        auth.practitionerStatus === "pending" ||
        auth.practitionerStatus === "rejected"
      ) {
        unauthorizedUrl.searchParams.set("reason", "PRACTITIONER_NOT_APPROVED");
        unauthorizedUrl.searchParams.set("status", auth.practitionerStatus);
      }
      unauthorizedUrl.searchParams.set(
        "current",
        auth.verifiedRoles[0] || "unauthorized"
      );
      return withNoStore(pathname, NextResponse.redirect(unauthorizedUrl));
    }

    const profileRedirect = getProfileCompletionRedirect(
      pathname,
      auth.doctorProfileStatus,
      auth.orgProfileStatus
    );
    if (profileRedirect) {
      return withNoStore(
        pathname,
        NextResponse.redirect(new URL(profileRedirect, request.url))
      );
    }
  }

  if (pathname === "/org" || pathname.startsWith("/org/")) {
    if (!auth.isValid || auth.isExpired) {
      const loginUrl = new URL("/login?portal=org", request.url);
      const response = NextResponse.redirect(loginUrl);
      if (token) {
        response.cookies.delete("hd_access_token");
        response.cookies.delete("portal_role");
        response.cookies.delete("hd_user_roles");
      }
      return response;
    }

    if (!auth.verifiedRoles.includes("org")) {
      const unauthorizedUrl = new URL("/unauthorized", request.url);
      unauthorizedUrl.searchParams.set("required", "org");
      unauthorizedUrl.searchParams.set(
        "current",
        auth.verifiedRoles[0] || "unauthorized"
      );
      return withNoStore(pathname, NextResponse.redirect(unauthorizedUrl));
    }

    const profileRedirect = getProfileCompletionRedirect(
      pathname,
      auth.doctorProfileStatus,
      auth.orgProfileStatus
    );
    if (profileRedirect) {
      return withNoStore(
        pathname,
        NextResponse.redirect(new URL(profileRedirect, request.url))
      );
    }
  }

  if (pathname === "/sessions" || pathname.startsWith("/sessions/")) {
    if (!auth.isValid || auth.isExpired || auth.verifiedRoles.length === 0) {
      return withNoStore(pathname, NextResponse.redirect(new URL("/login", request.url)));
    }
  }

  return withNoStore(pathname, NextResponse.next());
}

export const config = {
  matcher: [
    "/doctor",
    "/doctor/:path*",
    "/org",
    "/org/:path*",
    "/sessions",
    "/sessions/:path*",
    "/application",
    "/application/:path*",
    "/admin",
    "/admin/:path*",
    "/login",
    "/signup",
    "/doctor/signup",
    "/org/signup",
    "/organization/register",
    "/forgot-password",
    "/reset-password",
  ],
};
