"use client";

import { useEffect, useId, useMemo, useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import {
  Banknote,
  CalendarPlus,
  ChevronLeft,
  ChevronRight,
  Clock,
  RefreshCw,
  Trash2,
} from "lucide-react";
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
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Modal } from "@/components/ui/modal";
import { Select } from "@/components/ui/auth-fields";
import {
  EmptyState,
  ErrorState,
  LoadingSkeleton,
  PageHeader,
} from "@/components/ui/states";
import { StatusChip } from "@/components/ui/status-chip";
import {
  doctorService,
  type CreateDoctorSlotItem,
  type DoctorAppointmentItem,
  type DoctorSlotItem,
} from "@/features/doctor/doctor-service";
import { profileService } from "@/features/profile/profile-service";
import { getUserFacingErrorMessage } from "@/lib/api-client";
import {
  addDaysToPktDayKey,
  buildBulkSlotPayloads,
  formatCurrencyPkr,
  formatDate,
  formatPakistanTimeRange,
  getPakistanDayKey,
  getPakistanWeekDays,
  getPakistanWeekStart,
  pakistanWallClockToIsoUtc,
} from "@/lib/display-formats";

const CANCELLABLE_STATUSES = new Set(["pending", "booked", "arrived"]);
const COMPLETABLE_STATUSES = new Set(["booked", "arrived"]);

export default function DoctorSchedulePage() {
  const { success: announceSuccess, error: announceError } = useAlert();
  const locale = useLocale();
  const t = useTranslations("doctorSchedule");
  const tr = useTranslations("refinement");
  const notesFieldId = useId();

  const initialWeekStart = useMemo(
    () => getPakistanWeekStart(getPakistanDayKey(new Date())),
    []
  );
  const initialDefaultDate = useMemo(
    () => addDaysToPktDayKey(getPakistanDayKey(new Date()), 1),
    []
  );

  const [weekStartKey, setWeekStartKey] = useState(initialWeekStart);
  const [statusFilter, setStatusFilter] = useState<string>("all");
  const [slots, setSlots] = useState<DoctorSlotItem[]>([]);
  const [appointments, setAppointments] = useState<DoctorAppointmentItem[]>([]);
  const [settledKey, setSettledKey] = useState<string | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [revision, setRevision] = useState(0);
  const [nowMs, setNowMs] = useState(() => Date.now());

  // Create slots form state
  const [slotDate, setSlotDate] = useState(initialDefaultDate);
  const [startTime, setStartTime] = useState("09:00");
  const [endTime, setEndTime] = useState("10:00");
  const [slotType, setSlotType] = useState<"in_person" | "online">("in_person");
  const [meetingLink, setMeetingLink] = useState("");
  const [bulkMode, setBulkMode] = useState(false);
  const [intervalMinutes, setIntervalMinutes] = useState(30);
  const [creating, setCreating] = useState(false);
  const [createError, setCreateError] = useState<string | null>(null);

  // Interactive dialogs state
  const [deleteTarget, setDeleteTarget] = useState<DoctorSlotItem | null>(null);
  const [detailsTarget, setDetailsTarget] = useState<DoctorAppointmentItem | null>(null);
  const [cancelTarget, setCancelTarget] = useState<DoctorAppointmentItem | null>(null);
  const [completeTarget, setCompleteTarget] = useState<DoctorAppointmentItem | null>(
    null
  );
  const [completeNotes, setCompleteNotes] = useState("");
  const [completing, setCompleting] = useState(false);
  const [completeError, setCompleteError] = useState<string | null>(null);
  const [markingPaidId, setMarkingPaidId] = useState<string | null>(null);

  const weekDays = useMemo(() => getPakistanWeekDays(weekStartKey), [weekStartKey]);
  const requestKey = `${weekStartKey}|${statusFilter}|${revision}`;
  const loading = settledKey !== requestKey;

  useEffect(() => {
    let active = true;
    const from = pakistanWallClockToIsoUtc(weekStartKey, "00:00");
    const to = pakistanWallClockToIsoUtc(addDaysToPktDayKey(weekStartKey, 7), "00:00");

    Promise.all([
      doctorService.getMySlots({ from, to, limit: 200 }),
      doctorService.getMyAppointments({
        from,
        to,
        status: statusFilter === "all" ? undefined : statusFilter,
        limit: 100,
      }),
    ])
      .then(([slotsRes, apptsRes]) => {
        if (!active) return;
        setSlots(slotsRes.items);
        setAppointments(apptsRes.items);
        setLoadError(null);
      })
      .catch((err) => {
        if (!active) return;
        setLoadError(getUserFacingErrorMessage(err));
      })
      .finally(() => {
        if (!active) return;
        setNowMs(Date.now());
        setSettledKey(requestKey);
      });

    return () => {
      active = false;
    };
  }, [weekStartKey, statusFilter, requestKey]);

  useEffect(() => {
    const id = setInterval(() => setNowMs(Date.now()), 60_000);
    return () => clearInterval(id);
  }, []);

  const previewPayloads = useMemo<CreateDoctorSlotItem[]>(() => {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(slotDate)) return [];
    if (!/^\d{2}:\d{2}$/.test(startTime) || !/^\d{2}:\d{2}$/.test(endTime)) return [];
    try {
      if (bulkMode) {
        return buildBulkSlotPayloads({
          dayKey: slotDate,
          startTimeHHMM: startTime,
          endTimeHHMM: endTime,
          intervalMinutes,
          slotType,
          meetingLink,
        });
      }
      const startIso = pakistanWallClockToIsoUtc(slotDate, startTime);
      const endIso = pakistanWallClockToIsoUtc(slotDate, endTime);
      if (new Date(endIso).getTime() <= new Date(startIso).getTime()) return [];
      const trimmedLink = meetingLink.trim();
      return [
        {
          startTime: startIso,
          endTime: endIso,
          slotType,
          ...(slotType === "online" && trimmedLink ? { meetingLink: trimmedLink } : {}),
        },
      ];
    } catch {
      return [];
    }
  }, [slotDate, startTime, endTime, slotType, meetingLink, bulkMode, intervalMinutes]);

  const handleCreateSlots = async (event: React.FormEvent) => {
    event.preventDefault();
    setCreateError(null);

    if (
      pakistanWallClockToIsoUtc(slotDate, endTime) <=
      pakistanWallClockToIsoUtc(slotDate, startTime)
    ) {
      setCreateError(t("invalidTimeOrder"));
      return;
    }

    if (previewPayloads.length === 0) {
      setCreateError(t("invalidBulkWindow"));
      return;
    }

    setCreating(true);
    try {
      await doctorService.createMySlots(previewPayloads);
      announceSuccess(t("slotsCreated"));
      const createdDayWeekStart = getPakistanWeekStart(slotDate);
      if (createdDayWeekStart !== weekStartKey) {
        setWeekStartKey(createdDayWeekStart);
      } else {
        setRevision((prev) => prev + 1);
      }
    } catch (err) {
      setCreateError(getUserFacingErrorMessage(err));
    } finally {
      setCreating(false);
    }
  };

  const handleConfirmDeleteSlot = async () => {
    if (!deleteTarget) return;
    try {
      await doctorService.deleteMySlot(deleteTarget.id);
      announceSuccess(t("slotDeleted"));
      setRevision((prev) => prev + 1);
    } catch (err) {
      announceError(getUserFacingErrorMessage(err));
      throw err;
    }
  };

  const handleConfirmCancelAppointment = async (reason: string) => {
    if (!cancelTarget) return;
    try {
      await doctorService.cancelAppointment(cancelTarget.id, reason);
      announceSuccess(t("appointmentCancelled"));
      setRevision((prev) => prev + 1);
    } catch (err) {
      announceError(getUserFacingErrorMessage(err));
      throw err;
    }
  };

  const handleConfirmCompleteAppointment = async (event: React.FormEvent) => {
    event.preventDefault();
    if (!completeTarget) return;
    setCompleting(true);
    setCompleteError(null);
    try {
      await doctorService.completeAppointment(completeTarget.id, completeNotes);
      announceSuccess(t("appointmentCompleted"));
      setCompleteTarget(null);
      setCompleteNotes("");
      setRevision((prev) => prev + 1);
    } catch (err) {
      setCompleteError(getUserFacingErrorMessage(err));
    } finally {
      setCompleting(false);
    }
  };

  const handleMarkPaidAtClinic = async (appt: DoctorAppointmentItem) => {
    setMarkingPaidId(appt.id);
    try {
      const res = await profileService.markAppointmentPaidAtClinic(appt.id);
      announceSuccess(tr("markedPaidAtClinic"));
      if (detailsTarget?.id === appt.id) {
        setDetailsTarget({ ...detailsTarget, paymentStatus: res.status ?? "paid" });
      }
      setRevision((prev) => prev + 1);
    } catch (err) {
      announceError(getUserFacingErrorMessage(err));
    } finally {
      setMarkingPaidId(null);
    }
  };

  const paymentStatusLabel = (status?: string | null) => {
    switch (status) {
      case "paid":
        return tr("paymentStatusPaid");
      case "pending":
        return tr("paymentStatusPending");
      case "failed":
        return tr("paymentStatusFailed");
      case "cancelled":
        return tr("paymentStatusCancelled");
      case "refunded":
        return tr("paymentStatusRefunded");
      case "refund_pending":
        return tr("paymentStatusRefundPending");
      default:
        return tr("paymentStatusUntracked");
    }
  };

  const canMarkClinicPaid = (appt: DoctorAppointmentItem) =>
    ["booked", "arrived", "fulfilled"].includes(appt.status) &&
    appt.paymentStatus !== "paid" &&
    appt.paymentMethod !== "online_test";

  const weekFromFormatted = formatDate(weekDays[0], locale);
  const weekToFormatted = formatDate(weekDays[6], locale);
  const hasAnyItems = slots.length > 0 || appointments.length > 0;

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("title")}
        description={t("subtitle")}
        action={
          <div className="flex flex-wrap items-center gap-2">
            <Button
              type="button"
              variant="outline"
              aria-label={t("prevWeek")}
              onClick={() => setWeekStartKey((k) => addDaysToPktDayKey(k, -7))}
            >
              <ChevronLeft className="h-4 w-4 rtl:rotate-180" />
              <span className="hidden sm:inline">{t("prevWeek")}</span>
            </Button>
            <Button
              type="button"
              variant="outline"
              onClick={() => setWeekStartKey(initialWeekStart)}
            >
              {t("todayWeek")}
            </Button>
            <Button
              type="button"
              variant="outline"
              aria-label={t("nextWeek")}
              onClick={() => setWeekStartKey((k) => addDaysToPktDayKey(k, 7))}
            >
              <span className="hidden sm:inline">{t("nextWeek")}</span>
              <ChevronRight className="h-4 w-4 rtl:rotate-180" />
            </Button>
            <Button
              type="button"
              variant="outline"
              onClick={() => setRevision((prev) => prev + 1)}
              className="gap-1.5"
            >
              <RefreshCw className="h-4 w-4" />
              {t("refresh")}
            </Button>
          </div>
        }
      />

      <Card>
        <CardHeader>
          <div className="flex items-center gap-2">
            <CalendarPlus className="text-hd-secondary h-5 w-5" />
            <CardTitle className="text-hd-body text-hd-primary dark:text-hd-text-primary font-bold">
              {t("createTitle")}
            </CardTitle>
          </div>
          <CardDescription className="text-hd-caption">
            {t("createSubtitle")}
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={(e) => void handleCreateSlots(e)} className="space-y-4">
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-4">
              <div className="space-y-1.5">
                <Label htmlFor="slot-date">{t("dateLabel")}</Label>
                <Input
                  id="slot-date"
                  type="date"
                  value={slotDate}
                  onChange={(e) => setSlotDate(e.target.value)}
                  required
                />
              </div>
              <div className="space-y-1.5">
                <Label htmlFor="slot-start">{t("startTimeLabel")}</Label>
                <Input
                  id="slot-start"
                  type="time"
                  value={startTime}
                  onChange={(e) => setStartTime(e.target.value)}
                  required
                />
              </div>
              <div className="space-y-1.5">
                <Label htmlFor="slot-end">{t("endTimeLabel")}</Label>
                <Input
                  id="slot-end"
                  type="time"
                  value={endTime}
                  onChange={(e) => setEndTime(e.target.value)}
                  required
                />
              </div>
              <div className="space-y-1.5">
                <Label htmlFor="slot-type">{t("slotTypeLabel")}</Label>
                <Select
                  id="slot-type"
                  value={slotType}
                  onChange={(e) => setSlotType(e.target.value as "in_person" | "online")}
                  className="rounded-hd-field border-hd-border text-hd-small bg-hd-surface-muted min-h-hd-target w-full border px-3"
                >
                  <option value="in_person">{t("typeInPerson")}</option>
                  <option value="online">{t("typeOnline")}</option>
                </Select>
              </div>
            </div>

            {slotType === "online" && (
              <div className="space-y-1.5">
                <Label htmlFor="slot-meeting-link">{t("meetingLinkLabel")}</Label>
                <Input
                  id="slot-meeting-link"
                  type="url"
                  dir="ltr"
                  value={meetingLink}
                  onChange={(e) => setMeetingLink(e.target.value)}
                  placeholder={t("meetingLinkPlaceholder")}
                />
              </div>
            )}

            <div className="flex flex-wrap items-center gap-4">
              <label
                htmlFor="slot-bulk-toggle"
                className="min-h-hd-target text-hd-small flex cursor-pointer items-center gap-2 font-medium"
              >
                <input
                  id="slot-bulk-toggle"
                  type="checkbox"
                  checked={bulkMode}
                  onChange={(e) => setBulkMode(e.target.checked)}
                  className="h-4 w-4"
                />
                {t("bulkToggle")}
              </label>

              {bulkMode && (
                <div className="flex items-center gap-2">
                  <Label htmlFor="slot-interval">{t("intervalLabel")}</Label>
                  <Select
                    id="slot-interval"
                    value={String(intervalMinutes)}
                    onChange={(e) => setIntervalMinutes(Number(e.target.value))}
                    className="rounded-hd-field border-hd-border text-hd-small bg-hd-surface-muted min-h-hd-target border px-3"
                  >
                    {[15, 20, 30, 45, 60].map((mins) => (
                      <option key={mins} value={mins}>
                        {t("intervalMinutes", { minutes: mins })}
                      </option>
                    ))}
                  </Select>
                </div>
              )}
            </div>

            {bulkMode && (
              <p className="text-hd-caption text-hd-text-secondary">
                {t("bulkPreview", { count: previewPayloads.length })}
              </p>
            )}

            {createError && (
              <p
                role="alert"
                className="rounded-hd-field bg-hd-danger-background text-hd-danger p-3 text-sm font-medium"
              >
                {createError}
              </p>
            )}

            <Button type="submit" disabled={creating} className="gap-1.5">
              <CalendarPlus className="h-4 w-4" />
              {t(creating ? "creatingButton" : "createButton")}
            </Button>
          </form>
        </CardContent>
      </Card>

      <div className="flex flex-wrap items-center justify-between gap-3">
        <h2 className="text-hd-h2 text-hd-primary dark:text-hd-text-primary font-bold">
          {t("slotSectionTitle", {
            from: weekFromFormatted,
            to: weekToFormatted,
          })}
        </h2>
        <div className="flex items-center gap-2">
          <Label htmlFor="schedule-status-filter">{t("filterStatus")}</Label>
          <Select
            id="schedule-status-filter"
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="rounded-hd-field border-hd-border text-hd-small bg-hd-surface-muted min-h-hd-target border px-3"
          >
            <option value="all">{t("filterAll")}</option>
            <option value="booked">{t("filterBooked")}</option>
            <option value="fulfilled">{t("filterFulfilled")}</option>
            <option value="cancelled">{t("filterCancelled")}</option>
          </Select>
        </div>
      </div>

      {loadError && (
        <ErrorState retry={() => setRevision((prev) => prev + 1)}>{loadError}</ErrorState>
      )}
      {loading && <LoadingSkeleton />}

      {!loading && !loadError && !hasAnyItems && (
        <EmptyState>
          <span className="font-semibold">{t("weekEmptyTitle")}</span>{" "}
          {t("weekEmptyAction")}
        </EmptyState>
      )}

      {!loading && !loadError && (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-4 xl:grid-cols-7">
          {weekDays.map((dayKey) => {
            const daySlots = slots
              .filter((s) => getPakistanDayKey(s.startTime) === dayKey)
              .sort(
                (a, b) =>
                  new Date(a.startTime).getTime() - new Date(b.startTime).getTime()
              );
            const dayAppts = appointments
              .filter((a) => getPakistanDayKey(a.startTime) === dayKey)
              .sort(
                (a, b) =>
                  new Date(a.startTime).getTime() - new Date(b.startTime).getTime()
              );

            return (
              <Card key={dayKey} className="flex flex-col">
                <CardHeader className="pb-2">
                  <CardTitle className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
                    {formatDate(dayKey, locale)}
                  </CardTitle>
                </CardHeader>
                <CardContent className="flex-1 space-y-3">
                  {daySlots.length === 0 && dayAppts.length === 0 && (
                    <p className="text-hd-caption text-hd-text-secondary">
                      {t("dayEmpty")}
                    </p>
                  )}

                  {dayAppts.map((appt) => {
                    const patientName = [
                      appt.patient?.givenName,
                      appt.patient?.familyName,
                    ]
                      .filter(Boolean)
                      .join(" ")
                      .trim();
                    const startMs = new Date(appt.startTime).getTime();
                    const canCancel =
                      CANCELLABLE_STATUSES.has(appt.status) && nowMs < startMs;
                    const canComplete =
                      COMPLETABLE_STATUSES.has(appt.status) && nowMs >= startMs;
                    const feeDisplay =
                      appt.feeAmount != null
                        ? formatCurrencyPkr(
                            Number(appt.feeAmount),
                            locale,
                            appt.feeCurrency || "PKR"
                          )
                        : t("feeTbd");

                    return (
                      <div
                        key={`appt-${appt.id}`}
                        className="border-hd-border bg-hd-surface-muted rounded-hd-field space-y-2 border p-2.5"
                      >
                        <div className="flex flex-wrap items-center justify-between gap-1">
                          <span className="text-hd-small font-semibold">
                            {patientName || appt.patientId}
                          </span>
                          <StatusChip domain="appointment-status" value={appt.status} />
                        </div>
                        <p className="text-hd-caption text-hd-text-secondary flex items-center gap-1">
                          <Clock className="h-3.5 w-3.5 shrink-0" />
                          <span>
                            {formatPakistanTimeRange(
                              appt.startTime,
                              appt.endTime,
                              locale
                            )}
                          </span>
                        </p>
                        <div className="flex flex-wrap gap-1.5">
                          <Badge variant="outline">
                            {appt.appointmentType === "online"
                              ? t("typeOnline")
                              : t("typeInPerson")}
                          </Badge>
                          <Badge variant="secondary">
                            {appt.feeBand === "night" ? t("bandNight") : t("bandDay")} •{" "}
                            {feeDisplay}
                          </Badge>
                          <Badge
                            variant={
                              appt.paymentStatus === "paid" ? "secondary" : "outline"
                            }
                          >
                            {appt.paymentMethod === "online_test"
                              ? tr("paymentMethodOnline")
                              : tr("paymentMethodClinic")}
                            {" • "}
                            {paymentStatusLabel(appt.paymentStatus)}
                          </Badge>
                        </div>
                        <div className="flex flex-wrap gap-1.5 pt-1">
                          <Button
                            type="button"
                            variant="outline"
                            onClick={() => setDetailsTarget(appt)}
                          >
                            {t("viewDetails")}
                          </Button>
                          {canMarkClinicPaid(appt) && (
                            <Button
                              type="button"
                              variant="outline"
                              disabled={markingPaidId === appt.id}
                              onClick={() => void handleMarkPaidAtClinic(appt)}
                              className="gap-1"
                            >
                              <Banknote className="h-3.5 w-3.5" />
                              {tr("markPaidAtClinic")}
                            </Button>
                          )}
                          {canComplete && (
                            <Button
                              type="button"
                              onClick={() => {
                                setCompleteNotes("");
                                setCompleteError(null);
                                setCompleteTarget(appt);
                              }}
                            >
                              {t("completeButton")}
                            </Button>
                          )}
                          {canCancel && (
                            <Button
                              type="button"
                              variant="destructive"
                              onClick={() => setCancelTarget(appt)}
                            >
                              {t("cancelAppointment")}
                            </Button>
                          )}
                        </div>
                      </div>
                    );
                  })}

                  {daySlots.map((slot) => {
                    const feeDisplay =
                      slot.feeAmount != null
                        ? formatCurrencyPkr(
                            Number(slot.feeAmount),
                            locale,
                            slot.feeCurrency || "PKR"
                          )
                        : t("feeTbd");

                    return (
                      <div
                        key={`slot-${slot.id}`}
                        className="border-hd-border rounded-hd-field space-y-2 border p-2.5"
                      >
                        <div className="flex flex-wrap items-center justify-between gap-1">
                          <span className="text-hd-caption font-semibold">
                            {formatPakistanTimeRange(
                              slot.startTime,
                              slot.endTime,
                              locale
                            )}
                          </span>
                          <Badge variant={slot.isBooked ? "secondary" : "outline"}>
                            {slot.isBooked ? t("bookedBadge") : t("freeBadge")}
                          </Badge>
                        </div>
                        <div className="flex flex-wrap gap-1.5">
                          <Badge variant="outline">
                            {slot.slotType === "online"
                              ? t("typeOnline")
                              : t("typeInPerson")}
                          </Badge>
                          <Badge variant="outline">
                            {slot.feeBand === "night" ? t("bandNight") : t("bandDay")} •{" "}
                            {feeDisplay}
                          </Badge>
                        </div>
                        {!slot.isBooked && (
                          <Button
                            type="button"
                            variant="destructive"
                            className="w-full gap-1.5"
                            onClick={() => setDeleteTarget(slot)}
                          >
                            <Trash2 className="h-4 w-4" />
                            {t("deleteSlot")}
                          </Button>
                        )}
                      </div>
                    );
                  })}
                </CardContent>
              </Card>
            );
          })}
        </div>
      )}

      {deleteTarget && (
        <ConfirmDialog
          title={t("deleteSlotTitle")}
          consequence={t("deleteSlotConsequence", {
            timeRange: `${formatDate(deleteTarget.startTime, locale)} ${formatPakistanTimeRange(
              deleteTarget.startTime,
              deleteTarget.endTime,
              locale
            )}`,
          })}
          action={t("deleteSlot")}
          onConfirm={handleConfirmDeleteSlot}
          onClose={() => setDeleteTarget(null)}
        />
      )}

      {cancelTarget && (
        <ConfirmDialog
          title={t("cancelTitle")}
          consequence={t("cancelConsequence")}
          action={t("cancelAppointment")}
          reasonRequired
          onConfirm={handleConfirmCancelAppointment}
          onClose={() => setCancelTarget(null)}
        />
      )}

      {completeTarget && (
        <Modal
          label={t("completeTitle")}
          busy={completing}
          onClose={() => {
            if (!completing) setCompleteTarget(null);
          }}
        >
          <form
            className="space-y-4"
            onSubmit={(e) => void handleConfirmCompleteAppointment(e)}
          >
            <h2 className="font-bold">{t("completeTitle")}</h2>
            <p>{t("completeConsequence")}</p>
            <label htmlFor={notesFieldId} className="block space-y-2">
              {t("completeNotesLabel")}
              <textarea
                id={notesFieldId}
                rows={3}
                disabled={completing}
                value={completeNotes}
                onChange={(e) => setCompleteNotes(e.target.value)}
                className="min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface block w-full border p-2"
              />
            </label>
            {completeError && (
              <p
                role="alert"
                className="rounded-hd-field bg-hd-danger-background text-hd-danger p-2 text-sm"
              >
                {completeError}
              </p>
            )}
            <div className="flex flex-wrap gap-2">
              <Button
                type="button"
                variant="outline"
                data-initial-focus
                disabled={completing}
                onClick={() => setCompleteTarget(null)}
              >
                {t("close")}
              </Button>
              <Button type="submit" disabled={completing}>
                {t(completing ? "completing" : "completeConfirm")}
              </Button>
            </div>
          </form>
        </Modal>
      )}

      {detailsTarget && (
        <Modal
          label={t("appointmentDetailsTitle")}
          onClose={() => setDetailsTarget(null)}
        >
          <div className="space-y-4">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h2 className="text-hd-h2 font-bold">{t("appointmentDetailsTitle")}</h2>
              <StatusChip domain="appointment-status" value={detailsTarget.status} />
            </div>

            <dl className="text-hd-small space-y-2">
              <div>
                <dt className="text-hd-text-secondary font-medium">
                  {t("patientLabel")}
                </dt>
                <dd className="font-semibold">
                  {[detailsTarget.patient?.givenName, detailsTarget.patient?.familyName]
                    .filter(Boolean)
                    .join(" ")
                    .trim() || detailsTarget.patientId}
                </dd>
              </div>
              {detailsTarget.organizationName && (
                <div>
                  <dt className="text-hd-text-secondary font-medium">
                    {t("clinicLabel")}
                  </dt>
                  <dd>{detailsTarget.organizationName}</dd>
                </div>
              )}
              <div>
                <dt className="text-hd-text-secondary font-medium">{t("timeLabel")}</dt>
                <dd>
                  {formatDate(detailsTarget.startTime, locale)} •{" "}
                  {formatPakistanTimeRange(
                    detailsTarget.startTime,
                    detailsTarget.endTime,
                    locale
                  )}
                </dd>
              </div>
              <div>
                <dt className="text-hd-text-secondary font-medium">{t("feeLabel")}</dt>
                <dd>
                  {detailsTarget.feeBand === "night" ? t("bandNight") : t("bandDay")} •{" "}
                  {detailsTarget.feeAmount != null
                    ? formatCurrencyPkr(
                        Number(detailsTarget.feeAmount),
                        locale,
                        detailsTarget.feeCurrency || "PKR"
                      )
                    : t("feeTbd")}
                </dd>
              </div>
              <div>
                <dt className="text-hd-text-secondary font-medium">
                  {tr("paymentMethodLabel")}
                </dt>
                <dd>
                  {detailsTarget.paymentMethod === "online_test"
                    ? tr("paymentMethodOnline")
                    : tr("paymentMethodClinic")}
                  {" • "}
                  {paymentStatusLabel(detailsTarget.paymentStatus)}
                </dd>
              </div>
              {detailsTarget.reason && (
                <div>
                  <dt className="text-hd-text-secondary font-medium">
                    {t("reasonLabel")}
                  </dt>
                  <dd>{detailsTarget.reason}</dd>
                </div>
              )}
              {detailsTarget.meetingLink && (
                <div>
                  <dt className="text-hd-text-secondary font-medium">
                    {t("meetingLinkReadLabel")}
                  </dt>
                  <dd dir="ltr" className="font-mono text-xs break-all">
                    {detailsTarget.meetingLink}
                  </dd>
                </div>
              )}
              {detailsTarget.cancelReason && (
                <div>
                  <dt className="text-hd-text-secondary font-medium">
                    {t("cancelReasonLabel")}
                  </dt>
                  <dd>{detailsTarget.cancelReason}</dd>
                </div>
              )}
              {detailsTarget.encounterId && (
                <div>
                  <Badge variant="outline">{t("encounterLinked")}</Badge>
                </div>
              )}
            </dl>

            {COMPLETABLE_STATUSES.has(detailsTarget.status) &&
              nowMs < new Date(detailsTarget.startTime).getTime() && (
                <p className="text-hd-caption text-hd-text-secondary">
                  {t("completeWaitHint")}
                </p>
              )}

            <div className="flex flex-wrap gap-2 pt-2">
              <Button
                type="button"
                variant="outline"
                data-initial-focus
                onClick={() => setDetailsTarget(null)}
              >
                {t("close")}
              </Button>
              {canMarkClinicPaid(detailsTarget) && (
                <Button
                  type="button"
                  variant="outline"
                  disabled={markingPaidId === detailsTarget.id}
                  onClick={() => void handleMarkPaidAtClinic(detailsTarget)}
                  className="gap-1.5"
                >
                  <Banknote className="h-4 w-4" />
                  {tr("markPaidAtClinic")}
                </Button>
              )}
              {COMPLETABLE_STATUSES.has(detailsTarget.status) &&
                nowMs >= new Date(detailsTarget.startTime).getTime() && (
                  <Button
                    type="button"
                    onClick={() => {
                      const target = detailsTarget;
                      setDetailsTarget(null);
                      setCompleteNotes("");
                      setCompleteError(null);
                      setCompleteTarget(target);
                    }}
                  >
                    {t("completeButton")}
                  </Button>
                )}
              {CANCELLABLE_STATUSES.has(detailsTarget.status) &&
                nowMs < new Date(detailsTarget.startTime).getTime() && (
                  <Button
                    type="button"
                    variant="destructive"
                    onClick={() => {
                      const target = detailsTarget;
                      setDetailsTarget(null);
                      setCancelTarget(target);
                    }}
                  >
                    {t("cancelAppointment")}
                  </Button>
                )}
            </div>
          </div>
        </Modal>
      )}
    </div>
  );
}
