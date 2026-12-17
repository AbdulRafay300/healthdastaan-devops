"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { z } from "zod";
import { ArrowRight, CheckCircle2, KeyRound, RefreshCw } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { FormField, OtpInput, Select } from "@/components/ui/auth-fields";
import { Input } from "@/components/ui/input";
import { PageHeader } from "@/components/ui/states";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { BrandLogo } from "@/components/ui/brand-emblem";
import { otpCode } from "./field-rules";
import { useHydrated } from "@/lib/use-hydrated";
import { authService } from "./auth-service";
import type { OtpChannel } from "./auth-contracts";
import type { StoredRegistrationChallenge } from "./registration-challenge";
import {
  ApiError,
  getErrorReferenceLabel,
  getUserFacingErrorMessage,
} from "@/lib/api-client";
import { maskContactNumber } from "@/lib/display-formats";

const schema = z.object({
  userId: z.string().trim().min(1, "Account ID (UUID) is required"),
  code: otpCode,
  purpose: z.enum(["verify_account", "reset_password"]),
});

type FormData = z.infer<typeof schema>;

function parseChannelsParam(raw: string | null): OtpChannel[] {
  if (!raw) return [];
  const items = raw
    .split(",")
    .map((s) => s.trim())
    .filter((s): s is OtpChannel => s === "email" || s === "phone");
  return Array.from(new Set(items));
}

export function OtpVerificationForm() {
  const copy = useTranslations("authCopy");
  const locale = useLocale();
  const hydrated = useHydrated();
  const router = useRouter();
  const searchParams = useSearchParams();
  const initialUserId =
    searchParams?.get("challengeId") || searchParams?.get("userId") || "";
  const initialPurpose =
    (searchParams?.get("purpose") as "verify_account" | "reset_password") ||
    "verify_account";
  const initialQueryChannels = parseChannelsParam(searchParams?.get("channels") ?? null);

  const [registration, setRegistration] = useState<StoredRegistrationChallenge | null>(
    null
  );
  const [unverifiedChannels, setUnverifiedChannels] =
    useState<OtpChannel[]>(initialQueryChannels);
  const [verifiedChannels, setVerifiedChannels] = useState<OtpChannel[]>([]);
  const [now, setNow] = useState(() => Date.now());
  const [resendingChannel, setResendingChannel] = useState<OtpChannel | null>(null);
  const [verifiedData, setVerifiedData] = useState<{
    userId: string;
    purpose: "verify_account" | "reset_password";
  } | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);

  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), 1000);
    try {
      const stored = JSON.parse(
        sessionStorage.getItem("hd_registration_challenge") ?? "null"
      ) as StoredRegistrationChallenge | null;
      if (stored && (!initialUserId || stored.id === initialUserId)) {
        queueMicrotask(() => {
          setRegistration(stored);
          if (stored.unverifiedChannels?.length && initialQueryChannels.length === 0) {
            setUnverifiedChannels(stored.unverifiedChannels);
          }
        });
      }
    } catch {
      /* Ignore stale local state. */
    }
    return () => clearInterval(timer);
  }, [initialUserId, initialQueryChannels.length]);

  const {
    register,
    resetField,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<FormData>({
    mode: "onBlur",
    resolver: zodResolver(schema),
    defaultValues: {
      userId: initialUserId,
      code: "",
      purpose: initialPurpose,
    },
  });

  const isDualMode = unverifiedChannels.length > 0 || verifiedChannels.length > 0;
  const activeChannel: OtpChannel | undefined = isDualMode
    ? (unverifiedChannels[0] ?? undefined)
    : undefined;
  const allChannelsList: OtpChannel[] = isDualMode
    ? Array.from(new Set([...verifiedChannels, ...unverifiedChannels]))
    : [];

  const onSubmit = async (data: FormData) => {
    setMessage(null);
    setError(null);
    setErrorRef(null);
    try {
      const response = await authService.verifyOtp(
        data.userId,
        data.code,
        data.purpose,
        activeChannel
      );

      if (
        Array.isArray(response.unverifiedChannels) &&
        response.unverifiedChannels.length > 0
      ) {
        const nextRemaining = response.unverifiedChannels.filter(
          (c): c is OtpChannel => c === "phone" || c === "email"
        );
        if (activeChannel && !verifiedChannels.includes(activeChannel)) {
          setVerifiedChannels((prev) => [...prev, activeChannel]);
        }
        setUnverifiedChannels(nextRemaining);
        resetField("code");
        setMessage(
          activeChannel === "email"
            ? copy("emailVerifiedNextPhone")
            : copy("phoneVerifiedNextEmail")
        );
        if (registration) {
          const updated: StoredRegistrationChallenge = {
            ...registration,
            unverifiedChannels: nextRemaining,
          };
          setRegistration(updated);
          sessionStorage.setItem("hd_registration_challenge", JSON.stringify(updated));
        }
        return;
      }

      sessionStorage.removeItem("hd_registration_challenge");
      if (response.application || response.organization) {
        router.push(response.application ? "/application" : "/organization/pending");
        return;
      }
      if (activeChannel && !verifiedChannels.includes(activeChannel)) {
        setVerifiedChannels((prev) => [...prev, activeChannel]);
      }
      setUnverifiedChannels([]);
      setVerifiedData({ userId: response.userId || data.userId, purpose: data.purpose });
      setMessage(copy("verified"));
    } catch (requestError) {
      setError(getUserFacingErrorMessage(requestError, copy("verifyFailed")));
      setErrorRef(getErrorReferenceLabel(requestError, locale));
    }
  };

  async function resend(targetChannel?: OtpChannel) {
    if (!registration || resendingChannel) return;
    const channel: OtpChannel = targetChannel ?? activeChannel ?? "email";
    const availableAt =
      registration.channelAvailableAt?.[channel] ?? registration.availableAt ?? 0;
    if (availableAt > Date.now()) return;

    const identifierForChannel =
      channel === "phone"
        ? registration.phone || registration.identifier
        : registration.email || registration.identifier;

    setError(null);
    setErrorRef(null);
    setResendingChannel(channel);
    try {
      const response = await authService.resendOtp(
        identifierForChannel,
        channel,
        initialPurpose
      );
      const nextUntil = Date.now() + (response.retryAfterSeconds ?? 60) * 1000;
      const updated: StoredRegistrationChallenge = {
        ...registration,
        availableAt: nextUntil,
        channelAvailableAt: {
          ...registration.channelAvailableAt,
          [channel]: nextUntil,
        },
      };
      setRegistration(updated);
      sessionStorage.setItem("hd_registration_challenge", JSON.stringify(updated));
    } catch (cause) {
      const retrySeconds =
        cause instanceof ApiError
          ? (cause.retryAfterSeconds ??
            (cause.raw as { retryAfterSeconds?: number } | undefined)?.retryAfterSeconds)
          : undefined;
      if (retrySeconds) {
        const nextUntil = Date.now() + retrySeconds * 1000;
        setRegistration({
          ...registration,
          availableAt: nextUntil,
          channelAvailableAt: {
            ...registration.channelAvailableAt,
            [channel]: nextUntil,
          },
        });
      }
      setError(getUserFacingErrorMessage(cause));
      setErrorRef(getErrorReferenceLabel(cause, locale));
    } finally {
      setResendingChannel(null);
    }
  }

  const currentChannelAvailableAt = activeChannel
    ? (registration?.channelAvailableAt?.[activeChannel] ??
      registration?.availableAt ??
      0)
    : (registration?.availableAt ?? 0);
  const cooldownSeconds = Math.max(
    0,
    Math.ceil((currentChannelAvailableAt - now) / 1000)
  );
  const currentStepNumber = isDualMode
    ? Math.min(allChannelsList.length, verifiedChannels.length + 1)
    : 1;
  const activeDestination =
    activeChannel === "phone"
      ? registration?.phone
      : activeChannel === "email"
        ? registration?.email
        : registration?.identifier;

  return (
    <form
      onSubmit={handleSubmit(onSubmit)}
      className="shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface w-full max-w-md space-y-5 border p-6 sm:p-8"
      noValidate
    >
      <div className="text-center">
        <BrandLogo height={40} className="mx-auto mb-2" />
        <PageHeader title={copy("securityCode")} size="compact" />
        <p className="text-hd-caption text-hd-text-secondary mt-1">
          {isDualMode && activeChannel
            ? copy("stepOfTwo", {
                step: currentStepNumber,
                channel:
                  activeChannel === "email" ? copy("emailChannel") : copy("phoneChannel"),
              })
            : copy("enterOtp")}
        </p>
        {activeDestination && (
          <p className="text-hd-caption text-hd-text-secondary mt-1">
            <bdi dir="ltr">{maskContactNumber(activeDestination)}</bdi>
          </p>
        )}
      </div>

      {isDualMode && !verifiedData && (
        <div className="flex flex-wrap items-center justify-center gap-2">
          {allChannelsList.map((ch) => {
            const done = verifiedChannels.includes(ch);
            return (
              <Badge key={ch} variant={done ? "secondary" : "outline"}>
                {ch === "email" ? copy("emailChannel") : copy("phoneChannel")}:{" "}
                {done ? copy("channelVerifiedBadge") : copy("channelPendingBadge")}
              </Badge>
            );
          })}
        </div>
      )}

      {message && (
        <Alert className="border-hd-secondary/30 bg-hd-success-background text-hd-secondary dark:bg-hd-primary/30">
          <CheckCircle2 className="text-hd-secondary h-4 w-4 shrink-0" />
          <AlertDescription className="text-hd-caption space-y-2">
            <p className="font-medium">{message}</p>
            {verifiedData && verifiedData.purpose === "verify_account" && (
              <Link
                href="/login"
                className="rounded-hd-field bg-hd-secondary text-hd-caption text-hd-secondary-foreground hover:bg-hd-success min-h-hd-target inline-flex items-center gap-1.5 px-3.5 py-1.5 font-bold shadow-xs transition-colors"
              >
                {copy("workspaceSignIn")}{" "}
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 rtl:rotate-180" />
              </Link>
            )}
            {verifiedData && verifiedData.purpose === "reset_password" && (
              <Link
                href={`/reset-password?userId=${encodeURIComponent(verifiedData.userId)}`}
                className="rounded-hd-field bg-hd-secondary text-hd-caption text-hd-secondary-foreground hover:bg-hd-success min-h-hd-target inline-flex items-center gap-1.5 px-3.5 py-1.5 font-bold shadow-xs transition-colors"
              >
                {copy("setPassword")}{" "}
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 rtl:rotate-180" />
              </Link>
            )}
          </AlertDescription>
        </Alert>
      )}

      {error && (
        <Alert variant="destructive">
          <AlertDescription className="text-hd-caption space-y-1">
            <p>{error}</p>
            {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
          </AlertDescription>
        </Alert>
      )}

      {!initialUserId ? (
        <div className="space-y-1.5">
          <FormField
            id="otp-user-id"
            label={copy("userId")}
            required
            hint={copy("uuidHint")}
            error={errors.userId ? copy("validateId") : undefined}
          >
            <Input id="otp-user-id" dir="ltr" {...register("userId")} />
          </FormField>
        </div>
      ) : (
        <input type="hidden" {...register("userId")} />
      )}

      <div className="space-y-1.5">
        <FormField
          id="otp-code"
          label={copy("sixDigit")}
          required
          error={errors.code ? copy("validateOtp") : undefined}
        >
          <OtpInput
            id="otp-code"
            inputMode="numeric"
            maxLength={6}
            placeholder="123456"
            className="text-hd-body text-center font-mono font-bold tracking-widest"
            autoComplete="one-time-code"
            {...register("code")}
          />
        </FormField>
      </div>

      {!isDualMode && (
        <div className="space-y-1.5">
          <FormField
            id="otp-purpose"
            label={copy("purpose")}
            required
            error={errors.purpose ? copy("validateField") : undefined}
          >
            <Select
              id="otp-purpose"
              className="rounded-hd-field border-hd-border text-hd-small text-hd-text-primary dark:bg-hd-surface min-h-hd-target w-full border bg-transparent px-3"
              {...register("purpose")}
            >
              <option
                value="verify_account"
                className="bg-hd-surface text-hd-text-primary"
              >
                {copy("activate")}
              </option>
              <option
                value="reset_password"
                className="bg-hd-surface text-hd-text-primary"
              >
                {copy("resetVerification")}
              </option>
            </Select>
          </FormField>
        </div>
      )}

      {registration && !verifiedData && (
        <div className="flex flex-wrap items-center gap-2">
          <Button
            type="button"
            variant="outline"
            disabled={resendingChannel !== null || cooldownSeconds > 0}
            onClick={() => void resend(activeChannel)}
            className="w-full gap-1.5"
          >
            <RefreshCw
              className={`h-3.5 w-3.5 ${resendingChannel ? "animate-spin" : ""}`}
            />
            {cooldownSeconds > 0
              ? copy("cooldownResend", { seconds: String(cooldownSeconds) })
              : activeChannel === "phone"
                ? copy("resendPhoneOtp")
                : activeChannel === "email"
                  ? copy("resendEmailOtp")
                  : copy("resendOtp")}
          </Button>
        </div>
      )}

      <Button
        type="submit"
        disabled={!hydrated || isSubmitting}
        className="shadow-glow-aqua h-11 w-full gap-2 font-bold"
      >
        <KeyRound className="h-4 w-4" />
        {isSubmitting
          ? copy("verifying")
          : activeChannel === "email"
            ? copy("verifyEmailAction")
            : activeChannel === "phone"
              ? copy("verifyPhoneAction")
              : copy("securityCode")}
      </Button>

      <div className="text-hd-caption text-hd-secondary flex justify-between pt-1 font-semibold">
        <Link
          href="/login"
          className="min-h-hd-target inline-flex items-center hover:underline"
        >
          {copy("backToSignIn")}
        </Link>
        <Link
          href="/forgot-password"
          className="min-h-hd-target inline-flex items-center hover:underline"
        >
          {copy("newCode")}
        </Link>
      </div>
    </form>
  );
}
