import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { UserRole } from "@/types";
import { verifyServerAccessToken } from "@/lib/jwt-auth";

export interface CookieReader {
  get: (name: string) => { value: string } | undefined;
}

/**
 * Server-side layout guard enforcing Zero-Client-Trust.
 *
 * Verifies the backend access token (`hd_access_token`) cryptographically and
 * against live backend session state (`/v1/auth/me`) so pending, rejected, or
 * suspended users cannot enter clinical or organization workspaces.
 */
export { getProfileCompletionRedirect } from "./profile-guard";

export async function assertPortalRole(
  requiredRole: UserRole,
  cookieStoreOverride?: CookieReader
): Promise<void> {
  const cookieStore = cookieStoreOverride ?? (await cookies());
  const token = cookieStore.get("hd_access_token")?.value;

  if (!token) {
    redirect("/login");
  }

  const verification = await verifyServerAccessToken(token);

  if (!verification.isValid || verification.isExpired) {
    redirect("/login");
  }

  if (!verification.verifiedRoles.includes(requiredRole)) {
    if (
      requiredRole === "doctor" &&
      (verification.practitionerStatus === "pending" ||
        verification.practitionerStatus === "rejected")
    ) {
      redirect(
        `/unauthorized?required=doctor&reason=PRACTITIONER_NOT_APPROVED&status=${encodeURIComponent(
          verification.practitionerStatus
        )}`
      );
    }
    const currentActive = verification.verifiedRoles[0] || "unauthorized";
    redirect(
      `/unauthorized?required=${encodeURIComponent(requiredRole)}&current=${encodeURIComponent(
        currentActive
      )}`
    );
  }
}
