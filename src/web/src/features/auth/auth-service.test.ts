import { describe, it, expect, vi, beforeEach } from "vitest";
import { authService, resolveUserRoles, toUserSession } from "./auth-service";
import { apiClient } from "@/lib/api-client";
import { getAccessToken, getStoredUser } from "./session-store";

vi.mock("@/lib/api-client", () => {
  const client = vi.fn();
  (
    client as unknown as { get: unknown; post: unknown; put: unknown; delete: unknown }
  ).get = vi.fn();
  (
    client as unknown as { get: unknown; post: unknown; put: unknown; delete: unknown }
  ).post = vi.fn();
  (
    client as unknown as { get: unknown; post: unknown; put: unknown; delete: unknown }
  ).put = vi.fn();
  (
    client as unknown as { get: unknown; post: unknown; put: unknown; delete: unknown }
  ).delete = vi.fn();
  return { apiClient: client };
});

describe("Auth Service & Role Resolution", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    authService.clearPortalRole();
  });

  describe("resolveUserRoles", () => {
    it("resolves doctor role when roles contain practitioner", () => {
      expect(resolveUserRoles(["practitioner"])).toEqual(["doctor"]);
      expect(resolveUserRoles(["patient", "practitioner"])).toEqual(["doctor"]);
    });

    it("resolves org role when roles contain organization staff, admin, or owner", () => {
      expect(resolveUserRoles(["org_staff"])).toEqual(["org"]);
      expect(resolveUserRoles(["org_owner"])).toEqual(["org"]);
      expect(resolveUserRoles(["org_admin"])).toEqual(["org"]);
      expect(resolveUserRoles(["owner"], [{ id: "org-1", status: "verified" }])).toEqual([
        "org",
      ]);
      expect(resolveUserRoles(["admin"], [{ id: "org-1", status: "verified" }])).toEqual([
        "org",
      ]);
    });

    it("does not resolve org role for platform-only admin without organization membership", () => {
      expect(resolveUserRoles(["admin"], [])).toEqual([]);
      expect(resolveUserRoles(["super_admin"], [])).toEqual([]);
    });

    it("resolves org role only for verified organization memberships", () => {
      expect(resolveUserRoles([], [{ id: "org-1", status: "verified" }])).toEqual([
        "org",
      ]);
      expect(resolveUserRoles([], [{ id: "org-pending", status: "pending" }])).toEqual(
        []
      );
      expect(resolveUserRoles([], [{ id: "org-rejected", status: "rejected" }])).toEqual(
        []
      );
    });

    it("does not resolve doctor role when practitioner profile is pending approval", () => {
      expect(
        resolveUserRoles(["practitioner"], [], {
          verified: false,
          verificationStatus: "pending",
        })
      ).toEqual([]);
      expect(
        resolveUserRoles(["practitioner"], [], {
          verified: true,
          verificationStatus: "approved",
        })
      ).toEqual(["doctor"]);
    });

    it("resolves both doctor and org roles for dual-role users", () => {
      const roles = resolveUserRoles(["practitioner", "org_owner"]);
      expect(roles).toContain("doctor");
      expect(roles).toContain("org");
      expect(roles.length).toBe(2);
    });

    it("returns empty array when user only has unsupported or patient role", () => {
      expect(resolveUserRoles(["patient"])).toEqual([]);
      expect(resolveUserRoles([])).toEqual([]);
    });
  });

  describe("toUserSession", () => {
    it("creates a doctor session correctly", () => {
      const session = toUserSession({
        id: "doc-1",
        email: "doctor@shifa.pk",
        fullName: "Dr. Ali Raza",
        roles: ["practitioner"],
        status: "active",
      });

      expect(session.id).toBe("doc-1");
      expect(session.role).toBe("doctor");
      expect(session.availableRoles).toEqual(["doctor"]);
      expect(session.name).toBe("Dr. Ali Raza");
    });

    it("creates an organization session correctly", () => {
      const session = toUserSession({
        id: "admin-1",
        email: "admin@shifa.pk",
        fullName: "Admin Shifa",
        roles: ["org_owner"],
        status: "active",
        organizations: [
          {
            id: "org-uuid-1",
            name: "Shifa Hospital",
            role: "owner",
            status: "verified",
          },
        ],
      });

      expect(session.id).toBe("admin-1");
      expect(session.role).toBe("org");
      expect(session.availableRoles).toEqual(["org"]);
      expect(session.organizationId).toBe("org-uuid-1");
    });

    it("throws a descriptive error when user has no doctor or organization role", () => {
      expect(() =>
        toUserSession({
          id: "patient-1",
          email: "patient@example.com",
          roles: ["patient"],
          status: "active",
        })
      ).toThrow(
        "This account does not have an active Doctor or Organization access role."
      );
    });
  });

  describe("authService API integration", () => {
    it("logs in, saves session, and sets portal_role cookie", async () => {
      const mockLoginResponse = {
        accessToken: "access-token-123",
        refreshToken: "refresh-token-456",
        user: {
          id: "user-123",
          roles: ["practitioner"],
          email: "dr.ali@example.com",
          fullName: "Dr. Ali Raza",
          status: "active",
        },
      };

      vi.mocked(apiClient).mockResolvedValueOnce(mockLoginResponse);

      const result = await authService.login({
        email: "dr.ali@example.com",
        password: "SecurePassword123!",
      });

      expect(apiClient).toHaveBeenCalledWith("/api/auth/login", {
        method: "POST",
        body: {
          identifier: "dr.ali@example.com",
          password: "SecurePassword123!",
          platform: "web",
          portal: "doctor",
        },
      });

      expect(result.success).toBe(true);
      expect(result.user?.role).toBe("doctor");
      expect(getAccessToken()).toBeNull();
      expect(getStoredUser()?.id).toBe("user-123");
    });

    it("registers practitioner with PMDC license and PK defaults", async () => {
      const mockRegResponse = {
        userId: "new-doc-id",
        roles: ["practitioner"],
        message: "Account created successfully.",
      };

      vi.mocked(apiClient).mockResolvedValueOnce(mockRegResponse);

      const result = await authService.registerPractitioner({
        fullName: "Dr. Tariq",
        email: "tariq@hospital.pk",
        password: "Password123!",
        registrationNumber: "99881-P",
        category: "general_physician",
        nationality_code: "PK",
        registrationCountry: "PK",
        registrationAuthority: "PMDC",
        acceptedTerms: true,
      });

      expect(apiClient).toHaveBeenCalledWith(
        "/v1/auth/register/practitioner",
        expect.objectContaining({
          method: "POST",
          body: expect.objectContaining({
            registrationNumber: "99881-P",
            nationality_code: "PK",
          }),
        })
      );
      expect(result.userId).toBe("new-doc-id");
    });

    it("registers healthcare facility with hospital/clinic schema", async () => {
      const mockOrgResponse = { challengeId: "org-challenge", retryAfterSeconds: 60 };

      vi.mocked(apiClient).mockResolvedValueOnce(mockOrgResponse);

      const result = await authService.registerOrganization({
        name: "Quaid-e-Azam Hospital",
        type_code: "hospital",
        official_email: "info@qih.com.pk",
        phone: "+92518449100",
        admin_full_name: "Dr. Admin",
        admin_email: "admin@qih.com.pk",
        admin_password: "AdminPassword!2026",
        nationality_code: "PK",
      });

      expect(apiClient).toHaveBeenCalledWith(
        "/v1/organizations/register",
        expect.objectContaining({
          method: "POST",
          body: expect.objectContaining({
            type_code: "hospital",
            name: "Quaid-e-Azam Hospital",
          }),
        })
      );
      expect(result.challengeId).toBe("org-challenge");
      expect(result.retryAfterSeconds).toBe(60);
    });

    it("detects patient-only accounts on login, refuses web access, and flags isPatientOnly", async () => {
      const mockPatientLoginResponse = {
        accessToken: "patient-token",
        refreshToken: "patient-refresh",
        user: {
          id: "patient-1",
          roles: ["patient"],
          email: "patient@example.com",
          fullName: "Fatima Khan",
          status: "active",
        },
      };

      vi.mocked(apiClient).mockResolvedValueOnce(mockPatientLoginResponse);

      const result = await authService.login({
        email: "patient@example.com",
        password: "Password123!",
      });

      expect(result.success).toBe(false);
      expect(result.isPatientOnly).toBe(true);
      expect(result.error).toContain("mobile app");
      expect(getAccessToken()).toBeNull();
    });

    it("rejects login for pure platform admin accounts", async () => {
      const mockLoginResponse = {
        accessToken: "access-token-adm",
        refreshToken: "refresh-token-adm",
        user: {
          id: "adm-123",
          email: "superadmintest@healthdastaan.com",
          fullName: "Platform Admin",
          roles: ["admin"],
          status: "active" as const,
          organizations: [],
        },
      };

      vi.mocked(apiClient).mockResolvedValueOnce(mockLoginResponse);

      const result = await authService.login({
        email: "superadmintest@healthdastaan.com",
        password: "adminPassword123!",
      });

      expect(result.success).toBe(false);
      expect(result.error).toContain(
        "System administration is managed via dedicated infrastructure"
      );
      expect(getAccessToken()).toBeNull();
    });

    it("verifies 6-digit OTP code with purpose", async () => {
      vi.mocked(apiClient).mockResolvedValueOnce({
        application: true,
        organization: false,
      });

      const result = await authService.verifyOtp("user-123", "654321", "verify_account");

      expect(apiClient).toHaveBeenCalledWith("/v1/auth/verify-otp", {
        method: "POST",
        body: {
          challengeId: "user-123",
          code: "654321",
          purpose: "verify_account",
        },
      });
      expect(result.application).toBe(true);
    });

    it("sends forgot password request with identifier", async () => {
      vi.mocked(apiClient).mockResolvedValueOnce({
        message: "Password reset code dispatched",
      });

      const result = await authService.forgotPassword("dr.tariq@hospital.pk");

      expect(apiClient).toHaveBeenCalledWith("/v1/auth/forgot-password", {
        method: "POST",
        body: {
          identifier: "dr.tariq@hospital.pk",
        },
      });
      expect(result.message).toBe("Password reset code dispatched");
    });

    it("resets password with verified OTP and new password", async () => {
      vi.mocked(apiClient).mockResolvedValueOnce({
        message: "Password has been updated",
      });

      const result = await authService.resetPassword(
        "user-123",
        "123456",
        "NewSecurePassword123!"
      );

      expect(apiClient).toHaveBeenCalledWith("/v1/auth/reset-password", {
        method: "POST",
        body: {
          userId: "user-123",
          code: "123456",
          newPassword: "NewSecurePassword123!",
        },
      });
      expect(result.message).toBe("Password has been updated");
    });

    it("resets password with identifier when userId is absent", async () => {
      vi.mocked(apiClient).mockResolvedValueOnce({
        message: "Password has been updated",
      });

      const result = await authService.resetPassword(
        undefined,
        "123456",
        "NewSecurePassword123!",
        "doctor@hospital.pk"
      );

      expect(apiClient).toHaveBeenCalledWith("/v1/auth/reset-password", {
        method: "POST",
        body: {
          code: "123456",
          newPassword: "NewSecurePassword123!",
          identifier: "doctor@hospital.pk",
        },
      });
      expect(result.message).toBe("Password has been updated");
    });

    it("clears session and cookie on logout", async () => {
      vi.mocked(apiClient).mockResolvedValueOnce({ message: "Logged out successfully" });

      await authService.logout();

      expect(getAccessToken()).toBeNull();
      expect(getStoredUser()).toBeUndefined();
    });
  });
});
