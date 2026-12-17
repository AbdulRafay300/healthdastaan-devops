"use client";

import { useCallback, useEffect, useImperativeHandle, useState, type Ref } from "react";
import { FileUp, Lock, RefreshCw, XCircle } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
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
import { Modal } from "@/components/ui/modal";
import { Select } from "@/components/ui/auth-fields";
import { EmptyState, ErrorState, LoadingSkeleton } from "@/components/ui/states";
import { StatusChip } from "@/components/ui/status-chip";
import { useAlert } from "@/components/ui/alert-system";
import {
  profileService,
  type ProfileChangeRequestItem,
} from "@/features/profile/profile-service";
import { normalizePmdcNumber, pmdcNumber } from "@/features/auth/field-rules";
import { formatDate } from "@/lib/display-formats";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";

const PRACTITIONER_CHANGE_FIELDS = [
  "category",
  "registration_authority",
  "registration_number",
  "qualifications",
  "specializations",
] as const;

const ORG_CHANGE_FIELDS = ["type", "registration_number"] as const;

export interface LockedChangeRequestsCardHandle {
  openForField: (field: string) => void;
}

export function LockedChangeRequestsCard({
  role,
  isApprovedPractitioner = false,
  actionRef,
}: {
  role: "practitioner" | "org_staff";
  isApprovedPractitioner?: boolean;
  actionRef?: Ref<LockedChangeRequestsCardHandle>;
}) {
  const t = useTranslations("refinement");
  const clinical = useTranslations("clinical");
  const authMsg = useTranslations("authCopy");
  const locale = useLocale();
  const { success: announceSuccess, error: announceError } = useAlert();

  const fieldKeys =
    role === "practitioner" ? PRACTITIONER_CHANGE_FIELDS : ORG_CHANGE_FIELDS;

  const getFieldLabel = useCallback(
    (fieldKey: string) => {
      if (t.has(`changeFieldLabels.${fieldKey}`)) {
        return t(`changeFieldLabels.${fieldKey}`);
      }
      return fieldKey;
    },
    [t]
  );

  const [requests, setRequests] = useState<ProfileChangeRequestItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [loadErrorRef, setLoadErrorRef] = useState<string | null>(null);
  const [modalOpen, setModalOpen] = useState(false);
  const [selectedField, setSelectedField] = useState<string>(fieldKeys[0]);
  const [newValueText, setNewValueText] = useState("");
  const [reason, setReason] = useState("");
  const [docFile, setDocFile] = useState<File | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);
  const [formErrorRef, setFormErrorRef] = useState<string | null>(null);

  const loadRequests = useCallback(async () => {
    setLoading(true);
    setLoadError(null);
    setLoadErrorRef(null);
    try {
      const items = await profileService.listChangeRequests();
      setRequests(items);
    } catch (err) {
      setLoadError(getUserFacingErrorMessage(err));
      setLoadErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setLoading(false);
    }
  }, [locale]);

  useEffect(() => {
    const id = setTimeout(() => {
      void loadRequests();
    }, 0);
    return () => clearTimeout(id);
  }, [loadRequests]);

  const openModalForField = useCallback((field: string) => {
    setSelectedField(field);
    setNewValueText("");
    setReason("");
    setDocFile(null);
    setFormError(null);
    setFormErrorRef(null);
    setModalOpen(true);
  }, []);

  useImperativeHandle(
    actionRef,
    () => ({
      openForField: openModalForField,
    }),
    [openModalForField]
  );

  const buildPayloadValue = (): unknown => {
    const trimmed = newValueText.trim();
    if (selectedField === "qualifications" || selectedField === "specializations") {
      return trimmed
        .split(",")
        .map((s) => s.trim())
        .filter(Boolean);
    }
    if (selectedField === "registration_number" && role === "practitioner") {
      return normalizePmdcNumber(trimmed);
    }
    return trimmed;
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setFormError(null);
    setFormErrorRef(null);

    if (
      role === "practitioner" &&
      selectedField === "registration_number" &&
      !pmdcNumber.safeParse(newValueText).success
    ) {
      setFormError(authMsg("validateLicensePmdc"));
      return;
    }

    if (reason.trim().length < 3) {
      setFormError(t("changeReasonTooShort"));
      return;
    }

    setSubmitting(true);
    try {
      let supportingDocumentId: string | undefined;
      if (docFile && role === "practitioner" && !isApprovedPractitioner) {
        const uploaded = await profileService.uploadPractitionerCredential(
          docFile,
          "pmdc_license"
        );
        supportingDocumentId = uploaded.id;
      }

      await profileService.createChangeRequest({
        field: selectedField,
        newValue: buildPayloadValue(),
        reason: reason.trim(),
        ...(supportingDocumentId ? { supportingDocumentId } : {}),
      });
      announceSuccess(t("requestSubmitted"));
      setModalOpen(false);
      setNewValueText("");
      setReason("");
      setDocFile(null);
      await loadRequests();
    } catch (err) {
      setFormError(getUserFacingErrorMessage(err));
      setFormErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setSubmitting(false);
    }
  };

  const handleCancel = async (id: string) => {
    try {
      await profileService.cancelChangeRequest(id);
      announceSuccess(t("requestCancelled"));
      await loadRequests();
    } catch (err) {
      announceError(getUserFacingErrorMessage(err));
    }
  };

  return (
    <Card>
      <CardHeader>
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex items-center gap-2">
            <Lock className="text-hd-secondary h-5 w-5" />
            <CardTitle className="text-hd-body text-hd-primary dark:text-hd-text-primary font-bold">
              {t("changeRequestsTitle")}
            </CardTitle>
          </div>
          <div className="flex flex-wrap gap-2">
            <Button
              type="button"
              variant="outline"
              onClick={() => void loadRequests()}
              aria-label={t("refreshRequests")}
            >
              <RefreshCw className="h-4 w-4" />
            </Button>
            <Button
              type="button"
              onClick={() => {
                setSelectedField(fieldKeys[0]);
                setNewValueText("");
                setReason("");
                setDocFile(null);
                setFormError(null);
                setFormErrorRef(null);
                setModalOpen(true);
              }}
            >
              {t("requestChange")}
            </Button>
          </div>
        </div>
        <CardDescription className="text-hd-caption">
          {role === "practitioner" ? t("professionalReviewNotice") : t("lockedBadge")}
        </CardDescription>
      </CardHeader>
      <CardContent className="space-y-3">
        {loading ? (
          <LoadingSkeleton rows={2} />
        ) : loadError ? (
          <ErrorState retry={() => void loadRequests()}>
            <div className="space-y-1">
              <p>{loadError}</p>
              {loadErrorRef && (
                <p className="text-hd-caption opacity-90">{loadErrorRef}</p>
              )}
            </div>
          </ErrorState>
        ) : requests.length === 0 ? (
          <EmptyState>{t("changeRequestsEmpty")}</EmptyState>
        ) : (
          <div className="space-y-2">
            {requests.map((req) => (
              <div
                key={req.id}
                className="border-hd-border rounded-hd-field flex flex-wrap items-center justify-between gap-3 border p-3"
              >
                <div className="space-y-1">
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="text-hd-small font-semibold">
                      {getFieldLabel(req.field)}
                    </span>
                    <StatusChip domain="doctor-verification" value={req.status} />
                  </div>
                  <p className="text-hd-caption text-hd-text-secondary">{req.reason}</p>
                  <p className="text-hd-caption text-hd-text-secondary">
                    {formatDate(req.createdAt, locale)}
                  </p>
                  {req.note && (
                    <p className="text-hd-caption text-hd-text-primary">{req.note}</p>
                  )}
                </div>
                {req.status === "pending" && (
                  <Button
                    type="button"
                    variant="outline"
                    className="gap-1.5"
                    onClick={() => void handleCancel(req.id)}
                  >
                    <XCircle className="h-4 w-4" />
                    {t("cancelRequest")}
                  </Button>
                )}
              </div>
            ))}
          </div>
        )}
      </CardContent>

      {modalOpen && (
        <Modal
          label={t("requestChange")}
          busy={submitting}
          onClose={() => {
            if (!submitting) setModalOpen(false);
          }}
        >
          <form onSubmit={(e) => void handleSubmit(e)} className="space-y-4">
            <h2 className="text-hd-h2 font-bold">{t("requestChange")}</h2>
            {role === "practitioner" && (
              <p className="rounded-hd-field bg-hd-surface-muted border-hd-border text-hd-caption text-hd-text-secondary border p-3">
                {t("professionalReviewNotice")}
              </p>
            )}

            <div className="space-y-1.5">
              <Label htmlFor="change-req-field">{t("changeFieldLabel")}</Label>
              <Select
                id="change-req-field"
                value={selectedField}
                onChange={(e) => setSelectedField(e.target.value)}
                className="rounded-hd-field border-hd-border text-hd-small bg-hd-surface-muted min-h-hd-target w-full border px-3"
              >
                {fieldKeys.map((key) => (
                  <option key={key} value={key}>
                    {getFieldLabel(key)}
                  </option>
                ))}
              </Select>
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="change-req-new-value">{t("changeNewValueLabel")}</Label>
              <Input
                id="change-req-new-value"
                required
                value={newValueText}
                onChange={(e) => setNewValueText(e.target.value)}
                placeholder={
                  selectedField === "registration_number"
                    ? "12345-P"
                    : selectedField === "qualifications" ||
                        selectedField === "specializations"
                      ? "MBBS, FCPS"
                      : ""
                }
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="change-req-reason">{t("changeReasonLabel")}</Label>
              <textarea
                id="change-req-reason"
                required
                minLength={3}
                rows={3}
                value={reason}
                onChange={(e) => setReason(e.target.value)}
                className="min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface block w-full border p-2 text-sm"
              />
            </div>

            {role === "practitioner" &&
              (isApprovedPractitioner ? (
                <p className="rounded-hd-field border-hd-border bg-hd-surface-muted text-hd-caption text-hd-text-secondary border p-3">
                  {t("changeDocApprovedNote")}
                </p>
              ) : (
                <div className="space-y-1.5">
                  <Label htmlFor="change-req-doc" className="flex items-center gap-1.5">
                    <FileUp className="h-4 w-4" />
                    {t("changeDocumentLabel")}
                  </Label>
                  <Input
                    id="change-req-doc"
                    type="file"
                    accept="application/pdf,image/jpeg,image/png"
                    onChange={(e) => setDocFile(e.target.files?.[0] ?? null)}
                  />
                </div>
              ))}

            {formError && (
              <div
                role="alert"
                className="rounded-hd-field bg-hd-danger-background text-hd-danger space-y-1 p-3 text-sm"
              >
                <p>{formError}</p>
                {formErrorRef && <p className="text-xs opacity-90">{formErrorRef}</p>}
              </div>
            )}

            <div className="flex flex-wrap gap-2">
              <Button
                type="button"
                variant="outline"
                data-initial-focus
                disabled={submitting}
                onClick={() => setModalOpen(false)}
              >
                {clinical("cancel")}
              </Button>
              <Button type="submit" disabled={submitting}>
                {t("submitRequest")}
              </Button>
            </div>
          </form>
        </Modal>
      )}
    </Card>
  );
}
