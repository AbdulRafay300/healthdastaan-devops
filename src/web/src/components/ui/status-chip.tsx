import { useTranslations } from "next-intl";

const tones: Record<string, string> = {
  "consent-status-active": "success",
  "consent-status-withdrawn": "danger",
  "consent-status-expired": "warning",
  "consent-access-read": "info",
  "consent-access-write": "warning",
  "doctor-verification-pending": "warning",
  "doctor-verification-approved": "success",
  "doctor-verification-rejected": "danger",
  "doctor-verification-cancelled": "danger",
  "clinic-hospital-status-pending": "warning",
  "clinic-hospital-status-verified": "success",
  "clinic-hospital-status-suspended": "danger",
  "clinic-hospital-status-rejected": "danger",
  "user-status-pending_verification": "warning",
  "user-status-active": "success",
  "user-status-suspended": "danger",
  "user-status-locked": "danger",
  "user-status-pending": "warning",
  "user-status-blocked": "danger",
  "record-verification-unconfirmed": "warning",
  "record-verification-provisional": "warning",
  "record-verification-differential": "info",
  "record-verification-confirmed": "success",
  "record-verification-refuted": "danger",
  "record-verification-entered_in_error": "danger",
  "appointment-status-proposed": "info",
  "appointment-status-pending": "warning",
  "appointment-status-booked": "success",
  "appointment-status-arrived": "info",
  "appointment-status-fulfilled": "success",
  "appointment-status-cancelled": "danger",
  "appointment-status-noshow": "warning",
  "appointment-status-entered_in_error": "danger",
  "sync-status-pending": "warning",
  "sync-status-processing": "info",
  "sync-status-synced": "success",
  "sync-status-failed": "danger",
};
const styles: Record<string, string> = {
  success: "bg-hd-success-background text-hd-success",
  warning: "bg-hd-warning-background text-hd-warning",
  danger: "bg-hd-danger-background text-hd-danger",
  info: "bg-hd-info-background text-hd-info",
};
export function StatusChip({ domain, value }: { domain: string; value: string }) {
  const t = useTranslations("statusCatalogue");
  const key = domain + "-" + value.replaceAll("-", "_");
  const known = Object.hasOwn(tones, key);
  return (
    <span
      className={
        "text-hd-small rounded-hd-pill inline-flex px-3 py-1 " +
        styles[known ? tones[key] : "info"]
      }
    >
      {t(known ? key : "unknown")}
    </span>
  );
}
