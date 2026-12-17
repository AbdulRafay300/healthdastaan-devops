export function getProfileCompletionRedirect(
  pathname: string,
  doctorProfileStatus?: string,
  orgProfileStatus?: string
): string | null {
  const isDoctorCompletePage =
    pathname === "/doctor/profile/complete" ||
    pathname.startsWith("/doctor/profile/complete/") ||
    pathname === "/doctor/settings" ||
    pathname.startsWith("/doctor/settings/");
  if (
    (pathname === "/doctor" || pathname.startsWith("/doctor/")) &&
    !isDoctorCompletePage &&
    doctorProfileStatus === "incomplete"
  ) {
    return "/doctor/profile/complete";
  }

  const isOrgCompletePage =
    pathname === "/org/profile/complete" ||
    pathname.startsWith("/org/profile/complete/") ||
    pathname === "/org/settings" ||
    pathname.startsWith("/org/settings/");
  if (
    (pathname === "/org" || pathname.startsWith("/org/")) &&
    !isOrgCompletePage &&
    orgProfileStatus === "incomplete"
  ) {
    return "/org/profile/complete";
  }

  return null;
}
