"use client";

import { useTranslations } from "next-intl";
import { ResourcePanel } from "@/components/portal/ResourcePanel";
import { EmptyState, PageHeader } from "@/components/ui/states";
import { StatusChip } from "@/components/ui/status-chip";
import { doctorService } from "@/features/doctor/doctor-service";

export default function OrganizationStaffPage() {
  const descriptor = useTranslations("descriptors");
  const t = useTranslations("clinical");
  return (
    <div className="space-y-6">
      <PageHeader title={t("staff")} description={t("staffDescription")} />
      <ResourcePanel
        title={t("identity")}
        load={doctorService.getProfile}
        render={(user) =>
          user.organizations?.length ? (
            <ul className="divide-hd-border divide-y">
              {user.organizations.map((org) => (
                <li key={org.id} className="space-y-2 py-4">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <strong>
                      <bdi>{org.name}</bdi>
                    </strong>
                    <StatusChip domain="clinic-hospital-status" value={org.status} />
                  </div>
                  <p>
                    {t("facilityType")}{" "}
                    <bdi>
                      {org.typeCode && descriptor.has(org.typeCode)
                        ? descriptor(org.typeCode)
                        : t("notProvided")}
                    </bdi>
                  </p>
                  <p>
                    {t("role")}{" "}
                    <bdi>
                      {descriptor.has(org.role)
                        ? descriptor(org.role)
                        : descriptor("unknown")}
                    </bdi>
                  </p>
                </li>
              ))}
            </ul>
          ) : (
            <EmptyState>{t("noMembership")}</EmptyState>
          )
        }
      />
    </div>
  );
}
