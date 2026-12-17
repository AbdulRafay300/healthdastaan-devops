"use client";
import { FormField, Select, PasswordField } from "@/components/ui/auth-fields";
import { Input } from "@/components/ui/input";

import { PageHeader } from "@/components/ui/states";
import { Button } from "@/components/ui/button";

import { useTranslations } from "next-intl";

import { useHydrated } from "@/lib/use-hydrated";

import { rememberRegistration } from "@/features/auth/registration-challenge";

import {
  emailAddress,
  facilityPhone,
  formatPkPhoneInputMask,
  personName,
  pkMobilePhone,
  strongPassword,
} from "@/features/auth/field-rules";
import {
  DUPLICATE_ERROR_CODES,
  DuplicateAccountNotice,
} from "@/components/auth/DuplicateAccountNotice";
import { useState } from "react";
import Link from "next/link";
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { z } from "zod";
import { ArrowRight, Building2, CheckCircle2 } from "lucide-react";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { authService } from "@/features/auth/auth-service";
import {
  ApiError,
  extractApiFieldErrors,
  getErrorReferenceLabel,
  getUserFacingErrorMessage,
} from "@/lib/api-client";
import type { FacilityType } from "@/features/auth/auth-contracts";

const schema = z.object({
  name: z.string().trim().min(2, "Enter your facility name").max(255),
  type_code: z.enum(["hospital", "clinic", "laboratory", "other"]),
  official_email: emailAddress,
  phone: facilityPhone,
  address: z.string().trim().max(500).optional(),
  registration_number: z.string().trim().max(100).optional(),
  admin_full_name: personName,
  admin_email: emailAddress,
  admin_phone: pkMobilePhone,
  admin_password: strongPassword,
});

type FormData = z.infer<typeof schema>;

export function OrganizationRegistrationForm() {
  const copy = useTranslations("authCopy");
  const hydrated = useHydrated();
  const [createdChallenge, setCreatedChallenge] = useState<{
    id: string;
    channels: string[];
  } | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);
  const [duplicateField, setDuplicateField] = useState<{
    field: "official_email" | "admin_email" | "admin_phone" | "general";
    message: string;
  } | null>(null);
  const [serverFieldErrors, setServerFieldErrors] = useState<Record<string, string>>({});
  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<FormData>({
    mode: "onBlur",
    resolver: zodResolver(schema),
    defaultValues: { type_code: "clinic" },
  });

  const onSubmit = async (data: FormData) => {
    setMessage(null);
    setError(null);
    setErrorRef(null);
    setDuplicateField(null);
    setServerFieldErrors({});
    try {
      const response = await authService.registerOrganization({
        name: data.name,
        type_code: data.type_code as FacilityType,
        official_email: data.official_email,
        phone: data.phone,
        address: data.address || undefined,
        registration_number: data.registration_number || undefined,
        admin_full_name: data.admin_full_name,
        admin_email: data.admin_email,
        admin_phone: data.admin_phone,
        admin_password: data.admin_password,
        nationality_code: "PK",
      });

      const channels = response.unverifiedChannels?.length
        ? response.unverifiedChannels
        : [];

      rememberRegistration(
        response.challengeId,
        {
          identifier: data.admin_email,
          email: data.admin_email,
          phone: data.admin_phone,
          unverifiedChannels:
            channels.length > 0 ? (channels as ("phone" | "email")[]) : undefined,
        },
        response.retryAfterSeconds ?? 60
      );
      setCreatedChallenge({ id: response.challengeId, channels });
      setMessage(copy("orgSent"));
    } catch (requestError) {
      const msg = getUserFacingErrorMessage(
        requestError,
        "Facility registration could not be completed."
      );
      setErrorRef(getErrorReferenceLabel(requestError));
      const fieldMap = extractApiFieldErrors(requestError);
      if (Object.keys(fieldMap).length > 0) setServerFieldErrors(fieldMap);
      if (
        requestError instanceof ApiError &&
        DUPLICATE_ERROR_CODES.has(requestError.errorCode)
      ) {
        const mappedField =
          requestError.errorCode === "EMAIL_ALREADY_REGISTERED"
            ? "admin_email"
            : requestError.errorCode === "PHONE_ALREADY_REGISTERED"
              ? "admin_phone"
              : "general";
        setDuplicateField({ field: mappedField, message: msg });
        if (mappedField === "general") setError(msg);
        return;
      }
      setError(msg);
    }
  };

  return (
    <form
      onSubmit={handleSubmit(onSubmit)}
      className="shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface w-full max-w-2xl space-y-5 border p-6 sm:p-8"
      noValidate
    >
      <div className="text-center">
        <p className="text-hd-caption text-hd-secondary font-bold tracking-[0.2em] uppercase">
          {copy("orgOnboarding")}
        </p>
        <PageHeader title={copy("orgRegister")} size="compact" className="mt-2" />
        <p className="text-hd-small text-hd-text-secondary mt-1">
          {copy("orgDescription")}
        </p>
      </div>

      {message && (
        <Alert className="border-hd-secondary/30 bg-hd-success-background text-hd-secondary dark:bg-hd-primary/30">
          <CheckCircle2 className="text-hd-secondary h-4 w-4 shrink-0" />
          <AlertDescription className="space-y-2">
            <p className="font-medium">{message}</p>
            {createdChallenge && (
              <Link
                href={
                  createdChallenge.channels.length > 0
                    ? `/verify-otp?challengeId=${encodeURIComponent(createdChallenge.id)}&purpose=verify_account&channels=${encodeURIComponent(createdChallenge.channels.join(","))}`
                    : `/verify-otp?challengeId=${encodeURIComponent(createdChallenge.id)}&purpose=verify_account`
                }
                className="rounded-hd-field bg-hd-secondary text-hd-caption text-hd-primary-foreground hover:bg-hd-success min-h-hd-target inline-flex items-center gap-1.5 px-3.5 py-1.5 font-bold shadow-xs transition-colors"
              >
                {copy("adminVerify")}{" "}
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 rtl:rotate-180" />
              </Link>
            )}
          </AlertDescription>
        </Alert>
      )}

      {error && (
        <Alert variant="destructive">
          <AlertDescription className="space-y-1">
            <p>{error}</p>
            {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
          </AlertDescription>
        </Alert>
      )}

      {duplicateField?.field === "general" && (
        <DuplicateAccountNotice message={duplicateField.message} />
      )}

      <div className="grid gap-4 sm:grid-cols-2">
        <div className="space-y-1.5 sm:col-span-2">
          <FormField
            id="org-name"
            label={copy("facilityName")}
            required
            error={errors.name ? copy("validateFacilityName") : undefined}
          >
            <Input
              id="org-name"
              placeholder={copy("facilityNameExample")}
              {...register("name")}
            />
          </FormField>
        </div>

        <div className="space-y-1.5">
          <FormField
            id="org-type"
            label={copy("facilityType")}
            required
            error={errors.type_code ? copy("validateField") : undefined}
          >
            <Select
              id="org-type"
              className="min-h-hd-target rounded-hd-field border-hd-border text-hd-small text-hd-text-primary bg-hd-surface w-full border px-3"
              {...register("type_code")}
            >
              <option value="hospital" className="bg-hd-surface text-hd-text-primary">
                {copy("hospital")}
              </option>
              <option value="clinic" className="bg-hd-surface text-hd-text-primary">
                {copy("clinic")}
              </option>
              <option value="laboratory" className="bg-hd-surface text-hd-text-primary">
                {copy("lab")}
              </option>
              <option value="other" className="bg-hd-surface text-hd-text-primary">
                {copy("allied")}
              </option>
            </Select>
          </FormField>
        </div>

        <div className="space-y-1.5">
          <FormField
            id="org-regNum"
            label={copy("registration")}
            error={errors.registration_number ? copy("validateField") : undefined}
          >
            <Input
              id="org-regNum"
              dir="ltr"
              placeholder="IHRA-2023-8841"
              {...register("registration_number")}
            />
          </FormField>
        </div>

        <div className="space-y-1.5">
          <FormField
            id="org-email"
            label={copy("facilityEmail")}
            required
            error={errors.official_email ? copy("validateFacilityEmail") : undefined}
          >
            <Input
              id="org-email"
              dir="ltr"
              type="email"
              placeholder="info@facility.pk"
              {...register("official_email")}
            />
          </FormField>
        </div>

        <div className="space-y-1.5">
          <FormField
            id="org-phone"
            label={copy("facilityPhone")}
            required
            hint={copy("phoneExample")}
            error={errors.phone ? copy("validateFacilityPhone") : undefined}
          >
            <Input id="org-phone" dir="ltr" type="tel" {...register("phone")} />
          </FormField>
        </div>

        <div className="space-y-1.5 sm:col-span-2">
          <FormField
            id="org-address"
            label={copy("address")}
            error={errors.address ? copy("validateField") : undefined}
          >
            <Input
              id="org-address"
              placeholder={copy("addressExample")}
              {...register("address")}
            />
          </FormField>
        </div>

        <div className="border-hd-border space-y-1.5 border-t pt-2 sm:col-span-2">
          <h3 className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
            {copy("adminAccount")}
          </h3>
          <p className="text-hd-caption text-hd-text-secondary">{copy("adminInfo")}</p>
        </div>

        <div className="space-y-1.5">
          <FormField
            id="org-admin-name"
            label={copy("adminName")}
            required
            error={
              errors.admin_full_name
                ? copy("validateAdminName")
                : serverFieldErrors.admin_full_name
            }
          >
            <Input
              id="org-admin-name"
              placeholder="Dr. Zeeshan Haider"
              {...register("admin_full_name")}
            />
          </FormField>
        </div>

        <div className="space-y-1.5">
          <FormField
            id="org-admin-email"
            label={copy("adminEmail")}
            required
            error={
              errors.admin_email
                ? copy("validateAdminEmail")
                : serverFieldErrors.admin_email
            }
          >
            <Input
              id="org-admin-email"
              dir="ltr"
              type="email"
              placeholder="admin@facility.pk"
              {...register("admin_email")}
            />
          </FormField>
          {duplicateField?.field === "admin_email" && (
            <DuplicateAccountNotice message={duplicateField.message} />
          )}
        </div>

        <div className="space-y-1.5">
          <FormField
            id="org-admin-phone"
            label={copy("adminPhoneRequired")}
            required
            hint={copy("phoneExample")}
            error={
              errors.admin_phone
                ? copy("validateMobilePk")
                : serverFieldErrors.admin_phone
            }
          >
            <Input
              id="org-admin-phone"
              dir="ltr"
              type="tel"
              placeholder="0300-1234567"
              {...register("admin_phone", {
                onChange: (e) => {
                  e.target.value = formatPkPhoneInputMask(e.target.value);
                },
              })}
            />
          </FormField>
          {duplicateField?.field === "admin_phone" && (
            <DuplicateAccountNotice message={duplicateField.message} />
          )}
        </div>

        <div className="space-y-1.5">
          <FormField
            id="org-password"
            label={copy("adminPassword")}
            required
            hint={copy("passwordFullHint")}
            error={errors.admin_password ? copy("validatePassword") : undefined}
          >
            <PasswordField
              id="org-password"
              type="password"
              autoComplete="new-password"
              {...register("admin_password")}
            />
          </FormField>
        </div>
      </div>

      <Button
        type="submit"
        disabled={!hydrated || isSubmitting}
        className="shadow-glow-aqua h-11 w-full gap-2 font-bold"
      >
        <Building2 className="h-4 w-4" />
        {isSubmitting ? copy("submittingFacility") : "Submit Facility Registration"}
      </Button>

      <div className="text-hd-caption text-hd-text-secondary flex flex-col gap-2 pt-1 text-center">
        <p>
          {copy("registerIndividual")}{" "}
          <Link
            href="/doctor/signup"
            className="text-hd-secondary min-h-hd-target inline-flex items-center font-bold hover:underline"
          >
            {copy("doctorRegistration")}
          </Link>
        </p>
        <p>
          {copy("alreadyRegistered")}{" "}
          <Link
            href="/login"
            className="text-hd-secondary min-h-hd-target inline-flex items-center font-bold hover:underline"
          >
            {copy("signIn")}
          </Link>
        </p>
      </div>
    </form>
  );
}
