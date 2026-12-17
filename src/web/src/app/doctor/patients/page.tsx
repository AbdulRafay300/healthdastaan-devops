"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { Users } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader } from "@/components/ui/card";
import { StatusChip } from "@/components/ui/status-chip";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import {
  EmptyState,
  ErrorState,
  LoadingSkeleton,
  PageHeader,
} from "@/components/ui/states";
import { doctorService, type SharedPatientItem } from "@/features/doctor/doctor-service";
import { ApiError, getErrorReferenceLabel } from "@/lib/api-client";
import { errorMessage } from "@/lib/error-message";
import { formatDate } from "@/lib/display-formats";

type Roster =
  | { status: "loading" }
  | { status: "ready"; patients: SharedPatientItem[] }
  | { status: "error"; error: unknown };

export default function DoctorPatientsPage() {
  const locale = useLocale();
  const dataType = useTranslations("consentDataTypes");
  const t = useTranslations("sharedPatients");
  const clinical = useTranslations("clinical");
  const ws = useTranslations("workspace");
  const [roster, setRoster] = useState<Roster>({ status: "loading" });
  const [search, setSearch] = useState("");
  const [request, setRequest] = useState(0);

  useEffect(() => {
    let active = true;
    doctorService.getSharedPatients().then(
      (patients) => {
        if (active) setRoster({ status: "ready", patients });
      },
      (error: unknown) => {
        if (active) setRoster({ status: "error", error });
      }
    );
    return () => {
      active = false;
    };
  }, [request]);

  function refresh() {
    setRoster({ status: "loading" });
    setRequest((previous) => previous + 1);
  }

  const query = search.trim().toLocaleLowerCase(locale);
  const filtered =
    roster.status === "ready"
      ? roster.patients.filter((patient) =>
          [patient.givenName, patient.familyName, patient.patientId, ...patient.dataTypes]
            .filter(Boolean)
            .join(" ")
            .toLocaleLowerCase(locale)
            .includes(query)
        )
      : [];

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("roster")}
        description={t("rosterDescription")}
        action={
          <Button
            variant="outline"
            onClick={refresh}
            disabled={roster.status === "loading"}
          >
            {t("refresh")}
          </Button>
        }
      />
      {roster.status === "loading" && <LoadingSkeleton />}
      {roster.status === "error" && (
        <ErrorState retry={refresh}>
          <div className="space-y-1">
            <p>
              {roster.error instanceof ApiError
                ? roster.error.statusCode === 403
                  ? t("accessDenied")
                  : errorMessage(roster.error.errorCode, locale)
                : t("loadError")}
            </p>
            {getErrorReferenceLabel(roster.error, locale) && (
              <p className="text-hd-caption opacity-90">
                {getErrorReferenceLabel(roster.error, locale)}
              </p>
            )}
          </div>
        </ErrorState>
      )}
      {roster.status === "ready" && (
        <Card>
          <CardHeader>
            <label htmlFor="patient-search" className="text-hd-label font-semibold">
              {t("search")}
            </label>
            <Input
              id="patient-search"
              type="search"
              placeholder={clinical("searchPatientsPlaceholder")}
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
          </CardHeader>
          <CardContent>
            {filtered.length === 0 ? (
              <EmptyState
                icon={<Users className="h-6 w-6" />}
                action={
                  query ? (
                    <Button variant="outline" onClick={() => setSearch("")}>
                      {ws("clearFilters")}
                    </Button>
                  ) : undefined
                }
              >
                {query ? t("noMatches") : t("empty")}
              </EmptyState>
            ) : (
              <ul className="divide-hd-border divide-y">
                {filtered.map((patient) => {
                  const name =
                    [patient.givenName, patient.familyName].filter(Boolean).join(" ") ||
                    patient.patientReference;
                  return (
                    <li
                      key={patient.patientId}
                      className="flex flex-wrap items-center justify-between gap-3 py-4"
                    >
                      <div className="min-w-0 space-y-1 break-words">
                        <h2 className="font-semibold">
                          <bdi>{name}</bdi>
                        </h2>
                        <div className="flex flex-wrap gap-2">
                          {patient.gender && (
                            <Badge variant="outline">
                              {t.has(patient.gender) ? t(patient.gender) : patient.gender}
                            </Badge>
                          )}
                          {patient.accessTypes.map((access) => (
                            <StatusChip
                              key={access}
                              domain="consent-access"
                              value={access}
                            />
                          ))}
                        </div>
                        <p className="text-hd-small text-hd-text-secondary">
                          {typeof patient.age === "number" && (
                            <>{t("age", { age: String(patient.age) })} · </>
                          )}
                          {t("expires", { date: formatDate(patient.expiresAt, locale) })}
                        </p>
                        <p className="text-hd-caption text-hd-text-secondary">
                          {t("scopes")}:{" "}
                          <bdi>
                            {patient.dataTypes
                              .map((type) => (dataType.has(type) ? dataType(type) : type))
                              .join(", ")}
                          </bdi>
                        </p>
                      </div>
                      {patient.accessTypes.includes("read") ? (
                        <Link
                          className="min-h-hd-target rounded-hd-field border-hd-border text-hd-small text-hd-primary inline-flex items-center border px-3 font-semibold"
                          href={`/doctor/records?patientId=${encodeURIComponent(patient.patientId)}`}
                        >
                          {t("view")}
                        </Link>
                      ) : (
                        <span className="text-hd-small text-hd-text-secondary">
                          {t("writeOnly")}
                        </span>
                      )}
                    </li>
                  );
                })}
              </ul>
            )}
          </CardContent>
        </Card>
      )}
    </div>
  );
}
