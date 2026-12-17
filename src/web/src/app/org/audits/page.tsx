"use client";

import { Select } from "@/components/ui/auth-fields";

import { useLocale, useTranslations } from "next-intl";
import {
  EmptyState,
  ErrorState,
  LoadingSkeleton,
  PageHeader,
} from "@/components/ui/states";
import { formatDate, formatVitalValue } from "@/lib/display-formats";
import { useAlert } from "@/components/ui/alert-system";
import { useEffect, useState } from "react";
import {
  ShieldCheck,
  RefreshCw,
  AlertCircle,
  FlaskConical,
  Stethoscope,
  EyeOff,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { StatusChip } from "@/components/ui/status-chip";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  doctorService,
  SharedPatientItem,
  SharedPatientSummary,
} from "@/features/doctor/doctor-service";
import { ApiError, getUserFacingErrorMessage } from "@/lib/api-client";

export default function OrganizationSharedPatientsPage() {
  const clinical = useTranslations("clinical");
  const { success: announceSuccess } = useAlert();
  const t = useTranslations("sharedPatients");
  const locale = useLocale();
  const dataType = useTranslations("consentDataTypes");
  const [patients, setPatients] = useState<SharedPatientItem[]>([]);
  const [selectedId, setSelectedId] = useState<string>("");
  const [summary, setSummary] = useState<SharedPatientSummary | null>(null);
  const [loading, setLoading] = useState(true);
  const [summaryRevision, setSummaryRevision] = useState(0);
  const [summaryError, setSummaryError] = useState<string | null>(null);
  const [summaryLoading, setSummaryLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [writeError, setWriteError] = useState<string | null>(null);

  // Add Lab Result form state (UC-09)
  const [obsCategory, setObsCategory] = useState<"laboratory" | "vital-signs">(
    "laboratory"
  );
  const [obsCode, setObsCode] = useState("718-7");
  const [obsDisplay, setObsDisplay] = useState("Hemoglobin");
  const [obsValue, setObsValue] = useState("");
  const [obsUnit, setObsUnit] = useState("g/dL");
  const [obsSubmitting, setObsSubmitting] = useState(false);
  const [obsFieldError, setObsFieldError] = useState<string | null>(null);

  // Add Diagnosis form state (UC-09)
  const [condCode, setCondCode] = useState("E11.9");
  const [condDisplay, setCondDisplay] = useState("");
  const [condStatus, setCondStatus] = useState("active");
  const [condSubmitting, setCondSubmitting] = useState(false);
  const [condFieldError, setCondFieldError] = useState<string | null>(null);

  const loadSharedPatients = async () => {
    setLoading(true);
    setError(null);
    try {
      const list = await doctorService.getSharedPatients();
      setPatients(list);
      if (list.length > 0 && !list.some((p) => p.patientId === selectedId)) {
        setSummary(null);
        setSummaryError(null);
        setSummaryLoading(true);
        setSelectedId(list[0].patientId);
      } else if (list.length === 0) {
        setSelectedId("");
        setSummary(null);
      }
    } catch (err) {
      if (err instanceof ApiError && err.statusCode === 403) {
        setError(getUserFacingErrorMessage(err));
      } else {
        setError(getUserFacingErrorMessage(err));
      }
      setPatients([]);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    let active = true;
    doctorService
      .getSharedPatients()
      .then((list) => {
        if (!active) return;
        setError(null);
        setPatients(list);
        if (list.length > 0) {
          setSelectedId((prev) =>
            prev && list.some((p) => p.patientId === prev) ? prev : list[0].patientId
          );
        } else {
          setSelectedId("");
          setSummary(null);
        }
      })
      .catch((err) => {
        if (!active) return;
        if (err instanceof ApiError && err.statusCode === 403) {
          setError(getUserFacingErrorMessage(err));
        } else {
          setError(getUserFacingErrorMessage(err));
        }
        setPatients([]);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const selectedPatient = patients.find((p) => p.patientId === selectedId) ?? null;
  const hasReadConsent = Boolean(selectedPatient?.accessTypes.includes("read"));
  const hasWriteConsent = Boolean(selectedPatient?.accessTypes.includes("write"));

  const selectedPatientId = selectedPatient?.patientId;

  useEffect(() => {
    if (!selectedPatientId || !hasReadConsent) {
      return;
    }

    let active = true;
    doctorService
      .getSharedPatientSummary(selectedPatientId)
      .then((res) => {
        if (!active) return;
        setWriteError(null);
        setSummary(res);
      })
      .catch((err) => {
        if (!active) return;
        setSummaryError(getUserFacingErrorMessage(err));
        setSummary(null);
      })
      .finally(() => {
        if (active) setSummaryLoading(false);
      });

    return () => {
      active = false;
    };
  }, [selectedPatientId, hasReadConsent, summaryRevision]);

  function reloadSummary() {
    setSummary(null);
    setSummaryError(null);
    setSummaryLoading(true);
    setSummaryRevision((previous) => previous + 1);
  }

  const handleCreateObservation = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedPatient) return;
    setObsFieldError(null);
    setWriteError(null);

    if (!obsCode.trim() || !obsDisplay.trim() || !obsValue.trim()) {
      setObsFieldError(clinical("observationRequired"));
      return;
    }
    const numericVal = Number(obsValue);
    if (Number.isNaN(numericVal)) {
      setObsFieldError(clinical("observationNumeric"));
      return;
    }

    setObsSubmitting(true);
    try {
      await doctorService.createSharedObservation(selectedPatient.patientId, {
        category: obsCategory,
        code: obsCode.trim(),
        codeSystem: "http://loinc.org",
        codeDisplay: obsDisplay.trim(),
        valueNumeric: numericVal,
        unit: obsUnit.trim() || undefined,
        unitCode: obsUnit.trim() || undefined,
        status: "final",
      });
      announceSuccess(clinical("observationSaved"));
      setObsValue("");
      reloadSummary();
    } catch (err) {
      if (err instanceof ApiError && err.statusCode === 403) {
        setWriteError(getUserFacingErrorMessage(err));
      } else {
        setWriteError(getUserFacingErrorMessage(err, clinical("observationFailed")));
      }
    } finally {
      setObsSubmitting(false);
    }
  };

  const handleCreateCondition = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedPatient) return;
    setCondFieldError(null);
    setWriteError(null);

    if (!condCode.trim() || !condDisplay.trim()) {
      setCondFieldError(clinical("diagnosisRequired"));
      return;
    }

    setCondSubmitting(true);
    try {
      await doctorService.createSharedCondition(selectedPatient.patientId, {
        code: condCode.trim(),
        codeSystem: "http://hl7.org/fhir/sid/icd-10",
        codeDisplay: condDisplay.trim(),
        clinicalStatus: condStatus,
      });
      announceSuccess(clinical("diagnosisSaved"));
      setCondDisplay("");
      reloadSummary();
    } catch (err) {
      if (err instanceof ApiError && err.statusCode === 403) {
        setWriteError(getUserFacingErrorMessage(err));
      } else {
        setWriteError(getUserFacingErrorMessage(err, clinical("diagnosisFailed")));
      }
    } finally {
      setCondSubmitting(false);
    }
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("audits")}
        description={t("auditsDescription")}
        action={
          <Button
            variant="outline"
            onClick={() => void loadSharedPatients()}
            disabled={loading}
          >
            <RefreshCw
              aria-hidden="true"
              className={loading ? "size-4 animate-spin" : "size-4"}
            />
            {t("refresh")}
          </Button>
        }
      />

      {error && <ErrorState retry={() => void loadSharedPatients()}>{error}</ErrorState>}

      {writeError && (
        <div
          role="alert"
          className="rounded-hd-large border-hd-border bg-hd-danger-background text-hd-caption text-hd-danger flex items-center gap-2 border px-4 py-3"
        >
          <AlertCircle className="h-4 w-4 shrink-0" />
          <span>{writeError}</span>
        </div>
      )}

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
        {/* Shared Patients List */}
        <Card className="lg:col-span-1">
          <CardHeader>
            <CardTitle className="text-hd-body text-hd-primary dark:text-hd-text-primary font-bold">
              {t("list", { count: String(patients.length) })}
            </CardTitle>
          </CardHeader>
          <CardContent className="space-y-2">
            {loading ? (
              <LoadingSkeleton />
            ) : patients.length === 0 ? (
              error ? null : (
                <EmptyState>{t("facilityEmpty")}</EmptyState>
              )
            ) : (
              patients.map((p) => {
                const name =
                  [p.givenName, p.familyName].filter(Boolean).join(" ").trim() ||
                  p.patientReference;
                const active = p.patientId === selectedId;
                return (
                  <button
                    aria-pressed={p.patientId === selectedId}
                    key={p.patientId}
                    type="button"
                    onClick={() => {
                      setSelectedId(p.patientId);
                      reloadSummary();
                    }}
                    className={`rounded-hd-large min-h-hd-target flex w-full flex-col items-stretch border p-3 text-start transition-colors ${
                      active
                        ? "border-hd-secondary bg-hd-secondary/5"
                        : "border-hd-border hover:bg-hd-surface-muted"
                    }`}
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
                        {name}
                      </span>
                      <div className="flex gap-1">
                        {p.accessTypes.map((at) => (
                          <StatusChip key={at} domain="consent-access" value={at} />
                        ))}
                      </div>
                    </div>
                    <div className="text-hd-caption text-hd-text-secondary mt-1 flex flex-wrap gap-1">
                      {p.gender && <span className="capitalize">{p.gender}</span>}
                      {typeof p.age === "number" && (
                        <span>{t("age", { age: String(p.age) })}</span>
                      )}
                      <span>
                        {t("expires", { date: formatDate(p.expiresAt, locale) })}
                      </span>
                    </div>
                    <div className="mt-1.5 flex flex-wrap gap-1">
                      {p.dataTypes.map((dt) => (
                        <Badge key={dt} variant="primary" className="text-hd-caption">
                          {dataType.has(dt) ? dataType(dt) : dt}
                        </Badge>
                      ))}
                    </div>
                  </button>
                );
              })
            )}
          </CardContent>
        </Card>

        {/* Consented Summary & Write Forms */}
        <div className="space-y-6 lg:col-span-2">
          {!selectedPatient ? (
            <Card>
              <CardContent className="text-hd-small text-hd-text-secondary py-12 text-center">
                {t("selectPatient")}
              </CardContent>
            </Card>
          ) : (
            <>
              {/* Read Consent Summary */}
              {hasReadConsent ? (
                <Card>
                  <CardHeader>
                    <CardTitle className="text-hd-body flex items-center gap-2 font-bold">
                      <ShieldCheck className="text-hd-secondary h-4 w-4" />
                      {t("summary")}
                    </CardTitle>
                  </CardHeader>
                  <CardContent className="text-hd-caption">
                    {summaryLoading ? (
                      <LoadingSkeleton />
                    ) : summaryError ? (
                      <ErrorState retry={reloadSummary}>{summaryError}</ErrorState>
                    ) : !summary ? (
                      <EmptyState>{t("noSummary")}</EmptyState>
                    ) : (
                      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                        <div className="rounded-hd-field border p-3">
                          <div className="font-bold">
                            {t("allergies", { count: String(summary.allergies.length) })}
                          </div>
                          {summary.allergies.map((a) => (
                            <div key={a.id} className="text-hd-text-secondary mt-1">
                              {a.substanceDisplay || a.substanceCode}
                            </div>
                          ))}
                        </div>
                        <div className="rounded-hd-field border p-3">
                          <div className="font-bold">
                            {t("conditions", {
                              count: String(summary.activeConditions.length),
                            })}
                          </div>
                          {summary.activeConditions.map((c) => (
                            <div key={c.id} className="text-hd-text-secondary mt-1">
                              {c.codeDisplay || c.code}
                            </div>
                          ))}
                        </div>
                        <div className="rounded-hd-field border p-3 sm:col-span-2">
                          <div className="font-bold">
                            {t("vitals", { count: String(summary.latestVitals.length) })}
                          </div>
                          {summary.latestVitals.map((v) => (
                            <div
                              key={v.id}
                              className="text-hd-text-secondary mt-1 flex justify-between"
                            >
                              <span>{v.codeDisplay || v.code}</span>
                              <span className="font-mono font-semibold" dir="ltr">
                                {formatVitalValue(v)}
                              </span>
                            </div>
                          ))}
                        </div>
                      </div>
                    )}
                  </CardContent>
                </Card>
              ) : (
                <Card>
                  <CardContent className="text-hd-caption text-hd-text-secondary flex items-center gap-3 py-5">
                    <EyeOff className="text-hd-warning h-5 w-5 shrink-0" />
                    <span>
                      <strong>{t("writeOnly")}</strong> {t("writeOnlyDescription")}
                    </span>
                  </CardContent>
                </Card>
              )}

              {/* Write Consent Forms */}
              {hasWriteConsent && (
                <div className="grid grid-cols-1 gap-6 md:grid-cols-2">
                  <Card>
                    <CardHeader>
                      <CardTitle className="text-hd-small flex items-center gap-2 font-bold">
                        <FlaskConical className="text-hd-secondary h-4 w-4" />
                        {t("observationTitle")}
                      </CardTitle>
                    </CardHeader>
                    <CardContent>
                      <form
                        onSubmit={(e) => void handleCreateObservation(e)}
                        className="space-y-3"
                      >
                        <div className="space-y-1">
                          <Label htmlFor="obs-category">{t("category")}</Label>
                          <Select
                            id="obs-category"
                            value={obsCategory}
                            onChange={(e) =>
                              setObsCategory(
                                e.target.value as "laboratory" | "vital-signs"
                              )
                            }
                            className="rounded-hd-field border-hd-border text-hd-caption bg-hd-surface-muted h-9 w-full border px-3"
                          >
                            <option value="laboratory">{t("laboratory")}</option>
                            <option value="vital-signs">{t("vitalSigns")}</option>
                          </Select>
                        </div>
                        <div className="grid grid-cols-2 gap-2">
                          <div className="space-y-1">
                            <Label htmlFor="obs-code">{t("loinc")}</Label>
                            <Input
                              id="obs-code"
                              value={obsCode}
                              onChange={(e) => setObsCode(e.target.value)}
                              placeholder="718-7"
                            />
                          </div>
                          <div className="space-y-1">
                            <Label htmlFor="obs-unit">{t("unit")}</Label>
                            <Input
                              id="obs-unit"
                              value={obsUnit}
                              onChange={(e) => setObsUnit(e.target.value)}
                              placeholder="g/dL"
                            />
                          </div>
                        </div>
                        <div className="space-y-1">
                          <Label htmlFor="obs-display">{t("observationName")}</Label>
                          <Input
                            id="obs-display"
                            value={obsDisplay}
                            onChange={(e) => setObsDisplay(e.target.value)}
                            placeholder={t("hemoglobin")}
                          />
                        </div>
                        <div className="space-y-1">
                          <Label htmlFor="obs-value">{t("numericResult")}</Label>
                          <Input
                            id="obs-value"
                            type="number"
                            step="any"
                            value={obsValue}
                            onChange={(e) => setObsValue(e.target.value)}
                            placeholder="13.8"
                          />
                        </div>
                        {obsFieldError && (
                          <p className="text-hd-caption text-hd-danger">
                            {obsFieldError}
                          </p>
                        )}
                        <Button type="submit" disabled={obsSubmitting} className="w-full">
                          {obsSubmitting ? t("adding") : t("addResult")}
                        </Button>
                      </form>
                    </CardContent>
                  </Card>

                  <Card>
                    <CardHeader>
                      <CardTitle className="text-hd-small flex items-center gap-2 font-bold">
                        <Stethoscope className="text-hd-secondary h-4 w-4" />
                        {t("diagnosisTitle")}
                      </CardTitle>
                    </CardHeader>
                    <CardContent>
                      <form
                        onSubmit={(e) => void handleCreateCondition(e)}
                        className="space-y-3"
                      >
                        <div className="space-y-1">
                          <Label htmlFor="cond-code">{t("icd")}</Label>
                          <Input
                            id="cond-code"
                            value={condCode}
                            onChange={(e) => setCondCode(e.target.value)}
                            placeholder="E11.9"
                          />
                        </div>
                        <div className="space-y-1">
                          <Label htmlFor="cond-display">{t("diagnosisName")}</Label>
                          <Input
                            id="cond-display"
                            value={condDisplay}
                            onChange={(e) => setCondDisplay(e.target.value)}
                            placeholder={t("diabetes")}
                          />
                        </div>
                        <div className="space-y-1">
                          <Label htmlFor="cond-status">{t("clinicalStatus")}</Label>
                          <Select
                            id="cond-status"
                            value={condStatus}
                            onChange={(e) => setCondStatus(e.target.value)}
                            className="rounded-hd-field border-hd-border text-hd-caption bg-hd-surface-muted h-9 w-full border px-3"
                          >
                            <option value="active">{t("active")}</option>
                            <option value="remission">{t("remission")}</option>
                            <option value="resolved">{t("resolved")}</option>
                          </Select>
                        </div>
                        {condFieldError && (
                          <p className="text-hd-caption text-hd-danger">
                            {condFieldError}
                          </p>
                        )}
                        <Button
                          type="submit"
                          disabled={condSubmitting}
                          className="w-full"
                        >
                          {condSubmitting ? t("adding") : t("addDiagnosis")}
                        </Button>
                      </form>
                    </CardContent>
                  </Card>
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
}
