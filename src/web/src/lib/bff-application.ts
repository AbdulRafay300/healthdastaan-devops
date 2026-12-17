import type { NextResponse } from "next/server";

export const APPLICATION_COOKIE = "hd_application_token";

export function setApplicationCookie(response: NextResponse, token: string) {
  response.cookies.set(APPLICATION_COOKIE, token, {
    httpOnly: true,
    secure: true,
    sameSite: "strict",
    path: "/api",
    maxAge: token ? 600 : 0,
  });
}

export function wrongPortalDestination(value: unknown) {
  return value === "mobile" || value === "admin" ? value : undefined;
}
