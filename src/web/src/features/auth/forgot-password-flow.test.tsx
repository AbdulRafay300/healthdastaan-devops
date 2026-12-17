import { NextIntlClientProvider } from "next-intl";
import messages from "../../../messages/en.json";
import "@testing-library/jest-dom/vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/react";
import { describe, it, expect, vi, beforeEach } from "vitest";
import {
  AppRouterContext,
  type AppRouterInstance,
} from "next/dist/shared/lib/app-router-context.shared-runtime";
import { ForgotPasswordForm } from "./ForgotPasswordForm";
import { ResetPasswordForm } from "./ResetPasswordForm";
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

describe("Streamlined Forgot & Reset Password Flow", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    if (typeof window !== "undefined") {
      window.sessionStorage.clear();
    }
  });

  it("renders Step 1 (email/phone input) initially", () => {
    renderWithRouter(<ForgotPasswordForm />);

    expect(
      screen.getByRole("heading", { name: /Forgot your password\?/i })
    ).toBeInTheDocument();
    expect(screen.getByLabelText(/Registered Email or Phone/i)).toBeInTheDocument();
    expect(
      screen.getByRole("button", { name: /Send Password Reset Code/i })
    ).toBeInTheDocument();
    expect(screen.queryByText(/Enter Reset Code Now/i)).not.toBeInTheDocument();
  });

  it("validates invalid email and phone number input", async () => {
    renderWithRouter(<ForgotPasswordForm />);

    const input = screen.getByLabelText(/Registered Email or Phone/i);
    fireEvent.change(input, { target: { value: "invalid-value" } });

    const submitBtn = screen.getByRole("button", { name: /Send Password Reset Code/i });
    fireEvent.click(submitBtn);

    await waitFor(() => {
      expect(screen.getByText(/Enter a valid email, phone or CNIC/i)).toBeInTheDocument();
    });
  });

  it("seamlessly advances to Step 2 (OTP + New Password) after requesting code without asking user to click another link", async () => {
    const forgotSpy = vi.spyOn(authService, "forgotPassword").mockResolvedValueOnce({
      message: "Security code dispatched to your registered email.",
      userId: "user-uuid-999",
    });

    renderWithRouter(<ForgotPasswordForm />);

    const input = screen.getByLabelText(/Registered Email or Phone/i);
    fireEvent.change(input, { target: { value: "doctor@hospital.pk" } });

    const submitBtn = screen.getByRole("button", { name: /Send Password Reset Code/i });
    fireEvent.click(submitBtn);

    await waitFor(() => {
      expect(forgotSpy).toHaveBeenCalledWith("doctor@hospital.pk");
    });

    // The user should NOT see "Enter Reset Code Now" button
    expect(screen.queryByText(/Enter Reset Code Now/i)).not.toBeInTheDocument();

    // Instead, the form MUST now immediately display the OTP and new password fields!
    await waitFor(() => {
      expect(
        screen.getByRole("heading", { name: /Reset Your Password/i })
      ).toBeInTheDocument();
      expect(screen.getByLabelText(/6-Digit Recovery Code/i)).toBeInTheDocument();
      expect(screen.getByLabelText(/^New Password$/i)).toBeInTheDocument();
      expect(screen.getByLabelText(/Confirm New Password/i)).toBeInTheDocument();
      expect(screen.getByText(/doctor@hospital.pk/i)).toBeInTheDocument();
    });
  });

  it("allows user to change email/phone by clicking Change in Step 2", async () => {
    vi.spyOn(authService, "forgotPassword").mockResolvedValueOnce({
      message: "Code sent",
      userId: "uuid-1",
    });

    renderWithRouter(<ForgotPasswordForm />);

    fireEvent.change(screen.getByLabelText(/Registered Email or Phone/i), {
      target: { value: "first@hospital.pk" },
    });
    fireEvent.click(screen.getByRole("button", { name: /Send Password Reset Code/i }));

    await waitFor(() => {
      expect(screen.getByText(/first@hospital.pk/i)).toBeInTheDocument();
    });

    const changeBtn = screen.getByRole("button", { name: /Change/i });
    fireEvent.click(changeBtn);

    await waitFor(() => {
      expect(
        screen.getByRole("heading", { name: /Forgot your password\?/i })
      ).toBeInTheDocument();
      expect(screen.getByLabelText(/Registered Email or Phone/i)).toBeInTheDocument();
    });
  });

  it("submits OTP and new password and completes password reset successfully", async () => {
    vi.spyOn(authService, "forgotPassword").mockResolvedValueOnce({
      message: "Code sent",
      userId: "user-abc-123",
    });

    const resetSpy = vi.spyOn(authService, "resetPassword").mockResolvedValueOnce({
      message: "Password reset successful.",
    });

    renderWithRouter(<ForgotPasswordForm />);

    // Step 1
    fireEvent.change(screen.getByLabelText(/Registered Email or Phone/i), {
      target: { value: "doc@clinic.com" },
    });
    fireEvent.click(screen.getByRole("button", { name: /Send Password Reset Code/i }));

    // Step 2
    await waitFor(() => {
      expect(screen.getByLabelText(/6-Digit Recovery Code/i)).toBeInTheDocument();
    });

    fireEvent.change(screen.getByLabelText(/6-Digit Recovery Code/i), {
      target: { value: "654321" },
    });
    fireEvent.change(screen.getByLabelText(/^New Password$/i), {
      target: { value: "NewClinicalSecret88!" },
    });
    fireEvent.change(screen.getByLabelText(/Confirm New Password/i), {
      target: { value: "NewClinicalSecret88!" },
    });

    fireEvent.click(screen.getByRole("button", { name: /Set New Password/i }));

    await waitFor(() => {
      expect(resetSpy).toHaveBeenCalledWith(
        "user-abc-123",
        "654321",
        "NewClinicalSecret88!",
        "doc@clinic.com"
      );
    });

    // Step 3: Complete state
    await waitFor(() => {
      expect(
        screen.getByRole("heading", { name: /Password Reset Complete/i })
      ).toBeInTheDocument();
      expect(
        screen.getByRole("button", { name: /Sign In with New Password/i })
      ).toBeInTheDocument();
    });
  });

  it("validates that passwords match in Step 2", async () => {
    vi.spyOn(authService, "forgotPassword").mockResolvedValueOnce({
      message: "Code sent",
    });

    renderWithRouter(<ForgotPasswordForm />);

    fireEvent.change(screen.getByLabelText(/Registered Email or Phone/i), {
      target: { value: "test@domain.com" },
    });
    fireEvent.click(screen.getByRole("button", { name: /Send Password Reset Code/i }));

    await waitFor(() => {
      expect(screen.getByLabelText(/6-Digit Recovery Code/i)).toBeInTheDocument();
    });

    fireEvent.change(screen.getByLabelText(/6-Digit Recovery Code/i), {
      target: { value: "112233" },
    });
    fireEvent.change(screen.getByLabelText(/^New Password$/i), {
      target: { value: "PasswordOne123!" },
    });
    fireEvent.change(screen.getByLabelText(/Confirm New Password/i), {
      target: { value: "DifferentPassword456!" },
    });

    fireEvent.click(screen.getByRole("button", { name: /Set New Password/i }));

    await waitFor(() => {
      expect(screen.getByText(/Passwords do not match/i)).toBeInTheDocument();
    });
  });

  it("displays a safe error when resetPassword rejects", async () => {
    vi.spyOn(authService, "forgotPassword").mockResolvedValueOnce({
      message: "Code sent",
      userId: "u-1",
    });

    vi.spyOn(authService, "resetPassword").mockRejectedValueOnce(
      new Error("Verification code is invalid or has expired.")
    );

    renderWithRouter(<ForgotPasswordForm />);

    fireEvent.change(screen.getByLabelText(/Registered Email or Phone/i), {
      target: { value: "test@domain.com" },
    });
    fireEvent.click(screen.getByRole("button", { name: /Send Password Reset Code/i }));

    await waitFor(() => {
      expect(screen.getByLabelText(/6-Digit Recovery Code/i)).toBeInTheDocument();
    });

    fireEvent.change(screen.getByLabelText(/6-Digit Recovery Code/i), {
      target: { value: "000000" },
    });
    fireEvent.change(screen.getByLabelText(/^New Password$/i), {
      target: { value: "NewSecurePassword123!" },
    });
    fireEvent.change(screen.getByLabelText(/Confirm New Password/i), {
      target: { value: "NewSecurePassword123!" },
    });

    fireEvent.click(screen.getByRole("button", { name: /Set New Password/i }));

    await waitFor(() => {
      expect(screen.getByText(/Your password could not be updated/i)).toBeInTheDocument();
    });
  });

  it("ResetPasswordForm opens directly into Step 2", () => {
    renderWithRouter(<ResetPasswordForm />);

    expect(
      screen.getByRole("heading", { name: /Reset Your Password/i })
    ).toBeInTheDocument();
    expect(screen.getByLabelText(/6-Digit Recovery Code/i)).toBeInTheDocument();
    expect(screen.getByLabelText(/^New Password$/i)).toBeInTheDocument();
    expect(screen.getByLabelText(/Confirm New Password/i)).toBeInTheDocument();
  });
});
