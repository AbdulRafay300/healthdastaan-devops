"use client";

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { CheckCircle2 } from "lucide-react";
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
import { ErrorState, LoadingSkeleton, PageHeader } from "@/components/ui/states";
import { ContactVerificationCard } from "@/components/profile/ContactVerificationCard";
import { LockedChangeRequestsCard } from "@/components/profile/LockedChangeRequestsCard";
import type { AuthUserDto } from "@/features/auth/auth-contracts";
import { doctorService } from "@/features/doctor/doctor-service";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";

export default function OrgProfileCompletePage() {
  const t = useTranslations("refinement");
  const locale = useLocale();
  const router = useRouter();

  const [user, setUser] = useState<AuthUserDto | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    setErrorRef(null);
    try {
      const me = await doctorService.getProfile();
      setUser(me);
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

  const profileStatus = user?.profilesByRole?.org_staff ??
    user?.profile ?? { status: "complete", missingFields: [] };
  const missingFields = profileStatus.missingFields ?? [];

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("completeProfileTitle")}
        description={t("completeProfileSubtitle")}
        action={
          profileStatus.status === "complete" ? (
            <Button type="button" onClick={() => router.push("/org")}>
              {t("continueLater")}
            </Button>
          ) : (
            <Link
              href="/org/settings"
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

          <ContactVerificationCard user={user} onUpdated={loadData} />

          <LockedChangeRequestsCard role="org_staff" />
        </div>
      )}
    </div>
  );
}
