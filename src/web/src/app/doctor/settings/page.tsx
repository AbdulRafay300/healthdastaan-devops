"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import { Building2, Lock, Save, ShieldCheck, Stethoscope } from "lucide-react";
import { useAlert } from "@/components/ui/alert-system";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select } from "@/components/ui/auth-fields";
import { ErrorState, LoadingSkeleton, PageHeader } from "@/components/ui/states";
import { StatusChip } from "@/components/ui/status-chip";
import { ContactVerificationCard } from "@/components/profile/ContactVerificationCard";
import { CnicRevealSection } from "@/components/profile/CnicRevealSection";
import {
  LockedChangeRequestsCard,
  type LockedChangeRequestsCardHandle,
} from "@/components/profile/LockedChangeRequestsCard";
import { doctorService, PractitionerDetails } from "@/features/doctor/doctor-service";
import type { AuthUserDto } from "@/features/auth/auth-contracts";
import { authService } from "@/features/auth/auth-service";
import { pkrFeeAmount } from "@/features/auth/field-rules";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";
import { formatCurrencyPkr, formatPakistanPhone } from "@/lib/display-formats";

export default function DoctorSettingsPage() {
  const { success: announceSuccess, error: announceError } = useAlert();
  const locale = useLocale();
  const t = useTranslations("clinical");
  const tr = useTranslations("refinement");
  const statusCat = useTranslations("statusCatalogue");
  const [revision, setRevision] = useState(0);
  const changeRequestsRef = useRef<LockedChangeRequestsCardHandle | null>(null);
  const [profile, setProfile] = useState<AuthUserDto | null>(
    () => authService.getStoredUser() ?? null
  );
  const [pracDetails, setPracDetails] = useState<PractitionerDetails | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);

  const [bio, setBio] = useState("");
  const [qualification, setQualification] = useState("");
  const [practiceAddress, setPracticeAddress] = useState("");
  const [languages, setLanguages] = useState("English, Urdu");
  const [serviceMode, setServiceMode] = useState<"online" | "in_person" | "both">("both");
  const [feeAmount, setFeeAmount] = useState("");
  const [feeNightAmount, setFeeNightAmount] = useState("");
  const [feeCurrency, setFeeCurrency] = useState("PKR");

  const loadProfile = useCallback(async () => {
    setLoading(true);
    setError(null);
    setErrorRef(null);
    try {
      const [me, pracMe] = await Promise.all([
        doctorService.getProfile(),
        doctorService.getPractitionerProfile(),
      ]);
      const primaryRole =
        pracMe.roles?.find((r) => r.isActive !== false) ?? pracMe.roles?.[0];
      const rawFee = pracMe.feeAmount ?? primaryRole?.feeAmount;
      const rawNightFee = pracMe.feeNightAmount ?? primaryRole?.feeNightAmount;
      const parsedDayFee =
        rawFee !== null && rawFee !== undefined && rawFee !== "" ? Number(rawFee) : null;
      const parsedNightFee =
        rawNightFee !== null && rawNightFee !== undefined && rawNightFee !== ""
          ? Number(rawNightFee)
          : null;
      const resolvedMode = pracMe.serviceMode ?? primaryRole?.serviceMode;
      const resolvedCurrency = pracMe.feeCurrency || primaryRole?.feeCurrency || "PKR";

      setProfile(me);
      setPracDetails({
        ...pracMe,
        feeAmount:
          parsedDayFee !== null && !Number.isNaN(parsedDayFee) ? parsedDayFee : null,
        feeNightAmount:
          parsedNightFee !== null && !Number.isNaN(parsedNightFee)
            ? parsedNightFee
            : null,
        serviceMode: resolvedMode,
        feeCurrency: resolvedCurrency,
      });
      setBio(pracMe.bio || "");
      setQualification(pracMe.qualification || "");
      setPracticeAddress(
        pracMe.practiceAddress || primaryRole?.organization?.address || ""
      );
      setLanguages(
        Array.isArray(pracMe.languages) && pracMe.languages.length > 0
          ? pracMe.languages.join(", ")
          : ""
      );
      if (
        resolvedMode === "online" ||
        resolvedMode === "in_person" ||
        resolvedMode === "both"
      ) {
        setServiceMode(resolvedMode);
      }
      setFeeAmount(
        parsedDayFee !== null && !Number.isNaN(parsedDayFee) ? String(parsedDayFee) : ""
      );
      setFeeNightAmount(
        parsedNightFee !== null && !Number.isNaN(parsedNightFee)
          ? String(parsedNightFee)
          : ""
      );
      setFeeCurrency(resolvedCurrency);
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setLoading(false);
    }
  }, [locale]);

  useEffect(() => {
    const id = setTimeout(() => {
      void loadProfile();
    }, 0);
    return () => clearTimeout(id);
  }, [loadProfile, revision]);

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setError(null);
    setErrorRef(null);
    try {
      const parsedFee = feeAmount.trim() ? Number(feeAmount.trim()) : undefined;
      const parsedNightFee = feeNightAmount.trim()
        ? Number(feeNightAmount.trim())
        : undefined;

      if (
        (parsedFee !== undefined && !pkrFeeAmount.safeParse(parsedFee).success) ||
        (parsedNightFee !== undefined && !pkrFeeAmount.safeParse(parsedNightFee).success)
      ) {
        const msg = t("badFee");
        setError(msg);
        announceError(msg);
        setSaving(false);
        return;
      }

      const normalizedCurrency = (feeCurrency.trim() || "PKR").toUpperCase();
      if (normalizedCurrency !== "PKR") {
        const msg = t("badFee");
        setError(msg);
        announceError(msg);
        setSaving(false);
        return;
      }

      const updated = await doctorService.updatePractitionerProfile({
        bio: bio.trim() || undefined,
        ...(verificationStatus !== "approved" && qualification.trim()
          ? { qualification: qualification.trim() }
          : {}),
        practiceAddress: practiceAddress.trim() || undefined,
        languages: languages
          .split(",")
          .map((s) => s.trim())
          .filter(Boolean),
        serviceMode,
        feeAmount: parsedFee,
        feeNightAmount: parsedNightFee,
        feeCurrency: normalizedCurrency,
      });
      const updatedRole =
        updated.roles?.find((r) => r.isActive !== false) ?? updated.roles?.[0];
      const nextDayRaw = updated.feeAmount ?? updatedRole?.feeAmount;
      const nextNightRaw = updated.feeNightAmount ?? updatedRole?.feeNightAmount;
      setPracDetails({
        ...updated,
        feeAmount:
          nextDayRaw !== null && nextDayRaw !== undefined && nextDayRaw !== ""
            ? Number(nextDayRaw)
            : (parsedFee ?? null),
        feeNightAmount:
          nextNightRaw !== null && nextNightRaw !== undefined && nextNightRaw !== ""
            ? Number(nextNightRaw)
            : (parsedNightFee ?? null),
        feeCurrency:
          updated.feeCurrency || updatedRole?.feeCurrency || normalizedCurrency,
      });
      announceSuccess(t("saved"));
    } catch (err) {
      const msg = getUserFacingErrorMessage(err, t("profileUpdateFailed"));
      setError(msg);
      announceError(msg);
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setSaving(false);
    }
  };

  const prac = profile?.practitioner;
  const verificationStatus =
    pracDetails?.verificationStatus || prac?.verificationStatus || "pending";
  const isApproved = verificationStatus === "approved";
  const primaryOrg = profile?.organizations?.[0];

  return (
    <div className="space-y-7">
      <PageHeader
        title={t("profile")}
        description={t("profileDescription")}
        action={
          <div className="flex flex-wrap items-center gap-2">
            {!loading && profile && (
              <StatusChip domain="doctor-verification" value={verificationStatus} />
            )}
            <Link
              href="/sessions"
              className="rounded-hd-field border-hd-border bg-hd-surface text-hd-small hover:bg-hd-surface-muted min-h-hd-target inline-flex items-center border px-3 font-medium"
            >
              {tr("activeSessionsTitle")}
            </Link>
          </div>
        }
      />

      {error && (
        <ErrorState
          retry={profile ? undefined : () => setRevision((previous) => previous + 1)}
        >
          <div className="space-y-1">
            <p>{error}</p>
            {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
          </div>
        </ErrorState>
      )}
      {loading && <LoadingSkeleton />}

      {!loading && profile && (
        <div className="space-y-6">
          <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
            <Card>
              <CardHeader>
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div className="flex items-center gap-2">
                    <Stethoscope className="text-hd-secondary h-5 w-5" />
                    <CardTitle className="text-hd-body text-hd-primary dark:text-hd-text-primary font-bold">
                      {t("locked")}
                    </CardTitle>
                  </div>
                  <Badge variant="outline" className="gap-1">
                    <Lock className="h-3.5 w-3.5" />
                    {tr("lockedBadge")}
                  </Badge>
                </div>
                <CardDescription className="text-hd-caption">
                  {t("lockedDescription")}
                </CardDescription>
              </CardHeader>
              <CardContent className="space-y-4">
                <div className="space-y-1.5">
                  <Label htmlFor="doc-name">{t("legalName")}</Label>
                  <Input
                    id="doc-name"
                    value={profile?.fullName || profile?.email || t("notProvided")}
                    readOnly
                  />
                </div>

                <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                  <div className="space-y-1.5">
                    <Label htmlFor="doc-pmdc">{t("registration")}</Label>
                    <Input
                      id="doc-pmdc"
                      value={
                        pracDetails?.registrationNumber ||
                        prac?.registrationNumber ||
                        t("notProvided")
                      }
                      readOnly
                      className="text-hd-caption font-mono"
                    />
                  </div>
                  <div className="space-y-1.5">
                    <Label htmlFor="doc-specialty">{t("category")}</Label>
                    <Input
                      id="doc-specialty"
                      value={pracDetails?.category || prac?.category || t("notProvided")}
                      readOnly
                    />
                  </div>
                </div>

                <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                  <div className="space-y-1.5">
                    <Label htmlFor="doc-email">{t("email")}</Label>
                    <Input
                      id="doc-email"
                      value={profile?.email || t("notProvided")}
                      readOnly
                    />
                  </div>
                  <div className="space-y-1.5">
                    <Label htmlFor="doc-phone">{t("phone")}</Label>
                    <Input
                      id="doc-phone"
                      dir="ltr"
                      value={
                        profile?.phone
                          ? formatPakistanPhone(profile.phone)
                          : t("notProvided")
                      }
                      readOnly
                    />
                  </div>
                </div>

                <CnicRevealSection maskedValue={profile.identityNumberMasked} />

                <div className="rounded-hd-field border-hd-border text-hd-caption text-hd-text-secondary bg-hd-surface-muted flex flex-wrap items-center justify-between gap-3 border p-3">
                  <div className="flex min-w-0 flex-1 items-start gap-2">
                    <Lock className="text-hd-primary mt-0.5 h-4 w-4 shrink-0" />
                    <span>{tr("professionalReviewNotice")}</span>
                  </div>
                  <Button
                    type="button"
                    variant="outline"
                    onClick={() =>
                      changeRequestsRef.current?.openForField("registration_number")
                    }
                  >
                    {tr("requestPmdcChange")}
                  </Button>
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardHeader>
                <div className="flex items-center gap-2">
                  <ShieldCheck className="text-hd-secondary h-5 w-5" />
                  <CardTitle className="text-hd-body text-hd-primary dark:text-hd-text-primary font-bold">
                    {t("directory")}
                  </CardTitle>
                </div>
                <CardDescription className="text-hd-caption">
                  {t("directoryDetail")}
                </CardDescription>
              </CardHeader>
              <CardContent>
                <form onSubmit={(e) => void handleSave(e)} className="space-y-4">
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between gap-2">
                      <Label htmlFor="doc-qualification">{t("qualification")}</Label>
                      {isApproved && (
                        <Badge variant="outline" className="gap-1">
                          <Lock className="h-3 w-3" />
                          {tr("lockedBadge")}
                        </Badge>
                      )}
                    </div>
                    <Input
                      id="doc-qualification"
                      value={qualification}
                      readOnly={isApproved}
                      onChange={(e) => setQualification(e.target.value)}
                      placeholder="e.g. MBBS, FCPS (Medicine)"
                    />
                  </div>

                  <div className="space-y-1.5">
                    <Label htmlFor="doc-address">
                      {tr("missingFieldLabels.practice_address")}
                    </Label>
                    <Input
                      id="doc-address"
                      value={practiceAddress}
                      onChange={(e) => setPracticeAddress(e.target.value)}
                      placeholder="Sector F-8/3, Islamabad"
                    />
                  </div>

                  <div className="space-y-1.5">
                    <Label htmlFor="doc-bio">{t("bio")}</Label>
                    <Input
                      id="doc-bio"
                      value={bio}
                      onChange={(e) => setBio(e.target.value)}
                      placeholder="Short clinical background for patients"
                    />
                  </div>

                  <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                    <div className="space-y-1.5">
                      <Label htmlFor="doc-languages">{t("languages")}</Label>
                      <Input
                        id="doc-languages"
                        value={languages}
                        onChange={(e) => setLanguages(e.target.value)}
                        placeholder="English, Urdu"
                      />
                    </div>
                    <div className="space-y-1.5">
                      <Label htmlFor="doc-mode">{t("serviceMode")}</Label>
                      <Select
                        id="doc-mode"
                        value={serviceMode}
                        onChange={(e) =>
                          setServiceMode(
                            e.target.value as "online" | "in_person" | "both"
                          )
                        }
                        className="rounded-hd-field border-hd-border text-hd-small bg-hd-surface-muted min-h-hd-target w-full border px-3"
                      >
                        <option value="both">{t("both")}</option>
                        <option value="online">{t("online")}</option>
                        <option value="in_person">{t("inPerson")}</option>
                      </Select>
                    </div>
                  </div>

                  <div className="grid grid-cols-1 gap-3 sm:grid-cols-3">
                    <div className="space-y-1.5">
                      <Label htmlFor="doc-fee">{t("fee")}</Label>
                      <Input
                        id="doc-fee"
                        aria-describedby={
                          pracDetails?.feeAmount != null ? "doc-saved-fee" : undefined
                        }
                        type="number"
                        min="0"
                        max="50000"
                        step="1"
                        value={feeAmount}
                        onChange={(e) => setFeeAmount(e.target.value)}
                        placeholder="1500"
                      />
                      {pracDetails?.feeAmount != null && (
                        <p
                          id="doc-saved-fee"
                          className="text-hd-small text-hd-text-secondary"
                        >
                          {t("savedFee", {
                            fee: formatCurrencyPkr(
                              Number(pracDetails.feeAmount),
                              locale,
                              pracDetails.feeCurrency || "PKR"
                            ),
                          })}
                        </p>
                      )}
                    </div>
                    <div className="space-y-1.5">
                      <Label htmlFor="doc-fee-night">{t("feeNight")}</Label>
                      <Input
                        id="doc-fee-night"
                        aria-describedby={
                          pracDetails?.feeNightAmount != null
                            ? "doc-saved-night-fee"
                            : undefined
                        }
                        type="number"
                        min="0"
                        max="50000"
                        step="1"
                        value={feeNightAmount}
                        onChange={(e) => setFeeNightAmount(e.target.value)}
                        placeholder="2500"
                      />
                      {pracDetails?.feeNightAmount != null && (
                        <p
                          id="doc-saved-night-fee"
                          className="text-hd-small text-hd-text-secondary"
                        >
                          {t("savedNightFee", {
                            fee: formatCurrencyPkr(
                              Number(pracDetails.feeNightAmount),
                              locale,
                              pracDetails.feeCurrency || "PKR"
                            ),
                          })}
                        </p>
                      )}
                    </div>
                    <div className="space-y-1.5">
                      <Label htmlFor="doc-currency">{t("currency")}</Label>
                      <Input
                        id="doc-currency"
                        value={feeCurrency}
                        readOnly
                        placeholder="PKR"
                      />
                    </div>
                  </div>

                  <Button type="submit" disabled={saving || loading} className="gap-1.5">
                    <Save className="h-4 w-4" />
                    {t(saving ? "profileSaving" : "profileSave")}
                  </Button>
                </form>

                {primaryOrg && (
                  <div className="rounded-hd-field border-hd-border text-hd-caption mt-4 flex items-center gap-2 border p-3">
                    <Building2 className="text-hd-secondary h-4 w-4" />
                    <span>
                      {t("affiliation")} <strong>{primaryOrg.name}</strong> (
                      {statusCat.has(`clinic-hospital-status-${primaryOrg.status}`)
                        ? statusCat(`clinic-hospital-status-${primaryOrg.status}`)
                        : primaryOrg.status}
                      )
                    </span>
                  </div>
                )}
              </CardContent>
            </Card>
          </div>

          <ContactVerificationCard
            user={profile}
            onUpdated={async () => {
              await loadProfile();
            }}
          />

          <LockedChangeRequestsCard
            role="practitioner"
            isApprovedPractitioner={isApproved}
            actionRef={changeRequestsRef}
          />
        </div>
      )}
    </div>
  );
}
