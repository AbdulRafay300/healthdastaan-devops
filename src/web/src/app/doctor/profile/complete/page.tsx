"use client";

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { CheckCircle2, FileUp, Save } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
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
import { useAlert } from "@/components/ui/alert-system";
import { ContactVerificationCard } from "@/components/profile/ContactVerificationCard";
import type { AuthUserDto } from "@/features/auth/auth-contracts";
import { doctorService } from "@/features/doctor/doctor-service";
import { pkrFeeAmount } from "@/features/auth/field-rules";
import { profileService } from "@/features/profile/profile-service";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";

export default function DoctorProfileCompletePage() {
  const t = useTranslations("refinement");
  const tc = useTranslations("clinical");
  const locale = useLocale();
  const router = useRouter();
  const { success: announceSuccess } = useAlert();

  const [user, setUser] = useState<AuthUserDto | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);

  const [qualification, setQualification] = useState("");
  const [practiceAddress, setPracticeAddress] = useState("");
  const [feeAmount, setFeeAmount] = useState("");
  const [feeNightAmount, setFeeNightAmount] = useState("");
  const [serviceMode, setServiceMode] = useState<"online" | "in_person" | "both">("both");
  const [credFile, setCredFile] = useState<File | null>(null);
  const [saving, setSaving] = useState(false);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    setErrorRef(null);
    try {
      const me = await doctorService.getProfile();
      setUser(me);
      const prac = await doctorService.getPractitionerProfile().catch(() => null);
      if (prac) {
        const primaryRole =
          prac.roles?.find((r) => r.isActive !== false) ?? prac.roles?.[0];
        setQualification(prac.qualification || "");
        setPracticeAddress(
          prac.practiceAddress || primaryRole?.organization?.address || ""
        );
        const dayFee = prac.feeAmount ?? primaryRole?.feeAmount;
        const nightFee = prac.feeNightAmount ?? primaryRole?.feeNightAmount;
        if (dayFee !== null && dayFee !== undefined && dayFee !== "") {
          setFeeAmount(String(dayFee));
        }
        if (nightFee !== null && nightFee !== undefined && nightFee !== "") {
          setFeeNightAmount(String(nightFee));
        }
        const mode = prac.serviceMode ?? primaryRole?.serviceMode;
        if (mode === "online" || mode === "in_person" || mode === "both") {
          setServiceMode(mode);
        }
      }
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setLoading(false);
    }
  }, [locale]);

  useEffect(() => {
    const id = setTimeout(() => {
      void loadData();
    }, 0);
    return () => clearTimeout(id);
  }, [loadData]);

  const profileStatus = user?.profilesByRole?.practitioner ??
    user?.profile ?? { status: "complete", missingFields: [] };
  const missingFields = profileStatus.missingFields ?? [];

  const handleCompleteSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setErrorRef(null);

    const parsedFee = feeAmount.trim() ? Number(feeAmount.trim()) : undefined;
    const parsedNightFee = feeNightAmount.trim()
      ? Number(feeNightAmount.trim())
      : undefined;
    if (
      (parsedFee !== undefined && !pkrFeeAmount.safeParse(parsedFee).success) ||
      (parsedNightFee !== undefined && !pkrFeeAmount.safeParse(parsedNightFee).success)
    ) {
      setError(tc("badFee"));
      return;
    }

    setSaving(true);
    try {
      await doctorService.updatePractitionerProfile({
        ...(qualification.trim() ? { qualification: qualification.trim() } : {}),
        ...(practiceAddress.trim() ? { practiceAddress: practiceAddress.trim() } : {}),
        serviceMode,
        feeAmount: parsedFee,
        feeNightAmount: parsedNightFee,
        feeCurrency: "PKR",
      });
      if (credFile) {
        await profileService.uploadPractitionerCredential(credFile, "pmdc_license");
        setCredFile(null);
      }
      announceSuccess(tc("saved"));
      await loadData();
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("completeProfileTitle")}
        description={t("completeProfileSubtitle")}
        action={
          profileStatus.status === "complete" ? (
            <Button type="button" onClick={() => router.push("/doctor")}>
              {t("continueLater")}
            </Button>
          ) : (
            <Link
              href="/doctor/settings"
              className="rounded-hd-field border-hd-border bg-hd-surface text-hd-small hover:bg-hd-surface-muted min-h-hd-target inline-flex items-center border px-3 font-medium"
            >
              {t("continueLater")}
            </Link>
          )
        }
      />

      {loading && <LoadingSkeleton />}
      {error && (
        <ErrorState retry={() => void loadData()}>
          <div className="space-y-1">
            <p>{error}</p>
            {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
          </div>
        </ErrorState>
      )}

      {!loading && user && (
        <div className="space-y-6">
          <Card>
            <CardHeader>
              <CardTitle className="text-hd-body font-bold">
                {t("missingItemsTitle")}
              </CardTitle>
              <CardDescription className="text-hd-caption">
                {profileStatus.status === "pending_review"
                  ? t("pendingReviewBanner")
                  : t("completeProfileSubtitle")}
              </CardDescription>
            </CardHeader>
            <CardContent>
              {missingFields.length === 0 ? (
                <div className="text-hd-secondary flex items-center gap-2 text-sm font-medium">
                  <CheckCircle2 className="h-4 w-4" />
                  <span>{t("verified")}</span>
                </div>
              ) : (
                <div className="flex flex-wrap gap-2">
                  {missingFields.map((code) => (
                    <Badge key={code} variant="outline">
                      {t.has(`missingFieldLabels.${code}` as never)
                        ? t(`missingFieldLabels.${code}` as never)
                        : code}
                    </Badge>
                  ))}
                </div>
              )}
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle className="text-hd-body font-bold">{tc("directory")}</CardTitle>
            </CardHeader>
            <CardContent>
              <form onSubmit={(e) => void handleCompleteSubmit(e)} className="space-y-4">
                <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                  <div className="space-y-1.5">
                    <Label htmlFor="complete-qualification">{tc("qualification")}</Label>
                    <Input
                      id="complete-qualification"
                      value={qualification}
                      onChange={(e) => setQualification(e.target.value)}
                      placeholder="MBBS, FCPS"
                    />
                  </div>
                  <div className="space-y-1.5">
                    <Label htmlFor="complete-mode">{tc("serviceMode")}</Label>
                    <Select
                      id="complete-mode"
                      value={serviceMode}
                      onChange={(e) =>
                        setServiceMode(e.target.value as "online" | "in_person" | "both")
                      }
                      className="rounded-hd-field border-hd-border text-hd-small bg-hd-surface-muted min-h-hd-target w-full border px-3"
                    >
                      <option value="both">{tc("both")}</option>
                      <option value="online">{tc("online")}</option>
                      <option value="in_person">{tc("inPerson")}</option>
                    </Select>
                  </div>
                  <div className="space-y-1.5 sm:col-span-2">
                    <Label htmlFor="complete-address">
                      {t("missingFieldLabels.practice_address")}
                    </Label>
                    <Input
                      id="complete-address"
                      value={practiceAddress}
                      onChange={(e) => setPracticeAddress(e.target.value)}
                      placeholder="Sector F-8/3, Islamabad"
                    />
                  </div>
                  <div className="space-y-1.5">
                    <Label htmlFor="complete-fee">{tc("fee")}</Label>
                    <Input
                      id="complete-fee"
                      type="number"
                      min="0"
                      max="50000"
                      step="1"
                      value={feeAmount}
                      onChange={(e) => setFeeAmount(e.target.value)}
                      placeholder="1500"
                    />
                  </div>
                  <div className="space-y-1.5">
                    <Label htmlFor="complete-fee-night">{tc("feeNight")}</Label>
                    <Input
                      id="complete-fee-night"
                      type="number"
                      min="0"
                      max="50000"
                      step="1"
                      value={feeNightAmount}
                      onChange={(e) => setFeeNightAmount(e.target.value)}
                      placeholder="2500"
                    />
                  </div>
                  <div className="space-y-1.5 sm:col-span-2">
                    <Label htmlFor="complete-cred" className="flex items-center gap-1.5">
                      <FileUp className="h-4 w-4" />
                      {t("missingFieldLabels.credential_documents")}
                    </Label>
                    <Input
                      id="complete-cred"
                      type="file"
                      accept="application/pdf,image/jpeg,image/png"
                      onChange={(e) => setCredFile(e.target.files?.[0] ?? null)}
                    />
                  </div>
                </div>

                <Button type="submit" disabled={saving} className="gap-1.5">
                  <Save className="h-4 w-4" />
                  {tc(saving ? "profileSaving" : "profileSave")}
                </Button>
              </form>
            </CardContent>
          </Card>

          <ContactVerificationCard user={user} onUpdated={loadData} />
        </div>
      )}
    </div>
  );
}
