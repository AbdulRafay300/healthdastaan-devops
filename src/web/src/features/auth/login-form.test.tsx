import "@testing-library/jest-dom/vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/react";
import { describe, it, expect, vi, beforeEach } from "vitest";
import { NextIntlClientProvider } from "next-intl";
import {
  AppRouterContext,
  type AppRouterInstance,
} from "next/dist/shared/lib/app-router-context.shared-runtime";
import { AlertProvider } from "@/components/ui/alert-system";
import messages from "../../../messages/en.json";
import { LoginForm } from "./LoginForm";
import { authService } from "./auth-service";
import type { UserRole } from "@/types";

const mockRouter = {
  push: vi.fn(),
  replace: vi.fn(),
  refresh: vi.fn(),
  prefetch: vi.fn(),
  back: vi.fn(),
  forward: vi.fn(),
};

const renderLoginForm = () =>
  render(
    <AppRouterContext.Provider value={mockRouter as unknown as AppRouterInstance}>
      <NextIntlClientProvider locale="en" messages={messages}>
        <AlertProvider>
          <LoginForm />
        </AlertProvider>
      </NextIntlClientProvider>
    </AppRouterContext.Provider>
  );

describe("LoginForm Validation", () => {
  beforeEach(() => {
    authService.clearPortalRole();
    vi.clearAllMocks();
  });
  it("renders the login form fields and submit button", () => {
    renderLoginForm();

    expect(screen.getByLabelText(/Email or phone/i)).toBeInTheDocument();
    expect(screen.getByLabelText(/Password/i)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: /^Sign In$/i })).toBeInTheDocument();
  });

  it("displays validation errors when submitting empty fields", async () => {
    renderLoginForm();

    const submitBtn = screen.getByRole("button", { name: /^Sign In$/i });
    fireEvent.click(submitBtn);

    await waitFor(() => {
      expect(
        screen.getByText(/Please enter your email, phone number, or CNIC/i)
      ).toBeInTheDocument();
      expect(
        screen.getByText(/Password must be at least 8 characters long/i)
      ).toBeInTheDocument();
    });
  });

  it("accepts a professional phone or email identifier", async () => {
    renderLoginForm();

    const emailInput = screen.getByLabelText(/Email or phone/i);
    const passwordInput = screen.getByLabelText(/Password/i);
    const submitBtn = screen.getByRole("button", { name: /^Sign In$/i });

    fireEvent.change(emailInput, { target: { value: "+923001234567" } });
    fireEvent.change(passwordInput, { target: { value: "secret123" } });
    fireEvent.click(submitBtn);

    await waitFor(() => {
      expect(screen.queryByText(/email or phone number/i)).not.toBeInTheDocument();
    });
  });

  it("validates short password less than 8 characters", async () => {
    renderLoginForm();

    const emailInput = screen.getByLabelText(/Email or phone/i);
    const passwordInput = screen.getByLabelText(/Password/i);
    const submitBtn = screen.getByRole("button", { name: /^Sign In$/i });

    fireEvent.change(emailInput, { target: { value: "doctor@healthdastaan.com" } });
    fireEvent.change(passwordInput, { target: { value: "123" } });
    fireEvent.click(submitBtn);

    await waitFor(() => {
      expect(
        screen.getByText(/Password must be at least 8 characters long/i)
      ).toBeInTheDocument();
    });
  });

  it("submits the form successfully when inputs are valid", async () => {
    const loginSpy = vi.spyOn(authService, "login");

    renderLoginForm();

    const emailInput = screen.getByLabelText(/Email or phone/i);
    const passwordInput = screen.getByLabelText(/Password/i);
    const submitBtn = screen.getByRole("button", { name: /^Sign In$/i });

    fireEvent.change(emailInput, { target: { value: "doctor@healthdastaan.com" } });
    fireEvent.change(passwordInput, { target: { value: "password123" } });
    fireEvent.click(submitBtn);

    await waitFor(() => {
      expect(loginSpy).toHaveBeenCalledWith(
        {
          email: "doctor@healthdastaan.com",
          password: "password123",
        },
        "doctor"
      );
    });
  });

  it("displays patient mobile app prompt when a patient-only account logs in", async () => {
    vi.spyOn(authService, "login").mockResolvedValueOnce({
      success: false,
      isPatientOnly: true,
      error: "Patient accounts access their health records via our mobile app.",
    });

    renderLoginForm();

    const emailInput = screen.getByLabelText(/Email or phone/i);
    const passwordInput = screen.getByLabelText(/Password/i);
    const submitBtn = screen.getByRole("button", { name: /^Sign In$/i });

    fireEvent.change(emailInput, { target: { value: "patient@example.com" } });
    fireEvent.change(passwordInput, { target: { value: "password123" } });
    fireEvent.click(submitBtn);

    await waitFor(() => {
      expect(screen.getByText(/Patient Account Detected/i)).toBeInTheDocument();
      expect(screen.getByText(/Download the Mobile App/i)).toBeInTheDocument();
    });
  });

  it("hides the sign-in form when already logged in and displays dashboard and signout buttons", async () => {
    vi.spyOn(authService, "getPortalRole").mockReturnValue("doctor");
    vi.spyOn(authService, "getStoredUser").mockReturnValue({
      id: "usr_doc1",
      email: "dr.sarah@healthdastaan.com",
      fullName: "Dr. Sarah Khan",
      roles: ["practitioner"],
      status: "active",
    });

    renderLoginForm();

    await waitFor(() => {
      expect(screen.getByText(/Already Signed In/i)).toBeInTheDocument();
      expect(screen.getByText(/Dr\. Sarah Khan/i)).toBeInTheDocument();
      expect(
        screen.getByRole("button", { name: /Go to Doctor Dashboard/i })
      ).toBeInTheDocument();
      expect(
        screen.getByRole("button", { name: /Sign Out \/ Switch Account/i })
      ).toBeInTheDocument();
      expect(screen.queryByLabelText(/Password/i)).not.toBeInTheDocument();
      expect(
        screen.queryByRole("button", { name: /^Sign In$/i })
      ).not.toBeInTheDocument();
    });
  });

  it("allows signing out from the already logged in state to reveal the sign-in form again", async () => {
    let mockRole: UserRole | null = "doctor";
    vi.spyOn(authService, "getPortalRole").mockImplementation(() => mockRole);
    const logoutSpy = vi.spyOn(authService, "logout").mockImplementation(async () => {
      mockRole = null;
      window.dispatchEvent(new Event("healthdastaan-auth-changed"));
    });

    renderLoginForm();

    await waitFor(() => {
      expect(screen.getByText(/Already Signed In/i)).toBeInTheDocument();
    });

    const signOutBtn = screen.getByRole("button", {
      name: /Sign Out \/ Switch Account/i,
    });
    fireEvent.click(signOutBtn);

    await waitFor(() => {
      expect(screen.getByText(/Confirm Sign Out/i)).toBeInTheDocument();
    });

    const confirmSignOutBtn = screen.getByRole("button", {
      name: /Yes, Sign Out/i,
    });
    fireEvent.click(confirmSignOutBtn);

    await waitFor(() => {
      expect(logoutSpy).toHaveBeenCalled();
      expect(screen.getByLabelText(/Email or phone/i)).toBeInTheDocument();
      expect(screen.getByLabelText(/Password/i)).toBeInTheDocument();
    });
  });

  it("activates rate limit cooldown when backend returns 429 too many requests", async () => {
    vi.spyOn(authService, "login").mockRejectedValueOnce({
      statusCode: 429,
      errorCode: "TOO_MANY_REQUESTS",
      message: "Too many requests. Please try again later.",
    });

    renderLoginForm();

    const emailInput = screen.getByLabelText(/Email or phone/i);
    const passwordInput = screen.getByLabelText(/Password/i);
    const submitBtn = screen.getByRole("button", { name: /^Sign In$/i });

    fireEvent.change(emailInput, { target: { value: "dr.sarah@clinic.pk" } });
    fireEvent.change(passwordInput, { target: { value: "SecretPass123!" } });
    fireEvent.click(submitBtn);

    await waitFor(() => {
      expect(
        screen.getAllByText("Sign-in could not be completed.")[0]
      ).toBeInTheDocument();
      expect(screen.getByRole("button", { name: /Locked/i })).toBeDisabled();
    });
  });
});
