"use client";

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { Lock } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  EmptyState,
  ErrorState,
  LoadingSkeleton,
  PageHeader,
} from "@/components/ui/states";
import { StatusChip } from "@/components/ui/status-chip";
import { ContactVerificationCard } from "@/components/profile/ContactVerificationCard";
import { LockedChangeRequestsCard } from "@/components/profile/LockedChangeRequestsCard";
import type { AuthUserDto } from "@/features/auth/auth-contracts";
import { doctorService } from "@/features/doctor/doctor-service";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";

export default function OrganizationSettingsPage() {
  const descriptor = useTranslations("descriptors");
  const t = useTranslations("clinical");
  const tr = useTranslations("refinement");
  const locale = useLocale();

  const [user, setUser] = useState<AuthUserDto | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);

  const loadProfile = useCallback(async () => {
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
      void loadProfile();
    }, 0);
    return () => clearTimeout(id);
  }, [loadProfile]);

  const organization = user?.organizations?.[0];

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("settings")}
        action={
          <Link
            href="/sessions"
            className="rounded-hd-field border-hd-border bg-hd-surface text-hd-small hover:bg-hd-surface-muted min-h-hd-target inline-flex items-center border px-3 font-medium"
          >
            {tr("activeSessionsTitle")}
          </Link>
        }
      />

      {loading && <LoadingSkeleton />}
      {error && (
        <ErrorState retry={() => void loadProfile()}>
          <div className="space-y-1">
            <p>{error}</p>
            {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
          </div>
        </ErrorState>
      )}

      {!loading && !error && user && (
        <div className="space-y-6">
          <Card>
            <CardHeader>
              <div className="flex flex-wrap items-center justify-between gap-2">
                <CardTitle className="text-hd-body text-hd-primary dark:text-hd-text-primary font-bold">
                  {t("identity")}
                </CardTitle>
                <Badge variant="outline" className="gap-1">
                  <Lock className="h-3.5 w-3.5" />
                  {tr("lockedBadge")}
                </Badge>
              </div>
            </CardHeader>
            <CardContent>
              {organization ? (
                <div className="space-y-2">
                  <div className="flex flex-wrap items-center gap-2">
                    <strong>
                      <bdi>{organization.name}</bdi>
                    </strong>
                    <StatusChip
                      domain="clinic-hospital-status"
                      value={organization.status}
                    />
                  </div>
                  <p className="text-hd-small">
                    {t("orgId")}{" "}
                    <bdi className="font-mono text-xs break-all">{organization.id}</bdi>
                  </p>
                  <p className="text-hd-small">
                    {t("role")}{" "}
                    <bdi>
                      {descriptor.has(organization.role)
                        ? descriptor(organization.role)
                        : descriptor("unknown")}
                    </bdi>
                  </p>
                  {organization.typeCode && (
                    <p className="text-hd-small">
                      {tr("missingFieldLabels.organization_type")}:{" "}
                      <bdi>
                        {descriptor.has(organization.typeCode)
                          ? descriptor(organization.typeCode)
                          : organization.typeCode}
                      </bdi>
                    </p>
                  )}
                </div>
              ) : (
                <EmptyState>{t("noOrganization")}</EmptyState>
              )}
            </CardContent>
          </Card>

          <ContactVerificationCard user={user} onUpdated={loadProfile} />

          <LockedChangeRequestsCard role="org_staff" />
        </div>
      )}
    </div>
  );
}
