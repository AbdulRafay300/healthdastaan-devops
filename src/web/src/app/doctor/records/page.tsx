"use client";

import { useEffect, useMemo, useState } from "react";
import {
  Activity,
  AlertTriangle,
  Download,
  Edit3,
  Eye,
  FileText,
  History,
  Pill,
  Plus,
  RefreshCw,
  ShieldCheck,
  Stethoscope,
  X,
} from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { Select } from "@/components/ui/auth-fields";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Modal } from "@/components/ui/modal";
import {
  EmptyState,
  ErrorState,
  LoadingSkeleton,
  PageHeader,
} from "@/components/ui/states";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { useAlert } from "@/components/ui/alert-system";
import { CorrectionInboxPanel } from "@/components/clinical/CorrectionInboxPanel";
import {
  formatDate,
  formatPakistanDateTime,
  formatVitalValue,
} from "@/lib/display-formats";
import {
  doctorService,
  FhirBundleEntry,
  SharedDocumentItem,
  SharedPatientItem,
  SharedPatientSummary,
} from "@/features/doctor/doctor-service";
import {
  clinicalRecordsService,
  type RecordVersionHistoryItem,
  type SupportedRecordType,
} from "@/features/clinical/clinical-records-service";
import {
  FALLBACK_PRACTITIONER_CATEGORIES,
  referenceService,
  type PractitionerCategoryReference,
} from "@/features/reference/reference-service";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";

export default function DoctorRecordsPage() {
  const locale = useLocale();
  const dataType = useTranslations("consentDataTypes");
  const shared = useTranslations("sharedPatients");
  const descriptor = useTranslations("descriptors");
  const t = useTranslations("clinical");
  const tr = useTranslations("refinement");
  const { success: announceSuccess, error: announceError } = useAlert();

  const [summaryRevision, setSummaryRevision] = useState(0);
  const [docsRevision, setDocsRevision] = useState(0);
  const [fhirRevision, setFhirRevision] = useState(0);
  const [rosterRevision, setRosterRevision] = useState(0);

  const [patients, setPatients] = useState<SharedPatientItem[]>([]);
  const [selectedPatientId, setSelectedPatientId] = useState<string>("");
  const [summary, setSummary] = useState<SharedPatientSummary | null>(null);
  const [sharedDocuments, setSharedDocuments] = useState<SharedDocumentItem[]>([]);
  const [documentsError, setDocumentsError] = useState<string | null>(null);
  const [previewDoc, setPreviewDoc] = useState<SharedDocumentItem | null>(null);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const [previewMime, setPreviewMime] = useState<string>("");
  const [previewLoading, setPreviewLoading] = useState(false);
  const [previewError, setPreviewError] = useState<string | null>(null);
  const [fhirError, setFhirError] = useState<string | null>(null);
  const [fhirEntries, setFhirEntries] = useState<FhirBundleEntry[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);
  const [inspectEntry, setInspectEntry] = useState<FhirBundleEntry | null>(null);

  // Practitioner capabilities from /v1/auth/me + /v1/reference/practitioner-categories
  const [capabilities, setCapabilities] = useState<{
    canPrescribeMedicines: boolean;
    canOrderLabTests: boolean;
    canRecordDiagnoses: boolean;
    canWriteClinicalNotes: boolean;
  }>({
    canPrescribeMedicines: true,
    canOrderLabTests: true,
    canRecordDiagnoses: true,
    canWriteClinicalNotes: true,
  });

  // Record history modal
  const [historyTarget, setHistoryTarget] = useState<{
    recordType: SupportedRecordType;
    recordId: string;
  } | null>(null);
  const [historyItems, setHistoryItems] = useState<RecordVersionHistoryItem[]>([]);
  const [historyLoading, setHistoryLoading] = useState(false);
  const [historyError, setHistoryError] = useState<string | null>(null);

  // Clinician-authored clinical note / encounter & prescription modals
  const [encounterModal, setEncounterModal] = useState<"create" | "amend" | null>(null);
  const [encounterTargetId, setEncounterTargetId] = useState("");
  const [encounterReason, setEncounterReason] = useState("");
  const [encounterBusy, setEncounterBusy] = useState(false);
  const [encounterError, setEncounterError] = useState<string | null>(null);

  const [rxModal, setRxModal] = useState<{
    mode: "create" | "amend";
    id?: string;
  } | null>(null);
  const [rxCode, setRxCode] = useState("313782");
  const [rxDisplay, setRxDisplay] = useState("");
  const [rxDosage, setRxDosage] = useState("");
  const [rxStatus, setRxStatus] = useState<
    "active" | "completed" | "stopped" | "cancelled"
  >("active");
  const [rxBusy, setRxBusy] = useState(false);
  const [rxError, setRxError] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    Promise.all([
      doctorService.getProfile().catch(() => null),
      referenceService
        .getPractitionerCategories()
        .catch(() => [] as PractitionerCategoryReference[]),
    ]).then(([me, cats]) => {
      if (!active || !me?.practitioner?.category) return;
      const catCode = me.practitioner.category;
      const found =
        cats.find((c) => c.code === catCode) ??
        FALLBACK_PRACTITIONER_CATEGORIES.find((c) => c.code === catCode);
      if (found) {
        setCapabilities({
          canPrescribeMedicines: found.canPrescribeMedicines,
          canOrderLabTests: found.canOrderLabTests,
          canRecordDiagnoses: found.canRecordDiagnoses,
          canWriteClinicalNotes: found.canWriteClinicalNotes,
        });
      }
    });
    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    let active = true;
    const requestedId = new URLSearchParams(window.location.search).get("patientId");
    doctorService
      .getSharedPatients()
      .then((list) => {
        if (!active) return;
        setPatients(list);
        const initial =
          list.find((patient) => patient.patientId === requestedId) ??
          list.find((patient) => patient.accessTypes.includes("read")) ??
          list[0];
        setSelectedPatientId(initial?.patientId ?? "");
        if (!initial) setLoading(false);
      })
      .catch((cause: unknown) => {
        if (!active) return;
        setError(getUserFacingErrorMessage(cause));
        setErrorRef(getErrorReferenceLabel(cause, locale));
        setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [rosterRevision, locale]);

  const selectedPatient = patients.find((p) => p.patientId === selectedPatientId);
  const hasDocumentConsent = Boolean(
    selectedPatient?.dataTypes.includes("documents") ||
    selectedPatient?.dataTypes.includes("all")
  );
  const hasWriteAccess = Boolean(selectedPatient?.accessTypes.includes("write"));
  const hasReadAccess = Boolean(selectedPatient?.accessTypes.includes("read"));
  const isWriteOnlyPatient = Boolean(selectedPatient && hasWriteAccess && !hasReadAccess);

  useEffect(() => {
    return () => {
      if (previewUrl) URL.revokeObjectURL(previewUrl);
    };
  }, [previewUrl]);

  useEffect(() => {
    if (!selectedPatientId || isWriteOnlyPatient) return;
    let active = true;
    doctorService
      .getSharedPatientSummary(selectedPatientId)
      .then((data) => {
        if (active) setSummary(data);
      })
      .catch((cause: unknown) => {
        if (active) {
          setError(getUserFacingErrorMessage(cause));
          setErrorRef(getErrorReferenceLabel(cause, locale));
        }
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, [selectedPatientId, summaryRevision, locale, isWriteOnlyPatient]);

  useEffect(() => {
    if (!selectedPatientId || !hasDocumentConsent) return;
    let active = true;
    doctorService
      .getSharedPatientDocuments(selectedPatientId)
      .then((docs) => {
        if (active) {
          setDocumentsError(null);
          setSharedDocuments(docs);
        }
      })
      .catch((cause) => {
        if (active) setDocumentsError(getUserFacingErrorMessage(cause));
      });
    return () => {
      active = false;
    };
  }, [selectedPatientId, hasDocumentConsent, docsRevision, summaryRevision]);

  useEffect(() => {
    if (!selectedPatientId) return;
    let active = true;
    doctorService
      .getPatientFhirBundle(selectedPatientId)
      .then((bundle) => {
        if (active) {
          setFhirError(null);
          setFhirEntries(Array.isArray(bundle?.entry) ? bundle.entry : []);
        }
      })
      .catch((cause) => {
        if (active) setFhirError(getUserFacingErrorMessage(cause));
      });
    return () => {
      active = false;
    };
  }, [selectedPatientId, fhirRevision, summaryRevision]);

  const encounterEntries = useMemo(
    () =>
      fhirEntries.filter(
        (e) => e.resource?.resourceType === "Encounter" && e.resource?.id
      ),
    [fhirEntries]
  );

  function closeDocumentPreview() {
    setPreviewDoc(null);
    setPreviewError(null);
    setPreviewLoading(false);
    setPreviewUrl((prev) => {
      if (prev) URL.revokeObjectURL(prev);
      return null;
    });
    setPreviewMime("");
  }

  async function handleOpenDocument(doc: SharedDocumentItem, downloadOnly = false) {
    if (!selectedPatientId) return;
    const allowedMimes = new Set(["application/pdf", "image/jpeg", "image/png"]);
    const normalizedMime = (doc.contentType || "").toLowerCase();
    if (!downloadOnly && !allowedMimes.has(normalizedMime)) {
      setPreviewDoc(doc);
      setPreviewError(t("unsupportedDocumentType"));
      return;
    }

    if (!downloadOnly) {
      setPreviewDoc(doc);
      setPreviewError(null);
      setPreviewLoading(true);
      setPreviewUrl((prev) => {
        if (prev) URL.revokeObjectURL(prev);
        return null;
      });
    }

    try {
      const proxyUrl = doctorService.getSharedDocumentProxyUrl(
        selectedPatientId,
        doc.id,
        downloadOnly ? "attachment" : "inline"
      );
      const res = await fetch(proxyUrl, {
        credentials: "include",
        cache: "no-store",
      });
      if (!res.ok) {
        throw new Error(t("documentPreviewError"));
      }

      const blob = await res.blob();
      const objectUrl = URL.createObjectURL(blob);
      if (downloadOnly) {
        const anchor = document.createElement("a");
        anchor.href = objectUrl;
        anchor.download = doc.fileName || "document";
        document.body.appendChild(anchor);
        anchor.click();
        anchor.remove();
        setTimeout(() => URL.revokeObjectURL(objectUrl), 1000);
      } else {
        setPreviewMime(normalizedMime || blob.type || "application/pdf");
        setPreviewUrl(objectUrl);
      }
    } catch (cause) {
      setPreviewError(
        cause instanceof Error && cause.message
          ? cause.message
          : t("documentPreviewError")
      );
    } finally {
      if (!downloadOnly) setPreviewLoading(false);
    }
  }

  function reloadSummary(patientId = selectedPatientId) {
    setSelectedPatientId(patientId);
    setLoading(true);
    setError(null);
    setErrorRef(null);
    setDocumentsError(null);
    setSharedDocuments([]);
    closeDocumentPreview();
    setFhirError(null);
    setSummary(null);
    setFhirEntries([]);
    setInspectEntry(null);
    setSummaryRevision((previous) => previous + 1);
  }

  const openRecordHistory = async (recordType: SupportedRecordType, recordId: string) => {
    setHistoryTarget({ recordType, recordId });
    setHistoryLoading(true);
    setHistoryError(null);
    try {
      const list = await clinicalRecordsService.getRecordHistory(recordType, recordId);
      setHistoryItems(list);
    } catch (cause) {
      setHistoryItems([]);
      setHistoryError(getUserFacingErrorMessage(cause, tr("historyLoadFailed")));
    } finally {
      setHistoryLoading(false);
    }
  };

  const handleSaveEncounter = async (e: React.FormEvent) => {
    e.preventDefault();
    setEncounterBusy(true);
    setEncounterError(null);
    try {
      if (encounterModal === "create") {
        await clinicalRecordsService.createEncounter({
          status: "finished",
          encounterClass: "ambulatory",
          reason: encounterReason.trim(),
          periodStart: new Date().toISOString(),
        });
      } else if (encounterModal === "amend" && encounterTargetId) {
        await clinicalRecordsService.amendEncounter(encounterTargetId, {
          reason: encounterReason.trim(),
        });
      }
      announceSuccess(tr("amendSaved"));
      setEncounterModal(null);
      setEncounterReason("");
      reloadSummary();
    } catch (err) {
      const msg = getUserFacingErrorMessage(err);
      setEncounterError(msg);
      announceError(msg);
    } finally {
      setEncounterBusy(false);
    }
  };

  const handleSaveRx = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!rxModal) return;
    setRxBusy(true);
    setRxError(null);
    try {
      if (rxModal.mode === "create") {
        await clinicalRecordsService.createMedicationRequest({
          code: rxCode.trim(),
          codeDisplay: rxDisplay.trim(),
          dosageText: rxDosage.trim() || undefined,
          status: rxStatus,
        });
      } else if (rxModal.id) {
        await clinicalRecordsService.amendMedicationRequest(rxModal.id, {
          status: rxStatus,
          dosageText: rxDosage.trim() || undefined,
        });
      }
      announceSuccess(tr("amendSaved"));
      setRxModal(null);
      reloadSummary();
    } catch (err) {
      const msg = getUserFacingErrorMessage(err);
      setRxError(msg);
      announceError(msg);
    } finally {
      setRxBusy(false);
    }
  };

  const isEditedRecord = (rec: unknown) => {
    const r = rec as { status?: string; changeStatus?: string; version?: number };
    return (
      r.status === "amended" ||
      r.changeStatus === "amended" ||
      r.changeStatus === "edited" ||
      (typeof r.version === "number" && r.version > 1)
    );
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("records")}
        description={t("recordsDescription")}
        action={
          <div className="flex flex-wrap gap-2">
            {hasWriteAccess && capabilities.canWriteClinicalNotes && (
              <Button
                type="button"
                variant="outline"
                className="gap-1.5"
                onClick={() => {
                  setEncounterReason("");
                  setEncounterError(null);
                  setEncounterModal("create");
                }}
              >
                <Plus className="h-4 w-4" />
                {tr("createEncounter")}
              </Button>
            )}
            {hasWriteAccess && capabilities.canPrescribeMedicines && (
              <Button
                type="button"
                variant="outline"
                className="gap-1.5"
                onClick={() => {
                  setRxDisplay("");
                  setRxDosage("");
                  setRxStatus("active");
                  setRxError(null);
                  setRxModal({ mode: "create" });
                }}
              >
                <Plus className="h-4 w-4" />
                {tr("createPrescription")}
              </Button>
            )}
            <Button
              variant="outline"
              onClick={() => reloadSummary()}
              disabled={loading || !selectedPatientId}
            >
              <RefreshCw
                aria-hidden="true"
                className={loading ? "size-4 animate-spin" : "size-4"}
              />
              {t("refresh")}
            </Button>
          </div>
        }
      />

      <div className="rounded-hd-field border-hd-border bg-hd-surface-muted flex flex-wrap items-center gap-2 border p-3">
        <span className="text-hd-caption font-semibold">{tr("capabilitiesTitle")}:</span>
        {capabilities.canPrescribeMedicines && (
          <Badge variant="secondary">{tr("capabilityPrescribe")}</Badge>
        )}
        {capabilities.canRecordDiagnoses && (
          <Badge variant="secondary">{tr("capabilityDiagnose")}</Badge>
        )}
        {capabilities.canWriteClinicalNotes && (
          <Badge variant="secondary">{tr("capabilityNotes")}</Badge>
        )}
        {capabilities.canOrderLabTests && (
          <Badge variant="secondary">{tr("capabilityLab")}</Badge>
        )}
      </div>

      {error && (
        <ErrorState
          retry={() => {
            if (selectedPatientId) reloadSummary();
            else {
              setError(null);
              setLoading(true);
              setRosterRevision((previous) => previous + 1);
            }
          }}
        >
          <div className="space-y-1">
            <p>{error}</p>
            {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
          </div>
        </ErrorState>
      )}

      <Card>
        <CardHeader className="pb-3">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div className="flex flex-col gap-2 sm:flex-row sm:items-center">
              <label
                htmlFor="doctor-patient-select"
                className="text-hd-caption text-hd-primary dark:text-hd-text-primary font-semibold"
              >
                {t("patient")}
              </label>
              <Select
                id="doctor-patient-select"
                value={selectedPatientId}
                onChange={(e) => reloadSummary(e.target.value)}
                className="rounded-hd-field border-hd-border text-hd-caption text-hd-primary dark:text-hd-text-primary bg-hd-surface-muted min-h-hd-target border px-3"
              >
                {patients.length === 0 ? (
                  <option value="">{t("noPatients")}</option>
                ) : (
                  patients.map((p) => {
                    const name =
                      [p.givenName, p.familyName].filter(Boolean).join(" ").trim() ||
                      p.patientReference;
                    return (
                      <option key={p.patientId} value={p.patientId}>
                        {name}
                      </option>
                    );
                  })
                )}
              </Select>
            </div>

            {selectedPatient && (
              <div className="text-hd-caption flex flex-wrap items-center gap-1.5">
                <ShieldCheck className="text-hd-secondary h-3.5 w-3.5" />
                {selectedPatient.dataTypes.map((dt) => (
                  <Badge key={dt} variant="primary" className="text-hd-caption">
                    {dataType.has(dt) ? dataType(dt) : dt}
                  </Badge>
                ))}
                <span className="text-hd-caption text-hd-text-secondary ms-1">
                  {shared("expires", {
                    date: formatDate(selectedPatient.expiresAt, locale),
                  })}
                </span>
              </div>
            )}
          </div>
        </CardHeader>

        <CardContent>
          {isWriteOnlyPatient ? (
            <EmptyState>{shared("writeOnlyDescription")}</EmptyState>
          ) : loading ? (
            <LoadingSkeleton />
          ) : !summary ? (
            error ? null : (
              <EmptyState>{t("noData")}</EmptyState>
            )
          ) : (
            <div className="space-y-6">
              <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
                <Card>
                  <CardHeader className="pb-2">
                    <CardTitle className="text-hd-small flex items-center gap-2 font-bold">
                      <AlertTriangle className="text-hd-warning h-4 w-4" />
                      {shared("allergies", { count: String(summary.allergies.length) })}
                    </CardTitle>
                  </CardHeader>
                  <CardContent className="text-hd-caption space-y-2">
                    {summary.allergies.length === 0 ? (
                      <p className="text-hd-text-secondary">{t("noAllergies")}</p>
                    ) : (
                      summary.allergies.map((a) => (
                        <div
                          key={a.id}
                          className="rounded-hd-field border-hd-border space-y-1.5 border p-2.5"
                        >
                          <div className="flex flex-wrap items-center justify-between gap-2">
                            <span className="text-hd-primary dark:text-hd-text-primary font-semibold">
                              {a.substanceDisplay ||
                                a.substanceCode ||
                                t("allergyFallback")}
                            </span>
                            {isEditedRecord(a) && (
                              <Badge variant="outline">{tr("editedBadge")}</Badge>
                            )}
                          </div>
                          <div className="text-hd-caption text-hd-text-secondary">
                            {[a.category, a.criticality, a.severity, a.reaction]
                              .filter(Boolean)
                              .join(" • ")}
                          </div>
                          <Button
                            type="button"
                            variant="outline"
                            onClick={() => void openRecordHistory("allergy", a.id)}
                            className="gap-1"
                          >
                            <History className="h-3.5 w-3.5" />
                            {tr("historyButton")}
                          </Button>
                        </div>
                      ))
                    )}
                  </CardContent>
                </Card>

                <Card>
                  <CardHeader className="pb-2">
                    <CardTitle className="text-hd-small flex items-center gap-2 font-bold">
                      <Stethoscope className="text-hd-secondary h-4 w-4" />
                      {shared("conditions", {
                        count: String(summary.activeConditions.length),
                      })}
                    </CardTitle>
                  </CardHeader>
                  <CardContent className="text-hd-caption space-y-2">
                    {summary.activeConditions.length === 0 ? (
                      <p className="text-hd-text-secondary">{t("noConditions")}</p>
                    ) : (
                      summary.activeConditions.map((c) => (
                        <div
                          key={c.id}
                          className="rounded-hd-field border-hd-border space-y-1.5 border p-2.5"
                        >
                          <div className="flex flex-wrap items-center justify-between gap-2">
                            <span className="text-hd-primary dark:text-hd-text-primary font-semibold">
                              {c.codeDisplay || c.code}
                            </span>
                            {isEditedRecord(c) && (
                              <Badge variant="outline">{tr("editedBadge")}</Badge>
                            )}
                          </div>
                          <div className="text-hd-caption text-hd-text-secondary">
                            {t("clinicalStatus")}{" "}
                            {c.clinicalStatus && descriptor.has(c.clinicalStatus)
                              ? descriptor(c.clinicalStatus)
                              : descriptor("unknown")}
                          </div>
                          <Button
                            type="button"
                            variant="outline"
                            onClick={() => void openRecordHistory("condition", c.id)}
                            className="gap-1"
                          >
                            <History className="h-3.5 w-3.5" />
                            {tr("historyButton")}
                          </Button>
                        </div>
                      ))
                    )}
                  </CardContent>
                </Card>

                <Card>
                  <CardHeader className="pb-2">
                    <CardTitle className="text-hd-small flex items-center gap-2 font-bold">
                      <Activity className="text-hd-secondary h-4 w-4" />
                      {shared("vitals", { count: String(summary.latestVitals.length) })}
                    </CardTitle>
                  </CardHeader>
                  <CardContent className="text-hd-caption space-y-2">
                    {summary.latestVitals.length === 0 ? (
                      <p className="text-hd-text-secondary">{t("noVitals")}</p>
                    ) : (
                      summary.latestVitals.map((v) => (
                        <div
                          key={v.id}
                          className="rounded-hd-field border-hd-border space-y-1.5 border p-2.5"
                        >
                          <div className="flex items-center justify-between gap-2">
                            <div>
                              <div className="text-hd-primary dark:text-hd-text-primary flex flex-wrap items-center gap-1.5 font-semibold">
                                <span>{v.codeDisplay || v.code}</span>
                                {isEditedRecord(v) && (
                                  <Badge variant="outline">{tr("editedBadge")}</Badge>
                                )}
                              </div>
                              <div className="text-hd-caption text-hd-text-secondary">
                                {v.category === "vital_signs" ||
                                v.category === "vital-signs"
                                  ? shared("vitalSigns")
                                  : v.category === "laboratory"
                                    ? shared("laboratory")
                                    : v.category}
                              </div>
                              {v.effectiveTime && (
                                <div className="text-hd-caption text-hd-text-secondary">
                                  {t("recordedAt", {
                                    time: formatPakistanDateTime(v.effectiveTime, locale),
                                  })}
                                </div>
                              )}
                            </div>
                            <span
                              dir="ltr"
                              className="text-hd-secondary font-mono font-bold"
                            >
                              {formatVitalValue(v)}
                            </span>
                          </div>
                          <Button
                            type="button"
                            variant="outline"
                            onClick={() => void openRecordHistory("observation", v.id)}
                            className="gap-1"
                          >
                            <History className="h-3.5 w-3.5" />
                            {tr("historyButton")}
                          </Button>
                        </div>
                      ))
                    )}
                  </CardContent>
                </Card>

                <Card>
                  <CardHeader className="pb-2">
                    <CardTitle className="text-hd-small flex items-center gap-2 font-bold">
                      <Pill className="text-hd-secondary h-4 w-4" />
                      {shared("currentMedications", {
                        count: String(
                          summary.currentMedications.statements.length +
                            summary.currentMedications.prescriptions.length
                        ),
                      })}
                    </CardTitle>
                  </CardHeader>
                  <CardContent className="text-hd-caption space-y-2">
                    {summary.currentMedications.statements.length === 0 &&
                    summary.currentMedications.prescriptions.length === 0 ? (
                      <p className="text-hd-text-secondary">{t("noMedications")}</p>
                    ) : (
                      <>
                        {summary.currentMedications.statements.map((m) => (
                          <div
                            key={m.id}
                            className="rounded-hd-field border-hd-border space-y-1.5 border p-2.5"
                          >
                            <div className="flex flex-wrap items-center justify-between gap-2">
                              <span className="text-hd-primary dark:text-hd-text-primary font-semibold">
                                {m.codeDisplay || m.code}
                              </span>
                              {isEditedRecord(m) && (
                                <Badge variant="outline">{tr("editedBadge")}</Badge>
                              )}
                            </div>
                            <div className="text-hd-caption text-hd-text-secondary">
                              {m.dosageText ||
                                (m.status && descriptor.has(m.status)
                                  ? descriptor(m.status)
                                  : descriptor("unknown"))}
                            </div>
                            <Button
                              type="button"
                              variant="outline"
                              onClick={() =>
                                void openRecordHistory("medication_statement", m.id)
                              }
                              className="gap-1"
                            >
                              <History className="h-3.5 w-3.5" />
                              {tr("historyButton")}
                            </Button>
                          </div>
                        ))}
                        {summary.currentMedications.prescriptions.map((m) => (
                          <div
                            key={m.id}
                            className="rounded-hd-field border-hd-border space-y-1.5 border p-2.5"
                          >
                            <div className="flex flex-wrap items-center justify-between gap-2">
                              <span className="text-hd-primary dark:text-hd-text-primary font-semibold">
                                {m.codeDisplay || m.code}
                              </span>
                              {isEditedRecord(m) && (
                                <Badge variant="outline">{tr("editedBadge")}</Badge>
                              )}
                            </div>
                            <div className="text-hd-caption text-hd-text-secondary">
                              {m.dosageInstruction ||
                                (m.status && descriptor.has(m.status)
                                  ? descriptor(m.status)
                                  : descriptor("unknown"))}
                            </div>
                            {capabilities.canPrescribeMedicines && (
                              <Button
                                type="button"
                                variant="outline"
                                className="gap-1"
                                onClick={() => {
                                  setRxDisplay(m.codeDisplay || m.code || "");
                                  setRxDosage(m.dosageInstruction || "");
                                  setRxStatus("active");
                                  setRxError(null);
                                  setRxModal({ mode: "amend", id: m.id });
                                }}
                              >
                                <Edit3 className="h-3.5 w-3.5" />
                                {tr("amendRecord")}
                              </Button>
                            )}
                          </div>
                        ))}
                      </>
                    )}
                  </CardContent>
                </Card>
              </div>

              {encounterEntries.length > 0 && capabilities.canWriteClinicalNotes && (
                <div className="space-y-2">
                  <h2 className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
                    {dataType("encounters")} ({encounterEntries.length})
                  </h2>
                  <div className="space-y-2">
                    {encounterEntries.map((entry) => (
                      <div
                        key={entry.resource?.id}
                        className="border-hd-border rounded-hd-field flex flex-wrap items-center justify-between gap-2 border p-3 text-sm"
                      >
                        <div className="space-y-0.5">
                          <span className="font-semibold">
                            {entry.resource?.type?.text ||
                              entry.resource?.status ||
                              t("encounterFallback")}
                          </span>
                          <p className="text-hd-caption text-hd-text-secondary font-mono">
                            {entry.resource?.id}
                          </p>
                        </div>
                        <Button
                          type="button"
                          variant="outline"
                          className="gap-1"
                          onClick={() => {
                            setEncounterTargetId(entry.resource?.id ?? "");
                            setEncounterReason("");
                            setEncounterError(null);
                            setEncounterModal("amend");
                          }}
                        >
                          <Edit3 className="h-3.5 w-3.5" />
                          {tr("amendRecord")}
                        </Button>
                      </div>
                    ))}
                  </div>
                </div>
              )}

              {hasDocumentConsent && (
                <div className="space-y-3">
                  <h2 className="text-hd-small text-hd-primary dark:text-hd-text-primary flex items-center gap-2 font-bold">
                    <FileText className="text-hd-secondary h-4 w-4" />
                    {t("sharedDocuments", { count: String(sharedDocuments.length) })}
                  </h2>
                  {documentsError ? (
                    <ErrorState retry={() => setDocsRevision((prev) => prev + 1)}>
                      {documentsError}
                    </ErrorState>
                  ) : sharedDocuments.length === 0 ? (
                    <p className="text-hd-caption text-hd-text-secondary">
                      {t("noDocuments")}
                    </p>
                  ) : (
                    <div className="divide-hd-border rounded-hd-large border-hd-border divide-y border px-4">
                      {sharedDocuments.map((doc) => (
                        <div
                          key={doc.id}
                          className="text-hd-caption flex flex-wrap items-center justify-between gap-3 py-2.5"
                        >
                          <div className="min-w-0">
                            <div className="text-hd-primary dark:text-hd-text-primary truncate font-semibold">
                              {doc.fileName}
                            </div>
                            <div className="text-hd-caption text-hd-text-secondary">
                              {[doc.docType, doc.contentType].filter(Boolean).join(" • ")}
                            </div>
                          </div>
                          <div className="flex items-center gap-2">
                            <Button
                              variant="outline"
                              onClick={() => handleOpenDocument(doc, false)}
                            >
                              <Eye className="me-1 h-3.5 w-3.5" aria-hidden="true" />
                              {t("viewDocument")}
                            </Button>
                            <Button
                              variant="ghost"
                              onClick={() => handleOpenDocument(doc, true)}
                            >
                              <Download className="me-1 h-3.5 w-3.5" aria-hidden="true" />
                              {t("downloadDocument")}
                            </Button>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}

                  {previewDoc && (
                    <Card>
                      <CardHeader className="flex flex-row items-center justify-between pb-2">
                        <CardTitle className="text-hd-small truncate font-bold">
                          {previewDoc.fileName}
                        </CardTitle>
                        <Button
                          variant="ghost"
                          aria-label={t("closePreview")}
                          onClick={closeDocumentPreview}
                        >
                          <X className="h-4 w-4" aria-hidden="true" />
                        </Button>
                      </CardHeader>
                      <CardContent className="space-y-3">
                        {previewLoading ? (
                          <p className="text-hd-caption text-hd-text-secondary">
                            {t("loadingDocument")}
                          </p>
                        ) : previewError ? (
                          <ErrorState retry={() => handleOpenDocument(previewDoc, false)}>
                            {previewError}
                          </ErrorState>
                        ) : previewUrl ? (
                          previewMime.startsWith("image/") ? (
                            // eslint-disable-next-line @next/next/no-img-element
                            <img
                              src={previewUrl}
                              alt={previewDoc.fileName}
                              className="max-h-[540px] w-full rounded border object-contain"
                            />
                          ) : (
                            <iframe
                              src={previewUrl}
                              sandbox="allow-same-origin"
                              title={previewDoc.fileName}
                              className="h-[540px] w-full rounded border"
                            />
                          )
                        ) : null}
                      </CardContent>
                    </Card>
                  )}
                </div>
              )}

              {fhirError && (
                <ErrorState retry={() => setFhirRevision((prev) => prev + 1)}>
                  {fhirError}
                </ErrorState>
              )}
              {fhirEntries.length > 0 && (
                <div className="space-y-2">
                  <h2 className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
                    {t("fhirResources", { count: String(fhirEntries.length) })}
                  </h2>
                  <div className="divide-hd-border rounded-hd-large border-hd-border divide-y border px-4">
                    {fhirEntries.map((entry, idx) => (
                      <div
                        key={entry.resource?.id || idx}
                        className="text-hd-caption flex flex-wrap items-center justify-between gap-2 py-2.5"
                      >
                        <div className="flex min-w-0 flex-wrap items-center gap-2">
                          <Badge variant="primary" className="text-hd-caption">
                            {entry.resource?.resourceType || t("resource")}
                          </Badge>
                          <span className="text-hd-caption text-hd-text-secondary font-mono">
                            {entry.resource?.id}
                          </span>
                        </div>
                        <Button
                          variant="ghost"
                          aria-expanded={inspectEntry === entry}
                          onClick={() =>
                            setInspectEntry(inspectEntry === entry ? null : entry)
                          }
                        >
                          {t(inspectEntry === entry ? "hideJson" : "inspectJson")}
                        </Button>
                      </div>
                    ))}
                  </div>
                  {inspectEntry && (
                    <pre
                      tabIndex={0}
                      role="region"
                      aria-label={t("jsonPreview")}
                      dir="ltr"
                      className="rounded-hd-field bg-hd-background text-hd-caption text-hd-text-primary max-h-64 overflow-auto p-3 font-mono"
                    >
                      {JSON.stringify(inspectEntry.resource, null, 2)}
                    </pre>
                  )}
                </div>
              )}
            </div>
          )}
        </CardContent>
      </Card>

      <CorrectionInboxPanel onAmended={() => reloadSummary()} />

      {historyTarget && (
        <Modal label={tr("historyTitle")} onClose={() => setHistoryTarget(null)}>
          <div className="space-y-4">
            <h2 className="text-hd-h2 font-bold">{tr("historyTitle")}</h2>
            {historyLoading ? (
              <LoadingSkeleton />
            ) : historyError ? (
              <ErrorState
                retry={() =>
                  void openRecordHistory(historyTarget.recordType, historyTarget.recordId)
                }
              >
                {historyError}
              </ErrorState>
            ) : historyItems.length === 0 ? (
              <EmptyState>{tr("historyEmpty")}</EmptyState>
            ) : (
              <div className="max-h-72 space-y-2 overflow-y-auto">
                {historyItems.map((h) => (
                  <div
                    key={h.id}
                    className="border-hd-border rounded-hd-field space-y-1 border p-3 text-xs"
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className="font-bold">v{h.version}</span>
                      <Badge variant="outline">{h.changeStatus}</Badge>
                    </div>
                    {h.reason && <p>{h.reason}</p>}
                    <p className="text-hd-text-secondary">
                      {formatDate(h.createdAt, locale)}
                    </p>
                  </div>
                ))}
              </div>
            )}
            <Button
              type="button"
              variant="outline"
              data-initial-focus
              onClick={() => setHistoryTarget(null)}
            >
              {t("closePreview")}
            </Button>
          </div>
        </Modal>
      )}

      {encounterModal && (
        <Modal
          label={tr("amendTitle")}
          busy={encounterBusy}
          onClose={() => {
            if (!encounterBusy) setEncounterModal(null);
          }}
        >
          <form onSubmit={(e) => void handleSaveEncounter(e)} className="space-y-4">
            <h2 className="text-hd-h2 font-bold">
              {encounterModal === "create" ? tr("createEncounter") : tr("amendTitle")}
            </h2>
            <div className="space-y-1.5">
              <Label htmlFor="encounter-reason-input">{tr("amendSummaryLabel")}</Label>
              <textarea
                id="encounter-reason-input"
                required
                rows={3}
                value={encounterReason}
                onChange={(e) => setEncounterReason(e.target.value)}
                className="min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface block w-full border p-2 text-sm"
              />
            </div>
            {encounterError && (
              <p
                role="alert"
                className="rounded-hd-field bg-hd-danger-background text-hd-danger p-2 text-sm"
              >
                {encounterError}
              </p>
            )}
            <div className="flex flex-wrap gap-2">
              <Button
                type="button"
                variant="outline"
                data-initial-focus
                disabled={encounterBusy}
                onClick={() => setEncounterModal(null)}
              >
                {t("cancel")}
              </Button>
              <Button type="submit" disabled={encounterBusy}>
                {tr("amendConfirm")}
              </Button>
            </div>
          </form>
        </Modal>
      )}

      {rxModal && (
        <Modal
          label={rxModal.mode === "create" ? tr("createPrescription") : tr("amendTitle")}
          busy={rxBusy}
          onClose={() => {
            if (!rxBusy) setRxModal(null);
          }}
        >
          <form onSubmit={(e) => void handleSaveRx(e)} className="space-y-4">
            <h2 className="text-hd-h2 font-bold">
              {rxModal.mode === "create" ? tr("createPrescription") : tr("amendTitle")}
            </h2>
            {rxModal.mode === "create" && (
              <>
                <div className="space-y-1.5">
                  <Label htmlFor="rx-code-input">{t("rxCodeLabel")}</Label>
                  <Input
                    id="rx-code-input"
                    required
                    value={rxCode}
                    onChange={(e) => setRxCode(e.target.value)}
                  />
                </div>
                <div className="space-y-1.5">
                  <Label htmlFor="rx-display-input">{t("rxMedicationLabel")}</Label>
                  <Input
                    id="rx-display-input"
                    required
                    value={rxDisplay}
                    onChange={(e) => setRxDisplay(e.target.value)}
                    placeholder="Amoxicillin 500mg"
                  />
                </div>
              </>
            )}
            <div className="space-y-1.5">
              <Label htmlFor="rx-status-select">{t("clinicalStatus")}</Label>
              <Select
                id="rx-status-select"
                value={rxStatus}
                onChange={(e) =>
                  setRxStatus(
                    e.target.value as "active" | "completed" | "stopped" | "cancelled"
                  )
                }
                className="rounded-hd-field border-hd-border text-hd-small bg-hd-surface-muted min-h-hd-target w-full border px-3"
              >
                <option value="active">{descriptor("active")}</option>
                <option value="completed">{descriptor("completed")}</option>
                <option value="stopped">{descriptor("stopped")}</option>
                <option value="cancelled">{descriptor("cancelled")}</option>
              </Select>
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="rx-dosage-input">{tr("amendMedicationLabel")}</Label>
              <textarea
                id="rx-dosage-input"
                rows={3}
                value={rxDosage}
                onChange={(e) => setRxDosage(e.target.value)}
                className="min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface block w-full border p-2 text-sm"
              />
            </div>
            {rxError && (
              <p
                role="alert"
                className="rounded-hd-field bg-hd-danger-background text-hd-danger p-2 text-sm"
              >
                {rxError}
              </p>
            )}
            <div className="flex flex-wrap gap-2">
              <Button
                type="button"
                variant="outline"
                data-initial-focus
                disabled={rxBusy}
                onClick={() => setRxModal(null)}
              >
                {t("cancel")}
              </Button>
              <Button type="submit" disabled={rxBusy}>
                {tr("amendConfirm")}
              </Button>
            </div>
          </form>
        </Modal>
      )}
    </div>
  );
}
