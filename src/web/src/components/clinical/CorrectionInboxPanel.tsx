"use client";

import { useCallback, useEffect, useState } from "react";
import { Check, History, RefreshCw, X } from "lucide-react";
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
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Modal } from "@/components/ui/modal";
import { EmptyState, ErrorState, LoadingSkeleton } from "@/components/ui/states";
import { StatusChip } from "@/components/ui/status-chip";
import { useAlert } from "@/components/ui/alert-system";
import {
  clinicalRecordsService,
  type CorrectionRequestItem,
  type RecordVersionHistoryItem,
  type SupportedRecordType,
} from "@/features/clinical/clinical-records-service";
import { formatDate } from "@/lib/display-formats";
import {
  ApiError,
  getErrorReferenceLabel,
  getUserFacingErrorMessage,
} from "@/lib/api-client";

export function CorrectionInboxPanel({ onAmended }: { onAmended?: () => void }) {
  const t = useTranslations("refinement");
  const clinical = useTranslations("clinical");
  const dataType = useTranslations("consentDataTypes");
  const locale = useLocale();
  const { success: announceSuccess, error: announceError } = useAlert();

  const [items, setItems] = useState<CorrectionRequestItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);

  const [amendTarget, setAmendTarget] = useState<CorrectionRequestItem | null>(null);
  const [amendNote, setAmendNote] = useState("");
  const [amendFieldKey, setAmendFieldKey] = useState("dosageText");
  const [amendFieldValue, setAmendFieldValue] = useState("");
  const [amendBusy, setAmendBusy] = useState(false);
  const [amendError, setAmendError] = useState<string | null>(null);
  const [amendErrorRef, setAmendErrorRef] = useState<string | null>(null);

  const [declineTarget, setDeclineTarget] = useState<CorrectionRequestItem | null>(null);

  const [historyTarget, setHistoryTarget] = useState<{
    recordType: SupportedRecordType;
    recordId: string;
  } | null>(null);
  const [historyItems, setHistoryItems] = useState<RecordVersionHistoryItem[]>([]);
  const [historyLoading, setHistoryLoading] = useState(false);
  const [historyError, setHistoryError] = useState<string | null>(null);

  const loadInbox = useCallback(async () => {
    setLoading(true);
    setError(null);
    setErrorRef(null);
    try {
      const list = await clinicalRecordsService.listCorrectionRequests();
      setItems(list);
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setLoading(false);
    }
  }, [locale]);

  useEffect(() => {
    const id = setTimeout(() => {
      void loadInbox();
    }, 0);
    return () => clearTimeout(id);
  }, [loadInbox]);

  const openHistory = async (recordType: SupportedRecordType, recordId: string) => {
    setHistoryTarget({ recordType, recordId });
    setHistoryLoading(true);
    setHistoryError(null);
    try {
      const rows = await clinicalRecordsService.getRecordHistory(recordType, recordId);
      setHistoryItems(rows);
    } catch (err) {
      setHistoryItems([]);
      setHistoryError(getUserFacingErrorMessage(err, t("historyLoadFailed")));
    } finally {
      setHistoryLoading(false);
    }
  };

  const defaultFieldForType = (recordType: SupportedRecordType): string => {
    switch (recordType) {
      case "observation":
        return "valueString";
      case "condition":
        return "codeDisplay";
      case "allergy":
        return "reaction";
      case "medication_statement":
        return "dosageText";
      case "document_reference":
        return "description";
    }
  };

  const handleConfirmAmend = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!amendTarget) return;
    if (!amendNote.trim() || !amendFieldValue.trim()) {
      setAmendError(t("amendReasonLabel"));
      return;
    }

    setAmendBusy(true);
    setAmendError(null);
    setAmendErrorRef(null);
    try {
      const parsedValue =
        amendFieldKey === "valueNumeric"
          ? Number(amendFieldValue)
          : amendFieldValue.trim();
      await clinicalRecordsService.reviewCorrectionRequest(amendTarget.id, {
        decision: "amend",
        note: amendNote.trim(),
        changes: {
          [amendFieldKey]: parsedValue,
        },
      });
      announceSuccess(t("correctionApprovedMsg"));
      setAmendTarget(null);
      setAmendNote("");
      setAmendFieldValue("");
      await loadInbox();
      onAmended?.();
    } catch (err) {
      setAmendError(getUserFacingErrorMessage(err));
      setAmendErrorRef(getErrorReferenceLabel(err, locale));
      if (err instanceof ApiError && err.errorCode === "RECORD_CHANGED") {
        await loadInbox();
      }
    } finally {
      setAmendBusy(false);
    }
  };

  const handleConfirmDecline = async (reason: string) => {
    if (!declineTarget) return;
    try {
      await clinicalRecordsService.reviewCorrectionRequest(declineTarget.id, {
        decision: "decline",
        note: reason,
      });
      announceSuccess(t("correctionDeclinedMsg"));
      await loadInbox();
    } catch (err) {
      announceError(getUserFacingErrorMessage(err));
      throw err;
    }
  };

  return (
    <Card>
      <CardHeader>
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <CardTitle className="text-hd-body text-hd-primary dark:text-hd-text-primary font-bold">
              {t("correctionInboxTitle")}
            </CardTitle>
            <CardDescription className="text-hd-caption">
              {t("correctionInboxSubtitle")}
            </CardDescription>
          </div>
          <Button
            type="button"
            variant="outline"
            onClick={() => void loadInbox()}
            aria-label={t("refreshCorrections")}
          >
            <RefreshCw className="h-4 w-4" />
          </Button>
        </div>
      </CardHeader>
      <CardContent className="space-y-3">
        {loading && <LoadingSkeleton />}
        {error && (
          <ErrorState retry={() => void loadInbox()}>
            <div className="space-y-1">
              <p>{error}</p>
              {errorRef && <p className="text-hd-caption opacity-90">{errorRef}</p>}
            </div>
          </ErrorState>
        )}
        {!loading && !error && items.length === 0 && (
          <EmptyState>{t("correctionEmpty")}</EmptyState>
        )}
        {!loading &&
          !error &&
          items.map((item) => (
            <div
              key={item.id}
              className="border-hd-border rounded-hd-field flex flex-wrap items-center justify-between gap-3 border p-3"
            >
              <div className="space-y-1">
                <div className="flex flex-wrap items-center gap-2">
                  <Badge variant="outline">
                    {item.recordType === "observation"
                      ? dataType("vitals")
                      : item.recordType === "condition"
                        ? dataType("conditions")
                        : item.recordType === "allergy"
                          ? dataType("allergies")
                          : item.recordType === "medication_statement"
                            ? dataType("medications")
                            : item.recordType === "document_reference"
                              ? dataType("documents")
                              : item.recordType}
                  </Badge>
                  <StatusChip domain="doctor-verification" value={item.status} />
                </div>
                <p className="text-hd-small font-medium">{item.reason}</p>
                <p className="text-hd-caption text-hd-text-secondary">
                  {formatDate(item.createdAt, locale)}
                </p>
                {item.reviewNote && (
                  <p className="text-hd-caption text-hd-text-secondary">
                    {item.reviewNote}
                  </p>
                )}
              </div>

              <div className="flex flex-wrap gap-2">
                <Button
                  type="button"
                  variant="outline"
                  className="gap-1"
                  onClick={() => void openHistory(item.recordType, item.recordId)}
                >
                  <History className="h-4 w-4" />
                  {t("historyButton")}
                </Button>
                {item.status === "pending" && (
                  <>
                    <Button
                      type="button"
                      className="gap-1"
                      onClick={() => {
                        setAmendTarget(item);
                        setAmendFieldKey(defaultFieldForType(item.recordType));
                        setAmendFieldValue("");
                        setAmendNote("");
                        setAmendError(null);
                        setAmendErrorRef(null);
                      }}
                    >
                      <Check className="h-4 w-4" />
                      {t("correctionApprove")}
                    </Button>
                    <Button
                      type="button"
                      variant="destructive"
                      className="gap-1"
                      onClick={() => setDeclineTarget(item)}
                    >
                      <X className="h-4 w-4" />
                      {t("correctionDecline")}
                    </Button>
                  </>
                )}
              </div>
            </div>
          ))}
      </CardContent>

      {amendTarget && (
        <Modal
          label={t("amendTitle")}
          busy={amendBusy}
          onClose={() => {
            if (!amendBusy) setAmendTarget(null);
          }}
        >
          <form onSubmit={(e) => void handleConfirmAmend(e)} className="space-y-4">
            <h2 className="text-hd-h2 font-bold">{t("amendTitle")}</h2>
            <p className="text-hd-caption text-hd-text-secondary">{amendTarget.reason}</p>

            <div className="space-y-1.5">
              <Label htmlFor="corr-field-key">{t("changeFieldLabel")}</Label>
              <Input
                id="corr-field-key"
                value={amendFieldKey}
                onChange={(e) => setAmendFieldKey(e.target.value)}
                required
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="corr-field-val">{t("correctionChangesLabel")}</Label>
              <Input
                id="corr-field-val"
                value={amendFieldValue}
                onChange={(e) => setAmendFieldValue(e.target.value)}
                required
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="corr-note">{t("correctionNoteLabel")}</Label>
              <textarea
                id="corr-note"
                required
                rows={3}
                value={amendNote}
                onChange={(e) => setAmendNote(e.target.value)}
                className="min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface block w-full border p-2 text-sm"
              />
            </div>

            {amendError && (
              <div
                role="alert"
                className="rounded-hd-field bg-hd-danger-background text-hd-danger space-y-1 p-3 text-sm"
              >
                <p>{amendError}</p>
                {amendErrorRef && <p className="text-xs opacity-90">{amendErrorRef}</p>}
              </div>
            )}

            <div className="flex flex-wrap gap-2">
              <Button
                type="button"
                variant="outline"
                data-initial-focus
                disabled={amendBusy}
                onClick={() => setAmendTarget(null)}
              >
                {clinical("cancel")}
              </Button>
              <Button type="submit" disabled={amendBusy}>
                {t("amendConfirm")}
              </Button>
            </div>
          </form>
        </Modal>
      )}

      {declineTarget && (
        <ConfirmDialog
          title={t("correctionDecline")}
          consequence={declineTarget.reason}
          action={t("correctionDecline")}
          reasonRequired
          onConfirm={handleConfirmDecline}
          onClose={() => setDeclineTarget(null)}
        />
      )}

      {historyTarget && (
        <Modal label={t("historyTitle")} onClose={() => setHistoryTarget(null)}>
          <div className="space-y-4">
            <h2 className="text-hd-h2 font-bold">{t("historyTitle")}</h2>
            {historyLoading ? (
              <LoadingSkeleton />
            ) : historyError ? (
              <ErrorState
                retry={() =>
                  void openHistory(historyTarget.recordType, historyTarget.recordId)
                }
              >
                {historyError}
              </ErrorState>
            ) : historyItems.length === 0 ? (
              <EmptyState>{t("historyEmpty")}</EmptyState>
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
                    {h.reason && <p className="text-hd-text-primary">{h.reason}</p>}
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
              {clinical("closePreview")}
            </Button>
          </div>
        </Modal>
      )}
    </Card>
  );
}
