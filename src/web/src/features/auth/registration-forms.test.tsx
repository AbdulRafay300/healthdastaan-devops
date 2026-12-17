import { NextIntlClientProvider } from "next-intl";
import messages from "../../../messages/en.json";
import "@testing-library/jest-dom/vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/react";
import { describe, it, expect, vi, beforeEach } from "vitest";
import {
  AppRouterContext,
  type AppRouterInstance,
} from "next/dist/shared/lib/app-router-context.shared-runtime";
import { SignupForm } from "./SignupForm";
import { OrganizationRegistrationForm } from "@/features/org/OrganizationRegistrationForm";
import { OtpVerificationForm } from "./OtpVerificationForm";
import { authService } from "./auth-service";

const mockRouter: Partial<AppRouterInstance> = {
  push: vi.fn(),
  replace: vi.fn(),
  refresh: vi.fn(),
  prefetch: vi.fn(),
  back: vi.fn(),
  forward: vi.fn(),
};

const renderWithRouter = (ui: React.ReactElement) =>
  render(
    <AppRouterContext.Provider value={mockRouter as unknown as AppRouterInstance}>
      <NextIntlClientProvider locale="en" messages={messages}>
        {ui}
      </NextIntlClientProvider>
    </AppRouterContext.Provider>
  );

describe("Frontend Forms Data Ingress Tests", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  describe("SignupForm (Doctor Onboarding)", () => {
    it("submits practitioner registration data to authService on valid input", async () => {
      const registerSpy = vi
        .spyOn(authService, "registerPractitioner")
        .mockResolvedValueOnce({
          challengeId: "new-doc-uuid",
          retryAfterSeconds: 60,
          userId: "new-doc-uuid",
          roles: ["practitioner"],
          message:
            "Practitioner account registered successfully. Please verify your OTP.",
        });

      renderWithRouter(<SignupForm />);

      fireEvent.change(screen.getByLabelText(/^Full Name$/i), {
        target: { value: "Dr. Ayesha Malik" },
      });
      fireEvent.change(screen.getByLabelText(/Professional Email/i), {
        target: { value: "ayesha.malik@hospital.org" },
      });
      fireEvent.change(screen.getByLabelText(/Mobile Number/i), {
        target: { value: "03001234567" },
      });
      fireEvent.change(screen.getByLabelText(/Account Password/i), {
        target: { value: "SecurePass123!" },
      });
      fireEvent.change(screen.getByLabelText(/PMDC \/ License Number/i), {
        target: { value: "90142-P" },
      });
      fireEvent.click(screen.getByRole("checkbox"));

      const submitButton = screen.getByRole("button", {
        name: /Request Practitioner Access/i,
      });
      fireEvent.click(submitButton);

      await waitFor(() => {
        expect(registerSpy).toHaveBeenCalledWith(
          expect.objectContaining({
            fullName: "Dr. Ayesha Malik",
            email: "ayesha.malik@hospital.org",
            phone: "+923001234567",
            password: "SecurePass123!",
            registrationNumber: "90142-P",
            registrationAuthority: "PMDC",
            nationality_code: "PK",
          })
        );
      });

      await waitFor(() => {
        expect(
          screen.getByText(/Practitioner account registered successfully/i)
        ).toBeInTheDocument();
      });
    });
  });

  describe("OrganizationRegistrationForm (Facility Onboarding)", () => {
    it("submits facility and admin registration data on valid input", async () => {
      const registerOrgSpy = vi
        .spyOn(authService, "registerOrganization")
        .mockResolvedValueOnce({
          challengeId: "org-challenge",
          retryAfterSeconds: 60,
        });

      renderWithRouter(<OrganizationRegistrationForm />);

      fireEvent.change(screen.getByLabelText(/Facility Legal Name/i), {
        target: { value: "National Clinical Hospital" },
      });
      fireEvent.change(screen.getByLabelText(/Official Facility Email/i), {
        target: { value: "admin@nationalhospital.org" },
      });
      fireEvent.change(screen.getByLabelText(/Facility Official Phone/i), {
        target: { value: "+924235889000" },
      });
      fireEvent.change(screen.getByLabelText(/Administrator Full Name/i), {
        target: { value: "Tariq Admin" },
      });
      fireEvent.change(screen.getByLabelText(/Administrator Email/i), {
        target: { value: "superadmin@nationalhospital.org" },
      });
      fireEvent.change(screen.getByLabelText(/Administrator Mobile Number/i), {
        target: { value: "03121234567" },
      });
      fireEvent.change(screen.getByLabelText(/Administrator Password/i), {
        target: { value: "ComplexAdminPass123!" },
      });

      const submitButton = screen.getByRole("button", {
        name: /Submit Facility Registration/i,
      });
      fireEvent.click(submitButton);

      await waitFor(() => {
        expect(registerOrgSpy).toHaveBeenCalledWith(
          expect.objectContaining({
            name: "National Clinical Hospital",
            official_email: "admin@nationalhospital.org",
            phone: "+924235889000",
            admin_full_name: "Tariq Admin",
            admin_email: "superadmin@nationalhospital.org",
            admin_phone: "+923121234567",
            admin_password: "ComplexAdminPass123!",
            nationality_code: "PK",
          })
        );
      });

      await waitFor(() => {
        expect(
          screen.getByText(/Organization registered successfully/i)
        ).toBeInTheDocument();
      });
    });
  });

  describe("OtpVerificationForm", () => {
    it("submits 6-digit verification code to authService", async () => {
      const verifyOtpSpy = vi
        .spyOn(authService, "verifyOtp")
        .mockResolvedValueOnce({ application: false, organization: false });

      renderWithRouter(<OtpVerificationForm />);

      fireEvent.change(screen.getByLabelText(/Account User ID/i), {
        target: { value: "usr-8891-uuid" },
      });
      fireEvent.change(screen.getByLabelText(/6-Digit Verification Code/i), {
        target: { value: "789012" },
      });

      const verifyButton = screen.getByRole("button", {
        name: /Verify Security Code/i,
      });
      fireEvent.click(verifyButton);

      await waitFor(() => {
        expect(verifyOtpSpy).toHaveBeenCalledWith(
          "usr-8891-uuid",
          "789012",
          "verify_account",
          undefined
        );
      });

      await waitFor(() => {
        expect(screen.getByText(/Verification successful!/i)).toBeInTheDocument();
      });
    });
  });
});
