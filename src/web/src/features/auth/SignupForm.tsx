"use client";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { useForm, Controller } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import { ArrowLeft, ArrowRight, CheckCircle2, Stethoscope } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { z } from "zod";
import { FormField, PasswordField } from "@/components/ui/auth-fields";
import { Input } from "@/components/ui/input";
import { PageHeader } from "@/components/ui/states";
import { Button } from "@/components/ui/button";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { BrandLogo } from "@/components/ui/brand-emblem";
import {
  SearchableMultiSelect,
  SearchableSingleSelect,
} from "@/components/ui/searchable-select";
import {
  DUPLICATE_ERROR_CODES,
  DuplicateAccountNotice,
} from "@/components/auth/DuplicateAccountNotice";
import { useHydrated } from "@/lib/use-hydrated";
import { rememberRegistration } from "@/features/auth/registration-challenge";
import {
  dateOfBirth,
  emailAddress,
  formatCnicInputMask,
  formatPkPhoneInputMask,
  formatPmdcInputMask,
  optionalCnicNumber,
  personName,
  pkMobilePhone,
  pmdcNumber,
  strongPassword,
  validateQualificationYear,
} from "@/features/auth/field-rules";
import { authService } from "./auth-service";
import {
  ApiError,
  extractApiFieldErrors,
  getErrorReferenceLabel,
  getUserFacingErrorMessage,
} from "@/lib/api-client";
import type { PractitionerCategory } from "./auth-contracts";
import {
  FALLBACK_PRACTITIONER_CATEGORIES,
  referenceService,
  type PractitionerCategoryReference,
  type ReferenceItem,
} from "@/features/reference/reference-service";

const schema = z
  .object({
    fullName: personName,
    email: emailAddress,
    phone: pkMobilePhone,
    nationalId: optionalCnicNumber,
    dateOfBirth: z.union([z.literal(""), dateOfBirth]).optional(),
    password: strongPassword,
    registrationNumber: pmdcNumber,
    category: z.string().trim().min(1, "Select your professional category"),
    qualificationCodes: z.array(z.string()).optional(),
    specializationCodes: z.array(z.string()).optional(),
    qualificationYear: z.string().trim().optional(),
    otherQualificationText: z.string().trim().max(200).optional(),
    bio: z.string().trim().optional(),
    acceptedTerms: z.boolean().refine((value) => value, "Please accept the terms"),
  })
  .superRefine((data, ctx) => {
    if (data.qualificationYear) {
      const yr = Number(data.qualificationYear);
      if (
        !/^\d{4}$/.test(data.qualificationYear) ||
        !validateQualificationYear(yr, data.dateOfBirth || undefined)
      ) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ["qualificationYear"],
          message: "Invalid qualification year",
        });
      }
    }
  });

type FormData = z.infer<typeof schema>;

export function SignupForm() {
  const copy = useTranslations("authCopy");
  const locale = useLocale();
  const hydrated = useHydrated();

  const [categories, setCategories] = useState<PractitionerCategoryReference[]>(() =>
    FALLBACK_PRACTITIONER_CATEGORIES.map((c) => ({
      ...c,
      active: true,
      qualifications: [],
      specializations: [],
    }))
  );
  const [qualifications, setQualifications] = useState<ReferenceItem[]>([]);
  const [specializations, setSpecializations] = useState<ReferenceItem[]>([]);

  const [createdChallenge, setCreatedChallenge] = useState<{
    id: string;
    channels: string[];
  } | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);
  const [duplicateField, setDuplicateField] = useState<{
    field: "email" | "phone" | "nationalId" | "registrationNumber" | "general";
    message: string;
  } | null>(null);
  const [serverFieldErrors, setServerFieldErrors] = useState<Record<string, string>>({});

  useEffect(() => {
    let active = true;
    Promise.all([
      referenceService.getPractitionerCategories(),
      referenceService.getQualifications(),
      referenceService.getSpecializations(),
    ])
      .then(([cats, quals, specs]) => {
        if (!active) return;
        if (cats.length > 0) setCategories(cats);
        setQualifications(quals);
        setSpecializations(specs);
      })
      .catch(() => {
        // Fallback categories remain available silently
      });
    return () => {
      active = false;
    };
  }, []);

  const {
    register,
    control,
    setValue,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<FormData>({
    mode: "onBlur",
    resolver: zodResolver(schema),
    defaultValues: {
      acceptedTerms: false,
      category: "general_physician",
      qualificationCodes: [],
      specializationCodes: [],
    },
  });

  const [selectedCategoryCode, setSelectedCategoryCode] = useState("general_physician");

  const categoryOptions = useMemo(
    () =>
      categories.map((cat) => {
        let translated: string = cat.display;
        try {
          if (copy.has(cat.code as never)) {
            translated = copy(cat.code as never);
          }
        } catch {
          translated = cat.display;
        }
        return { value: cat.code, label: translated };
      }),
    [categories, copy]
  );

  const selectedCategoryObj = useMemo(
    () => categories.find((c) => c.code === selectedCategoryCode),
    [categories, selectedCategoryCode]
  );

  const qualificationOptions = useMemo(() => {
    const linked = selectedCategoryObj?.qualifications?.map((q) => q.qualification) ?? [];
    const pool = linked.length > 0 ? linked : qualifications;
    return pool.map((q) => ({ value: q.code, label: q.display }));
  }, [selectedCategoryObj, qualifications]);

  const specializationOptions = useMemo(() => {
    const linked =
      selectedCategoryObj?.specializations?.map((s) => s.specialization) ?? [];
    const pool = linked.length > 0 ? linked : specializations;
    return pool.map((s) => ({ value: s.code, label: s.display }));
  }, [selectedCategoryObj, specializations]);

  const onSubmit = async (data: FormData) => {
    setMessage(null);
    setError(null);
    setErrorRef(null);
    setDuplicateField(null);
    setServerFieldErrors({});

    try {
      const response = await authService.registerPractitioner({
        fullName: data.fullName,
        email: data.email,
        phone: data.phone,
        nationalId: data.nationalId || undefined,
        nationalIdType: data.nationalId ? "cnic" : undefined,
        dateOfBirth: data.dateOfBirth || undefined,
        password: data.password,
        registrationNumber: data.registrationNumber,
        category: data.category as PractitionerCategory,
        categoryReferenceCode: data.category,
        qualificationCodes: data.qualificationCodes?.length
          ? data.qualificationCodes
          : undefined,
        specializationCodes: data.specializationCodes?.length
          ? data.specializationCodes
          : undefined,
        qualificationYear: data.qualificationYear
          ? Number(data.qualificationYear)
          : undefined,
        otherQualificationText: data.otherQualificationText || undefined,
        qualification:
          data.qualificationCodes?.join(", ") || data.otherQualificationText || undefined,
        bio: data.bio || undefined,
        acceptedTerms: data.acceptedTerms,
        nationality_code: "PK",
        registrationCountry: "PK",
        registrationAuthority: "PMDC",
      });

      const channels = response.unverifiedChannels?.length
        ? response.unverifiedChannels
        : [];

      rememberRegistration(
        response.challengeId,
        {
          identifier: data.email,
          email: response.email ?? data.email,
          phone: response.phone ?? data.phone,
          unverifiedChannels:
            channels.length > 0 ? (channels as ("phone" | "email")[]) : undefined,
        },
        response.retryAfterSeconds ?? 60
      );
      setCreatedChallenge({ id: response.challengeId, channels });
      setMessage(copy("signupSent"));
    } catch (requestError) {
      const msg = getUserFacingErrorMessage(requestError, copy("registerFailed"));
      setErrorRef(getErrorReferenceLabel(requestError, locale));
      const fieldMap = extractApiFieldErrors(requestError, locale);
      if (Object.keys(fieldMap).length > 0) {
        setServerFieldErrors(fieldMap);
      }
      if (
        requestError instanceof ApiError &&
        DUPLICATE_ERROR_CODES.has(requestError.errorCode)
      ) {
        const mappedField =
          requestError.errorCode === "EMAIL_ALREADY_REGISTERED"
            ? "email"
            : requestError.errorCode === "PHONE_ALREADY_REGISTERED"
              ? "phone"
              : requestError.errorCode === "NATIONAL_ID_ALREADY_REGISTERED"
                ? "nationalId"
                : requestError.errorCode === "DUPLICATE_REGISTRATION_NUMBER"
                  ? "registrationNumber"
                  : "general";
        setDuplicateField({ field: mappedField, message: msg });
        if (mappedField === "general") setError(msg);
        return;
      }
      setError(msg);
    }
  };

  return (
    <div className="w-full max-w-lg">
      <form
        onSubmit={handleSubmit(onSubmit)}
        className="shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface space-y-5 border p-6 sm:p-8"
        noValidate
      >
        <div className="text-center">
          <BrandLogo height={40} className="mx-auto mb-2" />
          <p className="text-hd-caption text-hd-secondary font-bold tracking-[0.2em] uppercase">
            {copy("doctorOnboarding")}
          </p>
          <PageHeader title={copy("join")} size="compact" className="mt-2" />
          <p className="text-hd-small text-hd-text-secondary mt-1">{copy("create")}</p>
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
                  className="rounded-hd-field bg-hd-secondary text-hd-caption text-hd-secondary-foreground hover:bg-hd-success min-h-hd-target inline-flex items-center gap-1.5 px-3.5 py-1.5 font-bold shadow-xs transition-colors"
                >
                  {copy("verifyNow")}{" "}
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
              id="signup-fullName"
              label={copy("fullName")}
              required
              error={errors.fullName ? copy("validateName") : serverFieldErrors.fullName}
            >
              <Input
                id="signup-fullName"
                placeholder="Dr. Ali Raza"
                {...register("fullName")}
              />
            </FormField>
          </div>

          <div className="space-y-1.5">
            <FormField
              id="signup-email"
              label={copy("professionalEmail")}
              required
              error={
                errors.email ? copy("validateProfessionalEmail") : serverFieldErrors.email
              }
            >
              <Input
                id="signup-email"
                dir="ltr"
                type="email"
                placeholder="dr.ali@example.com"
                {...register("email")}
              />
            </FormField>
            {duplicateField?.field === "email" && (
              <DuplicateAccountNotice message={duplicateField.message} />
            )}
          </div>

          <div className="space-y-1.5">
            <FormField
              id="signup-phone"
              label={copy("phoneRequired")}
              required
              hint={copy("phoneExample")}
              error={errors.phone ? copy("validateMobilePk") : serverFieldErrors.phone}
            >
              <Input
                id="signup-phone"
                dir="ltr"
                type="tel"
                placeholder="0300-1234567"
                {...register("phone", {
                  onChange: (e) => {
                    e.target.value = formatPkPhoneInputMask(e.target.value);
                  },
                })}
              />
            </FormField>
            {duplicateField?.field === "phone" && (
              <DuplicateAccountNotice message={duplicateField.message} />
            )}
          </div>

          <div className="space-y-1.5">
            <FormField
              id="signup-regNum"
              label={copy("license")}
              required
              hint={copy("pmdcHint")}
              error={
                errors.registrationNumber
                  ? copy("validateLicensePmdc")
                  : serverFieldErrors.registrationNumber
              }
            >
              <Input
                id="signup-regNum"
                dir="ltr"
                placeholder="12345-P"
                {...register("registrationNumber", {
                  onChange: (e) => {
                    e.target.value = formatPmdcInputMask(e.target.value);
                  },
                })}
              />
            </FormField>
            {duplicateField?.field === "registrationNumber" && (
              <DuplicateAccountNotice message={duplicateField.message} />
            )}
          </div>

          <div className="space-y-1.5">
            <FormField
              id="signup-category"
              label={copy("specialty")}
              required
              error={
                errors.category ? copy("validateCategory") : serverFieldErrors.category
              }
            >
              <Controller
                control={control}
                name="category"
                render={({ field }) => (
                  <SearchableSingleSelect
                    id="signup-category"
                    options={categoryOptions}
                    value={field.value}
                    onChange={(nextCat) => {
                      field.onChange(nextCat);
                      setSelectedCategoryCode(nextCat);
                      setValue("specializationCodes", []);
                    }}
                    searchPlaceholder={copy("categorySearchPlaceholder")}
                    error={Boolean(errors.category)}
                  />
                )}
              />
            </FormField>
          </div>

          {qualificationOptions.length > 0 && (
            <div className="space-y-1.5 sm:col-span-2">
              <FormField
                id="signup-qualifications-ref"
                label={copy("qualifications")}
                error={serverFieldErrors.qualificationCodes}
              >
                <Controller
                  control={control}
                  name="qualificationCodes"
                  render={({ field }) => (
                    <SearchableMultiSelect
                      id="signup-qualifications-ref"
                      options={qualificationOptions}
                      values={field.value ?? []}
                      onChange={field.onChange}
                      placeholder={copy("qualifications")}
                      searchPlaceholder={copy("qualificationsSearchPlaceholder")}
                    />
                  )}
                />
              </FormField>
            </div>
          )}

          {specializationOptions.length > 0 && (
            <div className="space-y-1.5 sm:col-span-2">
              <FormField
                id="signup-specializations-ref"
                label={copy("specializationsLabel")}
                error={serverFieldErrors.specializationCodes}
              >
                <Controller
                  control={control}
                  name="specializationCodes"
                  render={({ field }) => (
                    <SearchableMultiSelect
                      id="signup-specializations-ref"
                      options={specializationOptions}
                      values={field.value ?? []}
                      onChange={field.onChange}
                      placeholder={copy("specializationsLabel")}
                      searchPlaceholder={copy("specializationsSearchPlaceholder")}
                    />
                  )}
                />
              </FormField>
            </div>
          )}

          <div className="space-y-1.5 sm:col-span-2">
            <FormField
              id="signup-qualification"
              label={copy("otherQualificationLabel")}
              error={
                errors.otherQualificationText
                  ? copy("validateField")
                  : serverFieldErrors.otherQualificationText
              }
            >
              <Input
                id="signup-qualification"
                placeholder="MBBS, FCPS (Psychiatry), MRCP"
                {...register("otherQualificationText")}
              />
            </FormField>
          </div>

          <div className="space-y-1.5">
            <FormField
              id="signup-dob"
              label={copy("dobLabel")}
              error={
                errors.dateOfBirth ? copy("validateDob") : serverFieldErrors.dateOfBirth
              }
            >
              <Input id="signup-dob" dir="ltr" type="date" {...register("dateOfBirth")} />
            </FormField>
          </div>

          <div className="space-y-1.5">
            <FormField
              id="signup-qualYear"
              label={copy("qualificationYearLabel")}
              error={
                errors.qualificationYear
                  ? copy("validateQualificationYear")
                  : serverFieldErrors.qualificationYear
              }
            >
              <Input
                id="signup-qualYear"
                dir="ltr"
                inputMode="numeric"
                maxLength={4}
                placeholder="2018"
                {...register("qualificationYear")}
              />
            </FormField>
          </div>

          <div className="space-y-1.5 sm:col-span-2">
            <FormField
              id="signup-cnic"
              label={copy("cnicOptional")}
              hint={copy("cnicHint")}
              error={
                errors.nationalId ? copy("validateCnic") : serverFieldErrors.nationalId
              }
            >
              <Input
                id="signup-cnic"
                dir="ltr"
                inputMode="numeric"
                placeholder="12345-1234567-1"
                {...register("nationalId", {
                  onChange: (e) => {
                    e.target.value = formatCnicInputMask(e.target.value);
                  },
                })}
              />
            </FormField>
            {duplicateField?.field === "nationalId" && (
              <DuplicateAccountNotice message={duplicateField.message} />
            )}
          </div>

          <div className="space-y-1.5 sm:col-span-2">
            <FormField
              id="signup-password"
              label={copy("accountPassword")}
              required
              hint={copy("passwordFullHint")}
              error={
                errors.password ? copy("validatePassword") : serverFieldErrors.password
              }
            >
              <PasswordField
                id="signup-password"
                type="password"
                autoComplete="new-password"
                {...register("password")}
              />
            </FormField>
          </div>
        </div>

        <label className="text-hd-caption text-hd-text-secondary min-h-hd-target flex items-center gap-2">
          <input
            type="checkbox"
            aria-required="true"
            aria-invalid={Boolean(errors.acceptedTerms)}
            aria-describedby={errors.acceptedTerms ? "signup-terms-error" : undefined}
            className="accent-hd-secondary mt-0.5"
            {...register("acceptedTerms")}
          />
          <span>{copy("agree")}</span>
        </label>
        {errors.acceptedTerms && (
          <p
            id="signup-terms-error"
            role="alert"
            className="text-hd-caption text-hd-danger"
          >
            {copy("validateTerms")}
          </p>
        )}

        <Button
          type="submit"
          disabled={!hydrated || isSubmitting}
          className="shadow-glow-aqua h-11 w-full gap-2 font-bold"
        >
          <Stethoscope className="h-4 w-4" />
          {isSubmitting ? copy("submittingSignup") : copy("registerButton")}
        </Button>

        <div className="text-hd-caption text-hd-text-secondary flex flex-col gap-2 pt-1 text-center">
          <p>
            {copy("insteadFacility")}{" "}
            <Link
              href="/org/signup"
              className="text-hd-secondary min-h-hd-target inline-flex items-center font-bold hover:underline"
            >
              {copy("facilitySignup")}
            </Link>
          </p>
          <p>
            {copy("existingAccount")}{" "}
            <Link
              href="/login"
              className="text-hd-secondary min-h-hd-target inline-flex items-center font-bold hover:underline"
            >
              {copy("signIn")}
            </Link>
          </p>
        </div>
      </form>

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
