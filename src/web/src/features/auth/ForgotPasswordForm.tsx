"use client";
import { FormField, OtpInput, PasswordField } from "@/components/ui/auth-fields";
import { Input } from "@/components/ui/input";

import { maskContactNumber } from "@/lib/display-formats";
import { PageHeader } from "@/components/ui/states";
import { Button } from "@/components/ui/button";

import { useLocale, useTranslations } from "next-intl";

import { loginIdentifier, otpCode, strongPassword } from "./field-rules";

import { useEffect, useState, useTransition } from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { ArrowLeft, ArrowRight, CheckCircle2, Lock, Mail, RefreshCw } from "lucide-react";
import { z } from "zod";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { BrandLogo } from "@/components/ui/brand-emblem";
import { useAlert } from "@/components/ui/alert-system";
import { authService } from "./auth-service";
import {
  ApiError,
  getErrorReferenceLabel,
  getUserFacingErrorMessage,
} from "@/lib/api-client";

const currentEpochMs = () => Date.now();

const requestSchema = z.object({ identifier: loginIdentifier });

const resetSchema = z
  .object({
    code: otpCode,
    newPassword: strongPassword,
    confirmPassword: z.string().min(8, "Confirm your new password"),
  })
  .refine((data) => data.newPassword === data.confirmPassword, {
    message: "Passwords do not match",
    path: ["confirmPassword"],
  });

type RequestFormData = z.infer<typeof requestSchema>;
type ResetFormData = z.infer<typeof resetSchema>;

export interface ForgotPasswordFormProps {
  initialStep?: "request" | "reset";
  initialIdentifier?: string;
  initialUserId?: string;
}

export function ForgotPasswordForm({
  initialStep = "request",
  initialIdentifier = "",
  initialUserId = "",
}: ForgotPasswordFormProps) {
  const copy = useTranslations("authCopy");
  const locale = useLocale();
  const router = useRouter();
  const searchParams = useSearchParams();
  const alert = useAlert();
  const [isResending, startResendTransition] = useTransition();

  const queryIdentifier = searchParams?.get("identifier") || "";
  const queryUserId = searchParams?.get("userId") || "";

  const [step, setStep] = useState<"request" | "reset" | "complete">(() => {
    if (initialStep === "reset") return "reset";
    if (queryIdentifier || queryUserId) return "reset";
    return "request";
  });

  const [identifier, setIdentifier] = useState<string>(() => {
    if (initialIdentifier) return initialIdentifier;
    if (queryIdentifier) return queryIdentifier;
    if (typeof window !== "undefined") {
      return window.sessionStorage.getItem("hd_password_reset_identifier") || "";
    }
    return "";
  });

  const [userId, setUserId] = useState<string>(() => {
    if (initialUserId) return initialUserId;
    if (queryUserId) return queryUserId;
    if (typeof window !== "undefined") {
      return window.sessionStorage.getItem("hd_password_reset_userId") || "";
    }
    return "";
  });

  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);
  const [resendUntil, setResendUntil] = useState<number>(0);
  const [now, setNow] = useState<number>(0);

  useEffect(() => {
    const id = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(id);
  }, []);

  // Form 1: Request Code
  const requestForm = useForm<RequestFormData>({
    mode: "onBlur",
    resolver: zodResolver(requestSchema),
    defaultValues: {
      identifier: identifier || "",
    },
  });

  // Form 2: OTP + New Password
  const resetForm = useForm<ResetFormData>({
    mode: "onBlur",
    resolver: zodResolver(resetSchema),
    defaultValues: {
      code: "",
      newPassword: "",
      confirmPassword: "",
    },
  });

  // Action: Step 1 Submit (Dispatch Code)
  const onRequestSubmit = async (data: RequestFormData) => {
    setError(null);
    setErrorRef(null);
    try {
      const response = await authService.forgotPassword(data.identifier);
      setIdentifier(data.identifier);
      if (response.userId) {
        setUserId(response.userId);
      }
      setResendUntil(currentEpochMs() + 60_000);

      if (typeof window !== "undefined") {
        window.sessionStorage.setItem("hd_password_reset_identifier", data.identifier);
        if (response.userId) {
          window.sessionStorage.setItem("hd_password_reset_userId", response.userId);
        }
      }

      alert.success(copy("recoverySent"), copy("recoverySentDetail"));

      // Seamlessly transition to Step 2 (OTP & New Password)
      setStep("reset");
    } catch (requestError) {
      const errorMsg = getUserFacingErrorMessage(
        requestError,
        copy("recoveryFailedDetail")
      );
      setError(errorMsg);
      setErrorRef(getErrorReferenceLabel(requestError));
      alert.error(copy("recoveryFailed"), errorMsg);
    }
  };

  // Action: Resend OTP Code
  const handleResendCode = () => {
    if (!identifier) {
      setStep("request");
      return;
    }
    if (resendUntil > Date.now()) return;

    startResendTransition(async () => {
      setError(null);
      setErrorRef(null);
      try {
        const response = await authService.forgotPassword(identifier);
        if (response.userId) {
          setUserId(response.userId);
        }
        setResendUntil(Date.now() + 60_000);
        alert.info(copy("resent"), copy("resentDetail"));
      } catch (err) {
        if (err instanceof ApiError && err.retryAfterSeconds) {
          setResendUntil(Date.now() + err.retryAfterSeconds * 1000);
        }
        const msg = getUserFacingErrorMessage(err, copy("resendFailedDetail"));
        setError(msg);
        setErrorRef(getErrorReferenceLabel(err));
        alert.error(copy("resendFailed"), msg);
      }
    });
  };

  // Action: Step 2 Submit (Reset Password with OTP + New Password)
  const onResetSubmit = async (data: ResetFormData) => {
    setError(null);
    const targetUserId =
      userId && userId !== "00000000-0000-0000-0000-000000000000" ? userId : undefined;

    try {
      await authService.resetPassword(
        targetUserId,
        data.code,
        data.newPassword,
        identifier
      );

      if (typeof window !== "undefined") {
        window.sessionStorage.removeItem("hd_password_reset_identifier");
        window.sessionStorage.removeItem("hd_password_reset_userId");
      }

      alert.success(copy("passwordUpdated"), copy("passwordUpdatedDetail"));

      setStep("complete");
    } catch (resetError) {
      const errorMsg = getUserFacingErrorMessage(
        resetError,
        copy("passwordUpdateFailed")
      );
      setError(errorMsg);
      setErrorRef(getErrorReferenceLabel(resetError, locale));
      alert.error(copy("resetFailed"), errorMsg);
    }
  };

  return (
    <div className="w-full max-w-md">
      {/* STEP 1: Request Code (Email or Phone) */}
      {step === "request" && (
        <form
          onSubmit={requestForm.handleSubmit(onRequestSubmit)}
          className="shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface space-y-5 border p-6 sm:p-8"
          noValidate
        >
          <div className="text-center">
            <BrandLogo height={40} className="mx-auto mb-2" />
            <PageHeader title={copy("forgotTitle")} size="compact" />
            <p className="text-hd-caption text-hd-text-secondary mt-1">
              {copy("forgotDescription")}
            </p>
          </div>

          {error && (
            <Alert variant="destructive">
              <AlertDescription className="text-hd-caption space-y-1">
                <p>{error}</p>
                {errorRef && <p className="text-hd-caption opacity-90">{errorRef}</p>}
              </AlertDescription>
            </Alert>
          )}

          <div className="space-y-1.5">
            <FormField
              id="forgot-identifier"
              label={copy("registeredContact")}
              required
              hint={copy("recoveryHint")}
              error={
                requestForm.formState.errors.identifier
                  ? copy("identifierInvalid")
                  : undefined
              }
            >
              <Input
                id="forgot-identifier"
                type="text"
                autoComplete="username"
                {...requestForm.register("identifier")}
              />
            </FormField>
          </div>

          <Button
            type="submit"
            disabled={requestForm.formState.isSubmitting}
            className="shadow-glow-aqua h-11 w-full gap-2 font-bold"
          >
            <Mail className="h-4 w-4" />
            {requestForm.formState.isSubmitting ? copy("dispatch") : copy("sendCode")}
          </Button>

          <div className="text-hd-caption text-hd-secondary flex flex-wrap justify-between gap-2 pt-1 font-semibold">
            <Link
              href="/login"
              className="min-h-hd-target inline-flex items-center hover:underline"
            >
              {copy("backToSignIn")}
            </Link>
            <Button
              type="button"
              variant="ghost"
              onClick={() => {
                setError(null);
                setStep("reset");
              }}
              className="min-h-hd-target inline-flex items-center hover:underline"
            >
              {copy("alreadyCode")}
            </Button>
          </div>
        </form>
      )}

      {/* STEP 2: Enter OTP & New Password */}
      {step === "reset" && (
        <form
          onSubmit={resetForm.handleSubmit(onResetSubmit)}
          className="shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface space-y-5 border p-6 sm:p-8"
          noValidate
        >
          <div className="text-center">
            <BrandLogo height={40} className="mx-auto mb-2" />
            <PageHeader title={copy("resetTitle")} size="compact" />
            <p className="text-hd-caption text-hd-text-secondary mt-1">
              {copy("resetDescription")}
            </p>
          </div>

          {identifier && (
            <div className="rounded-hd-large bg-hd-success-background text-hd-caption text-hd-secondary dark:bg-hd-primary/40 flex items-center justify-between p-3">
              <div className="flex items-center gap-2 overflow-hidden">
                <Mail className="text-hd-secondary h-4 w-4 shrink-0" />
                <span className="truncate">
                  {copy("codeSent")} <bdi dir="ltr">{maskContactNumber(identifier)}</bdi>
                </span>
              </div>
              <Button
                type="button"
                variant="ghost"
                onClick={() => {
                  setError(null);
                  setStep("request");
                }}
                className="hover:text-hd-success ms-2 shrink-0 font-bold underline"
              >
                {copy("change")}
              </Button>
            </div>
          )}

          {error && (
            <Alert variant="destructive">
              <AlertDescription className="text-hd-caption space-y-1">
                <p>{error}</p>
                {errorRef && <p className="text-hd-caption opacity-90">{errorRef}</p>}
              </AlertDescription>
            </Alert>
          )}

          <div className="space-y-1.5">
            <FormField
              id="reset-code"
              label={copy("recoveryOtp")}
              required
              error={resetForm.formState.errors.code ? copy("validateOtp") : undefined}
            >
              <OtpInput
                id="reset-code"
                inputMode="numeric"
                maxLength={6}
                placeholder="123456"
                autoFocus
                className="text-hd-body text-center font-mono font-bold tracking-widest"
                {...resetForm.register("code")}
              />
            </FormField>
          </div>

          <div className="space-y-1.5">
            <FormField
              id="reset-new-password"
              label={copy("newPassword")}
              required
              hint={copy("passwordFullHint")}
              error={
                resetForm.formState.errors.newPassword
                  ? copy("validatePassword")
                  : undefined
              }
            >
              <PasswordField
                id="reset-new-password"
                autoComplete="new-password"

                {...resetForm.register("newPassword")}
              />
            </FormField>
          </div>

          <div className="space-y-1.5">
            <FormField
              id="reset-confirm-password"
              label={copy("confirmPassword")}
              required
              error={
                resetForm.formState.errors.confirmPassword
                  ? copy(
                      resetForm.formState.errors.confirmPassword.message ===
                        "Passwords do not match"
                        ? "passwordMismatch"
                        : "passwordConfirm"
                    )
                  : undefined
              }
            >
              <PasswordField
                id="reset-confirm-password"
                autoComplete="new-password"
                showLabel={copy("showConfirm")}
                hideLabel={copy("hideConfirm")}
                {...resetForm.register("confirmPassword")}
              />
            </FormField>
          </div>

          <Button
            type="submit"
            disabled={resetForm.formState.isSubmitting}
            className="shadow-glow-aqua h-11 w-full gap-2 font-bold"
          >
            <Lock className="h-4 w-4" />
            {resetForm.formState.isSubmitting
              ? copy("updatingPassword")
              : copy("setPassword")}
          </Button>

          <div className="text-hd-caption text-hd-secondary flex items-center justify-between pt-1 font-semibold">
            <Link
              href="/login"
              className="min-h-hd-target inline-flex items-center hover:underline"
            >
              {copy("backToSignIn")}
            </Link>
            <Button
              type="button"
              variant="ghost"
              disabled={isResending || resendUntil > now}
              onClick={handleResendCode}
              className="inline-flex items-center gap-1 hover:underline disabled:opacity-50"
            >
              <RefreshCw className={`h-3.5 w-3.5 ${isResending ? "animate-spin" : ""}`} />
              {resendUntil > now
                ? copy("cooldownResend", {
                    seconds: String(Math.ceil((resendUntil - now) / 1000)),
                  })
                : isResending
                  ? copy("resending")
                  : copy("resend")}
            </Button>
          </div>
        </form>
      )}

      {/* STEP 3: Complete Success State */}
      {step === "complete" && (
        <div className="shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface space-y-5 border p-6 text-center sm:p-8">
          <div className="rounded-hd-pill bg-hd-success-background dark:bg-hd-primary/40 mx-auto flex h-16 w-16 items-center justify-center">
            <CheckCircle2 className="text-hd-secondary h-10 w-10" />
          </div>

          <PageHeader title={copy("resetComplete")} size="compact" />

          <p className="text-hd-caption text-hd-text-secondary">
            {copy("resetCompleteDetail")}
          </p>

          <Button
            type="button"
            onClick={() => router.push("/login")}
            className="shadow-glow-aqua h-11 w-full gap-2 font-bold"
          >
            {copy("signInNew")}{" "}
            <ArrowRight aria-hidden="true" className="h-4 w-4 rtl:rotate-180" />
          </Button>
        </div>
      )}

      <Link
        href="/"
        className="text-hd-caption text-hd-secondary min-h-hd-target mt-5 flex items-center justify-center gap-1 font-semibold hover:underline"
      >
        <ArrowLeft aria-hidden="true" className="h-3.5 w-3.5 rtl:rotate-180" />
        {copy("home")}
      </Link>
    </div>
  );
}
