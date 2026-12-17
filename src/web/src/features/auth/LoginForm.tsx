"use client";

import { PageHeader } from "@/components/ui/states";
import { Button } from "@/components/ui/button";

import { useHydrated } from "@/lib/use-hydrated";

import { useEffect, useState, useSyncExternalStore } from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import { AlertCircle, Clock, Download, Lock, Smartphone } from "lucide-react";
import { PasswordField } from "@/components/ui/auth-fields";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { BrandLogo } from "@/components/ui/brand-emblem";
import { LogoutConfirmDialog } from "@/components/layout/LogoutConfirmDialog";
import { useAlert } from "@/components/ui/alert-system";
import { loginSchema, LoginFormData } from "./login-schema";
import { authService, subscribeAuth } from "./auth-service";
import { ApiError, getUserFacingErrorMessage } from "@/lib/api-client";

export function LoginForm() {
  const workspace = useTranslations("workspace");
  const copy = useTranslations("authCopy");
  const refinement = useTranslations("refinement");
  const hydrated = useHydrated();
  const t = useTranslations("login");
  const router = useRouter();
  const alert = useAlert();
  const searchParams = useSearchParams();
  const isSwitching = searchParams?.get("switch") === "true";
  const isIdleSignOut = searchParams?.get("reason") === "idle";
  const [serverError, setServerError] = useState<string | null>(null);
  const [patientNotice, setPatientNotice] = useState<string | null>(null);
  const [logoutModalOpen, setLogoutModalOpen] = useState(false);
  const [cooldownSeconds, setCooldownSeconds] = useState(0);

  useEffect(() => {
    if (isSwitching) {
      void authService.logout();
    }
  }, [isSwitching]);

  const activeRole = useSyncExternalStore(
    subscribeAuth,
    () => authService.getPortalRole(),
    () => null
  );

  const activeUser = useSyncExternalStore(
    subscribeAuth,
    () => authService.getStoredUser() ?? null,
    () => null
  );

  useEffect(() => {
    if (cooldownSeconds <= 0) return;
    const interval = setInterval(() => {
      setCooldownSeconds((prev) => {
        if (prev <= 1) {
          clearInterval(interval);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);
    return () => clearInterval(interval);
  }, [cooldownSeconds]);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormData>({
    mode: "onBlur",
    resolver: zodResolver(loginSchema),
    defaultValues: { email: "", password: "" },
  });

  const onSubmit = async (data: LoginFormData) => {
    if (cooldownSeconds > 0) return;

    setServerError(null);
    setPatientNotice(null);
    try {
      const result = await authService.login(
        data,
        searchParams?.get("portal") === "org" ? "org" : "doctor"
      );
      if (result.success && result.user) {
        const destination = `/${result.user.role}`;
        alert.success(
          copy("welcome"),
          copy(result.user.role === "doctor" ? "signedInDoctor" : "signedInOrg")
        );
        // Direct browser navigation guarantees cookies are committed to headers on deployment
        if (typeof window !== "undefined") {
          // eslint-disable-next-line @next/next/no-location-assign-relative-destination
          window.location.assign(destination);
        } else {
          router.push(destination);
        }
      } else if (result.isPatientOnly) {
        const notice = result.error || copy("patientNotice");
        setPatientNotice(notice);
        alert.info(copy("mobileRequired"), notice);
      } else {
        const errMsg = result.error || copy("authFailed");
        setServerError(errMsg);
        alert.error(copy("signInFailed"), errMsg);
      }
    } catch (error) {
      if (error instanceof ApiError && error.statusCode === 403) {
        const details = error.raw as
          { application?: boolean; destination?: string } | undefined;
        if (
          details?.application === true &&
          ["PRACTITIONER_NOT_APPROVED", "PRACTITIONER_REJECTED"].includes(error.errorCode)
        ) {
          router.push("/application");
          return;
        }
        if (error.errorCode === "WRONG_PORTAL" && details?.destination === "mobile") {
          router.push("/mobile-app");
          return;
        }
        if (error.errorCode === "WRONG_PORTAL") {
          router.push(
            details?.destination === "admin"
              ? "/wrong-portal?destination=admin"
              : "/wrong-portal"
          );
          return;
        }
      }
      const msg = getUserFacingErrorMessage(error, copy("signInFailed"));
      const typed = error as
        { statusCode?: number; raw?: { retryAfterSeconds?: number } } | undefined;
      if (typed?.statusCode === 429)
        setCooldownSeconds(typed.raw?.retryAfterSeconds ?? 60);
      setServerError(msg);
      alert.error(copy("signInFailed"), msg);
    }
  };

  const handleSignOut = async () => {
    await authService.logout();
  };

  // If user is already authenticated, the sign-in form becomes hidden
  if (activeRole) {
    const roleLabel = workspace(activeRole === "doctor" ? "doctor" : "org");

    return (
      <div className="w-full max-w-md">
        <div className="shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface space-y-6 border p-6 sm:p-8">
          <div className="flex flex-col items-center space-y-2 text-center">
            <BrandLogo height={40} className="mb-1" />
            <div className="rounded-hd-pill bg-hd-success-background text-hd-caption text-hd-secondary inline-flex items-center gap-1.5 px-3 py-1 font-bold">
              <span className="rounded-hd-pill bg-hd-secondary h-2 w-2 animate-pulse" />
              {copy("activeSession")}
            </div>
            <PageHeader title={copy("alreadySignedIn")} size="compact" />
            <p className="text-hd-caption text-hd-text-secondary">
              {copy("alreadyLogged")}
            </p>
          </div>

          <div className="rounded-hd-xlarge border-hd-border bg-hd-surface-muted/60 text-hd-caption border p-4">
            <div className="flex items-center justify-between">
              <span className="text-hd-text-secondary font-medium">
                {copy("account")}
              </span>
              <span className="text-hd-primary dark:text-hd-text-primary font-bold">
                {activeUser?.fullName || activeUser?.email || copy("verifiedUser")}
              </span>
            </div>
            <div className="border-hd-border mt-2 flex items-center justify-between border-t pt-2">
              <span className="text-hd-text-secondary font-medium">
                {copy("portalWorkspace")}
              </span>
              <span className="text-hd-secondary font-bold">{roleLabel}</span>
            </div>
          </div>

          <div className="space-y-3">
            <Button
              type="button"
              onClick={() => router.push(`/${activeRole}`)}
              className="shadow-glow-aqua text-hd-small h-11 w-full font-bold"
            >
              {copy(activeRole === "doctor" ? "goDoctor" : "goOrg")}
            </Button>

            <Button
              type="button"
              variant="outline"
              onClick={() => setLogoutModalOpen(true)}
              className="border-hd-border text-hd-caption text-hd-danger hover:bg-hd-danger-background h-11 w-full font-bold"
            >
              {copy("switchAccount")}
            </Button>
          </div>
        </div>

        <LogoutConfirmDialog
          open={logoutModalOpen}
          onOpenChange={setLogoutModalOpen}
          onConfirm={handleSignOut}
        />
      </div>
    );
  }

  return (
    <div className="w-full max-w-md">
      <form
        onSubmit={handleSubmit(onSubmit)}
        className="shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface space-y-5 border p-6 sm:p-8"
        noValidate
        id="login-form"
      >
        <div className="flex flex-col items-center space-y-2 text-center">
          <BrandLogo height={40} className="mb-1" />
          <PageHeader title={t("title")} size="compact" />
          <p className="text-hd-caption text-hd-text-secondary">
            {copy("signInContext")}
          </p>
        </div>

        {isIdleSignOut && !serverError && (
          <div
            role="status"
            className="rounded-hd-field border-hd-border bg-hd-surface-muted text-hd-caption text-hd-text-primary flex items-center gap-2 border p-3.5 font-medium"
          >
            <Clock className="text-hd-secondary h-4 w-4 shrink-0" />
            <span>{refinement("signedOutIdle")}</span>
          </div>
        )}

        {patientNotice && (
          <div className="rounded-hd-xlarge border-hd-secondary/40 bg-hd-success-background text-hd-caption text-hd-secondary dark:bg-hd-primary/40 space-y-3 border-2 p-4">
            <div className="flex items-start gap-2.5">
              <Smartphone className="text-hd-secondary mt-0.5 h-5 w-5 shrink-0" />
              <div>
                <p className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
                  {copy("patientDetected")}
                </p>
                <p className="mt-1 leading-relaxed">{patientNotice}</p>
              </div>
            </div>
            <div className="pt-1">
              <Link
                href="/mobile-app"
                className="rounded-hd-field bg-hd-secondary text-hd-caption text-hd-secondary-foreground hover:bg-hd-success min-h-hd-target inline-flex items-center gap-1.5 px-4 py-2 font-bold shadow-xs transition-colors"
              >
                <Download className="h-4 w-4" />
                {copy("mobileDownload")}
              </Link>
            </div>
          </div>
        )}

        {cooldownSeconds > 0 && (
          <div className="rounded-hd-xlarge border-hd-border bg-hd-warning-background text-hd-caption text-hd-warning flex items-center gap-2 border p-3.5 font-medium">
            <Clock className="text-hd-warning h-4 w-4 shrink-0 animate-spin" />
            <span>{copy("cooldown", { seconds: String(cooldownSeconds) })}</span>
          </div>
        )}

        {serverError && cooldownSeconds === 0 && (
          <Alert variant="destructive">
            <AlertCircle className="h-4 w-4 shrink-0" />
            <AlertDescription className="text-hd-caption leading-relaxed">
              <span>{serverError}</span>
              {serverError.toLowerCase().includes("verify") && (
                <Link
                  href="/verify-otp"
                  className="min-h-hd-target mt-1 block inline-flex items-center font-bold underline hover:opacity-80"
                >
                  {copy("verifyOtp")}
                </Link>
              )}
            </AlertDescription>
          </Alert>
        )}

        <div className="space-y-1.5">
          <Label htmlFor="email">{copy("identifier")}</Label>
          <Input
            id="email"
            type="text"
            disabled={cooldownSeconds > 0}
            autoComplete="username"
            placeholder={copy("identifierExample")}
            aria-invalid={!!errors.email}
            aria-describedby={errors.email ? "login-email-error" : undefined}
            {...register("email")}
          />
          {errors.email && (
            <p
              id="login-email-error"
              role="alert"
              className="text-hd-caption text-hd-danger font-semibold"
            >
              {errors.email.message === "Please enter your email, phone number, or CNIC"
                ? copy("identifierRequired")
                : copy("invalidIdentifier")}
            </p>
          )}
        </div>

        <div className="space-y-1.5">
          <Label htmlFor="password">{t("passwordLabel")}</Label>
          <PasswordField
            id="password"
            disabled={cooldownSeconds > 0}
            autoComplete="current-password"
            placeholder={t("passwordPlaceholder")}
            aria-invalid={!!errors.password}
            aria-describedby={errors.password ? "login-password-error" : undefined}
            {...register("password")}
          />
          {errors.password && (
            <p
              id="login-password-error"
              role="alert"
              className="text-hd-caption text-hd-danger font-semibold"
            >
              {copy("passwordRequired")}
            </p>
          )}
        </div>

        <Button
          type="submit"
          id="login-submit-button"
          disabled={!hydrated || isSubmitting || cooldownSeconds > 0}
          className="shadow-glow-aqua text-hd-small h-11 w-full font-bold"
        >
          {cooldownSeconds > 0
            ? copy("locked", { seconds: String(cooldownSeconds) })
            : isSubmitting
              ? t("signingIn")
              : t("submitButton")}
        </Button>

        <div className="text-hd-caption text-hd-secondary flex flex-col gap-2 pt-1 font-semibold sm:flex-row sm:items-center sm:justify-between">
          <Link
            href="/forgot-password"
            className="min-h-hd-target inline-flex items-center hover:underline"
          >
            {copy("forgot")}
          </Link>
          <div className="flex items-center gap-2">
            <Link
              href="/doctor/signup"
              className="min-h-hd-target inline-flex items-center hover:underline"
              aria-label={copy("practitionerRegister")}
            >
              {copy("practitionerRegister")}
            </Link>
            <span className="text-hd-text-secondary">|</span>
            <Link
              href="/org/signup"
              className="min-h-hd-target inline-flex items-center hover:underline"
            >
              {copy("facilityJoin")}
            </Link>
          </div>
        </div>

        <div className="rounded-hd-field bg-hd-surface-muted text-hd-caption text-hd-info flex items-center gap-2 p-3 leading-relaxed">
          <Lock className="text-hd-secondary h-4 w-4 shrink-0" />
          <span>{t("notice")}</span>
        </div>
      </form>
    </div>
  );
}
