import { apiClient } from "@/lib/api-client";
import { UserRole, UserSession } from "@/types";
import {
  clearSession,
  getStoredUser,
  hydrateSession,
  notifyAuthChange,
  saveSession,
  subscribeAuth,
  StoredUser,
} from "./session-store";
import type {
  LoginRequestDto,
  LoginResponseDto,
  PractitionerRegisterRequestDto,
  PractitionerRegisterResponseDto,
  OrganizationRegisterRequestDto,
  OrganizationRegisterResponseDto,
  VerifyOtpRequestDto,
  VerifyOtpResponseDto,
  ForgotPasswordRequestDto,
  ForgotPasswordResponseDto,
  ResetPasswordRequestDto,
  ResetPasswordResponseDto,
  LogoutResponseDto,
  OtpChannel,
  StartContactVerificationDto,
  ConfirmContactVerificationDto,
  ContactVerificationResponseDto,
  SessionStatusDto,
  ActiveSessionInfoDto,
  SessionRevocationDto,
} from "./auth-contracts";
import { LoginFormData } from "./login-schema";

export { subscribeAuth, notifyAuthChange };
export type {
  PractitionerRegisterRequestDto as PractitionerRegistration,
  OrganizationRegisterRequestDto as OrganizationRegistration,
};

export type AuthResponse = LoginResponseDto;

export interface LoginResult {
  success: boolean;
  user?: UserSession;
  isPatientOnly?: boolean;
  error?: string;
}

export function resolveUserRoles(
  roles: string[] = [],
  organizations: Array<{ id?: string; name?: string; status?: string }> = [],
  practitioner?: { verified?: boolean; verificationStatus?: string } | null
): UserRole[] {
  const result: UserRole[] = [];
  const rolesSet = new Set(roles.map((r) => r.toLowerCase()));

  // Doctor check: requires backend practitioner/doctor role AND (when supplied) approved practitioner status
  const practitionerApproved =
    !practitioner || practitioner.verificationStatus === "approved";
  if ((rolesSet.has("practitioner") || rolesSet.has("doctor")) && practitionerApproved) {
    result.push("doctor");
  }

  // Organization check: when organizations[] is supplied, require at least one verified org;
  // otherwise fall back to backend-issued org role.
  const hasOrgsArray = organizations.length > 0;
  const hasVerifiedOrg = organizations.some((o) => o?.status === "verified");
  const hasOrgRole = hasOrgsArray
    ? hasVerifiedOrg
    : rolesSet.has("org_staff") ||
      rolesSet.has("org_owner") ||
      rolesSet.has("org_admin") ||
      rolesSet.has("organization");

  if (hasOrgRole && !result.includes("org")) {
    result.push("org");
  }

  return result;
}

export function toUserSession(user: StoredUser): UserSession {
  const availableRoles = resolveUserRoles(
    user.roles,
    user.organizations ?? [],
    user.practitioner
  );

  if (availableRoles.length === 0) {
    throw new Error(
      "This account does not have an active Doctor or Organization access role."
    );
  }

  // Default to doctor if available, otherwise org
  const primaryRole: UserRole = availableRoles.includes("doctor") ? "doctor" : "org";

  const verifiedOrgs = (user.organizations ?? []).filter((o) => o.status === "verified");
  const primaryOrgId =
    user.organizationId ?? verifiedOrgs[0]?.id ?? user.organizations?.[0]?.id;

  return {
    id: user.id,
    email: user.email ?? "",
    name: user.fullName ?? user.email ?? "HealthDastaan User",
    role: primaryRole,
    roles: user.roles,
    availableRoles,
    organizationId: primaryOrgId,
  };
}

export const authService = {
  async login(
    credentials: LoginFormData,
    portal: "doctor" | "org" = "doctor"
  ): Promise<LoginResult> {
    const payload: LoginRequestDto = {
      identifier: credentials.email.trim(),
      password: credentials.password,
      platform: "web",
      portal,
    };

    const response = await apiClient<{ user: StoredUser }>("/api/auth/login", {
      method: "POST",
      body: payload,
    });

    if (!response?.user) {
      return {
        success: false,
        error: "Invalid login response from server.",
      };
    }

    const userRoles = response.user.roles || [];
    const availableRoles = resolveUserRoles(
      userRoles,
      response.user.organizations ?? [],
      response.user.practitioner
    );

    // Check why user lacks web portal roles
    if (availableRoles.length === 0) {
      clearSession();
      authService.clearPortalRole();

      if (response.user.practitioner) {
        if (response.user.practitioner.verificationStatus === "rejected") {
          return {
            success: false,
            error:
              "Your practitioner application was rejected by an administrator. Please contact support for details.",
          };
        }
        return {
          success: false,
          error:
            "Your practitioner credentials are still pending administrator verification and approval.",
        };
      }

      const orgs = response.user.organizations ?? [];
      if (orgs.length > 0 && !orgs.some((o) => o.status === "verified")) {
        const hasPendingOrg = orgs.some((o) => o.status === "pending");
        return {
          success: false,
          error: hasPendingOrg
            ? "Your healthcare organization is pending administrator verification and approval."
            : "Your healthcare organization access has been suspended or rejected by an administrator.",
        };
      }

      const rolesLower = userRoles.map((r) => r.toLowerCase());
      const isPatient = rolesLower.includes("patient");
      if (isPatient) {
        return {
          success: false,
          isPatientOnly: true,
          error:
            "Patient accounts access their health records and mental health tools via our mobile app. The web portal is reserved exclusively for Doctors, Specialists, and Healthcare Facilities.",
        };
      }

      const isAdmin =
        rolesLower.includes("admin") ||
        rolesLower.includes("super_admin") ||
        rolesLower.includes("superadmin");
      if (isAdmin) {
        return {
          success: false,
          error:
            "System administration is managed via dedicated infrastructure. HealthDastaan Web is reserved exclusively for Doctors and Healthcare Facilities.",
        };
      }

      return {
        success: false,
        error:
          "This account does not have an active Doctor or Organization access role on HealthDastaan Web.",
      };
    }

    saveSession({ user: response.user });
    const session = toUserSession(response.user);
    if (session.availableRoles?.includes(portal)) session.role = portal;

    return { success: true, user: session };
  },

  async registerPractitioner(data: PractitionerRegisterRequestDto) {
    return apiClient<PractitionerRegisterResponseDto>("/v1/auth/register/practitioner", {
      method: "POST",
      body: data,
    });
  },

  async registerOrganization(data: OrganizationRegisterRequestDto) {
    return apiClient<OrganizationRegisterResponseDto>("/v1/organizations/register", {
      method: "POST",
      body: data,
    });
  },

  async verifyOtp(
    userId: string,
    code: string,
    purpose: "verify_account" | "reset_password",
    channel?: OtpChannel
  ) {
    const payload: VerifyOtpRequestDto = {
      challengeId: userId.trim(),
      code: code.trim(),
      purpose,
      ...(channel ? { channel } : {}),
    };
    return apiClient<VerifyOtpResponseDto>("/v1/auth/verify-otp", {
      method: "POST",
      body: payload,
    });
  },

  async resendOtp(
    identifier: string,
    channel: OtpChannel,
    purpose: "verify_account" | "reset_password" = "verify_account"
  ) {
    return apiClient<{
      message?: string;
      retryAfterSeconds?: number;
      unverifiedChannels?: OtpChannel[];
    }>("/v1/auth/resend-otp", {
      method: "POST",
      body: { identifier: identifier.trim(), channel, purpose },
    });
  },

  async startContactVerification(payload: StartContactVerificationDto) {
    return apiClient<ContactVerificationResponseDto>("/v1/auth/me/verify/start", {
      method: "POST",
      body: payload,
    });
  },

  async confirmContactVerification(payload: ConfirmContactVerificationDto) {
    return apiClient<ContactVerificationResponseDto>("/v1/auth/me/verify/confirm", {
      method: "POST",
      body: payload,
    });
  },

  async getSessionStatus(background = true) {
    return apiClient<SessionStatusDto>("/v1/auth/session", {
      method: "GET",
      background,
      timeoutMs: 10_000,
    });
  },

  async listSessions() {
    return apiClient<ActiveSessionInfoDto[]>("/v1/auth/sessions", {
      method: "GET",
    });
  },

  async revokeSession(id: string) {
    return apiClient<SessionRevocationDto>(
      `/v1/auth/sessions/${encodeURIComponent(id)}`,
      {
        method: "DELETE",
      }
    );
  },

  async signOutOtherSessions() {
    return apiClient<SessionRevocationDto>("/v1/auth/sessions/sign-out-others", {
      method: "POST",
    });
  },

  async forgotPassword(identifier: string) {
    const payload: ForgotPasswordRequestDto = {
      identifier: identifier.trim(),
    };
    return apiClient<ForgotPasswordResponseDto>("/v1/auth/forgot-password", {
      method: "POST",
      body: payload,
    });
  },

  async resetPassword(
    userId?: string,
    code: string = "",
    newPassword: string = "",
    identifier?: string
  ) {
    const payload: ResetPasswordRequestDto = {
      code: code.trim(),
      newPassword,
    };

    if (userId && userId.trim() && userId !== "00000000-0000-0000-0000-000000000000") {
      payload.userId = userId.trim();
    }

    if (identifier && identifier.trim()) {
      payload.identifier = identifier.trim();
    }

    return apiClient<ResetPasswordResponseDto>("/v1/auth/reset-password", {
      method: "POST",
      body: payload,
    });
  },

  async me(): Promise<StoredUser> {
    const user = await apiClient<StoredUser>("/api/auth/me");
    saveSession({ user });
    return user;
  },

  async hydrate(): Promise<StoredUser | null> {
    return hydrateSession();
  },

  async logout(): Promise<void> {
    await apiClient<LogoutResponseDto>("/api/auth/logout", {
      method: "POST",
    }).catch(() => undefined);
    clearSession();
  },

  getStoredUser(): StoredUser | undefined {
    return getStoredUser();
  },

  getPortalRole(): UserRole | null {
    const user = getStoredUser();
    if (!user) return null;
    const roles = resolveUserRoles(
      user.roles,
      user.organizations ?? [],
      user.practitioner
    );
    return roles[0] ?? null;
  },

  isAuthenticated(): boolean {
    return Boolean(authService.getPortalRole());
  },

  setPortalRole(): void {
    // Role selection is derived from server-verified /api/auth/me session
    notifyAuthChange();
  },

  clearPortalRole(): void {
    clearSession();
  },

  switchPortalRole(role: UserRole, navigate?: (path: string) => void): void {
    if (navigate) {
      navigate(`/${role}`);
    }
  },
};
