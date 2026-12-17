const pakistanTimeZone = "Asia/Karachi";

export function formatDate(value: string, locale: string): string {
  const date = new Date(value);
  if (Number.isNaN(date.valueOf())) return "—";
  const parts = new Intl.DateTimeFormat(locale, {
    day: "2-digit",
    month: "short",
    year: "numeric",
    timeZone: /^\d{4}-\d{2}-\d{2}$/.test(value) ? "UTC" : pakistanTimeZone,
    numberingSystem: "latn",
  }).formatToParts(date);
  return ["day", "month", "year"]
    .map((type) => parts.find((part) => part.type === type)?.value ?? "")
    .join(" ");
}

export function formatPakistanTime(date: Date, locale: string): string {
  return (
    new Intl.DateTimeFormat(locale, {
      hour: "numeric",
      minute: "2-digit",
      hour12: true,
      timeZone: pakistanTimeZone,
      numberingSystem: "latn",
    }).format(date) + " PKT"
  );
}

export function formatPakistanTimeRange(
  startIso: string,
  endIso: string,
  locale: string
): string {
  const start = new Date(startIso);
  const end = new Date(endIso);
  if (Number.isNaN(start.valueOf()) || Number.isNaN(end.valueOf())) return "—";
  const fmt = new Intl.DateTimeFormat(locale, {
    hour: "numeric",
    minute: "2-digit",
    hour12: true,
    timeZone: pakistanTimeZone,
    numberingSystem: "latn",
  });
  return `${fmt.format(start)} – ${fmt.format(end)} PKT`;
}

export function formatCurrencyPkr(
  amount: number | null | undefined,
  locale: string,
  currency = "PKR"
): string {
  if (amount === null || amount === undefined || Number.isNaN(amount)) return "—";
  const formatted = new Intl.NumberFormat(locale, {
    numberingSystem: "latn",
    maximumFractionDigits: 2,
  }).format(amount);
  const normalized = (currency || "PKR").toUpperCase();
  if (normalized === "PKR") {
    return locale === "ur" ? `${formatted} روپے` : `Rs ${formatted}`;
  }
  return `${normalized} ${formatted}`;
}

export function getPakistanDayKey(value: Date | string): string {
  const date = typeof value === "string" ? new Date(value) : value;
  if (Number.isNaN(date.valueOf())) return "";
  const parts = new Intl.DateTimeFormat("en-CA", {
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    timeZone: pakistanTimeZone,
    numberingSystem: "latn",
  }).formatToParts(date);
  const y = parts.find((p) => p.type === "year")?.value ?? "";
  const m = parts.find((p) => p.type === "month")?.value ?? "";
  const d = parts.find((p) => p.type === "day")?.value ?? "";
  return `${y}-${m}-${d}`;
}

export function addDaysToPktDayKey(dayKey: string, deltaDays: number): string {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(dayKey);
  if (!match) return dayKey;
  const dt = new Date(
    Date.UTC(Number(match[1]), Number(match[2]) - 1, Number(match[3]) + deltaDays)
  );
  const y = dt.getUTCFullYear();
  const m = String(dt.getUTCMonth() + 1).padStart(2, "0");
  const d = String(dt.getUTCDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

export function getPakistanWeekStart(dayKey: string): string {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(dayKey);
  if (!match) return dayKey;
  const dt = new Date(Date.UTC(Number(match[1]), Number(match[2]) - 1, Number(match[3])));
  // Monday-based week (Mon = 0 .. Sun = 6)
  const dayOfWeek = (dt.getUTCDay() + 6) % 7;
  return addDaysToPktDayKey(dayKey, -dayOfWeek);
}

export function getPakistanWeekDays(weekStartKey: string): string[] {
  return Array.from({ length: 7 }, (_, i) => addDaysToPktDayKey(weekStartKey, i));
}

export function pakistanWallClockToIsoUtc(dayKey: string, hhmm: string): string {
  const dMatch = /^(\d{4})-(\d{2})-(\d{2})$/.exec(dayKey);
  const tMatch = /^(\d{2}):(\d{2})$/.exec(hhmm);
  if (!dMatch || !tMatch) {
    throw new Error("Invalid PKT date or time");
  }
  const utcMs = Date.UTC(
    Number(dMatch[1]),
    Number(dMatch[2]) - 1,
    Number(dMatch[3]),
    Number(tMatch[1]) - 5,
    Number(tMatch[2])
  );
  return new Date(utcMs).toISOString();
}

export interface BulkSlotSpec {
  startTime: string;
  endTime: string;
  slotType: "online" | "in_person";
  meetingLink?: string;
}

export function buildBulkSlotPayloads(params: {
  dayKey: string;
  startTimeHHMM: string;
  endTimeHHMM: string;
  intervalMinutes: number;
  slotType: "online" | "in_person";
  meetingLink?: string;
}): BulkSlotSpec[] {
  if (params.intervalMinutes <= 0) return [];
  const startIso = pakistanWallClockToIsoUtc(params.dayKey, params.startTimeHHMM);
  const endIso = pakistanWallClockToIsoUtc(params.dayKey, params.endTimeHHMM);
  const startMs = new Date(startIso).getTime();
  const endMs = new Date(endIso).getTime();
  if (endMs <= startMs) return [];

  const stepMs = params.intervalMinutes * 60_000;
  const trimmedLink = params.meetingLink?.trim();
  const slots: BulkSlotSpec[] = [];
  for (let cursor = startMs; cursor + stepMs <= endMs; cursor += stepMs) {
    slots.push({
      startTime: new Date(cursor).toISOString(),
      endTime: new Date(cursor + stepMs).toISOString(),
      slotType: params.slotType,
      ...(params.slotType === "online" && trimmedLink
        ? { meetingLink: trimmedLink }
        : {}),
    });
  }
  return slots;
}

export function formatPakistanPhone(value: string): string {
  const mobile = /^(?:0|\+?92)(3\d{2})(\d{7})$/.exec(value.replace(/[ ().-]/g, ""));
  return mobile ? `+92 ${mobile[1]} ${mobile[2]}` : value;
}

export function maskContactNumber(value: string): string {
  if (value.includes("@")) return value;
  if (/[*•x]/i.test(value)) return value;
  const digits = value.replace(/\D/g, "");
  if (/^\d{5}-?\d{7}-?\d$/.test(value) && !value.startsWith("+")) {
    return "XXXXX-XXXXXXX-" + digits.slice(-1);
  }
  if (digits.length < 8 || !/^[+\d ().-]+$/.test(value)) return value;
  const mobile = /^\+92 (3)\d{2} \d{7}$/.exec(formatPakistanPhone(value));
  return (mobile ? "+92 3XX XXXXX" : "••••••") + digits.slice(-2);
}

export function formatPakistanDateTime(
  value: string | undefined,
  locale: string
): string {
  if (!value) return "—";
  const date = new Date(value);
  if (Number.isNaN(date.valueOf())) return "—";
  return `${formatDate(value, locale)}, ${formatPakistanTime(date, locale)}`;
}

export interface VitalComponentInput {
  code?: string;
  codeDisplay?: string;
  valueNumeric?: number | null;
  valueString?: string | null;
  unit?: string | null;
}

export function formatVitalValue(vital: {
  code?: string;
  valueNumeric?: number | null;
  valueString?: string | null;
  unit?: string | null;
  components?: VitalComponentInput[] | null;
}): string {
  if (vital.valueNumeric !== null && vital.valueNumeric !== undefined) {
    return vital.unit
      ? `${vital.valueNumeric} ${vital.unit}`
      : String(vital.valueNumeric);
  }
  if (vital.valueString && vital.valueString.trim()) {
    const trimmed = vital.valueString.trim();
    return vital.unit && !trimmed.includes(vital.unit)
      ? `${trimmed} ${vital.unit}`
      : trimmed;
  }
  if (vital.components && vital.components.length > 0) {
    const systolic = vital.components.find((c) => c.code === "8480-6");
    const diastolic = vital.components.find((c) => c.code === "8462-4");
    const sysVal = systolic?.valueNumeric ?? systolic?.valueString;
    const diaVal = diastolic?.valueNumeric ?? diastolic?.valueString;
    if (
      sysVal !== null &&
      sysVal !== undefined &&
      diaVal !== null &&
      diaVal !== undefined
    ) {
      const unit = systolic?.unit || diastolic?.unit || vital.unit || "mmHg";
      return `${sysVal}/${diaVal} ${unit}`.trim();
    }
    const parts = vital.components
      .map((c) => {
        const val = c.valueNumeric ?? c.valueString;
        if (val === null || val === undefined || val === "") return null;
        return c.unit ? `${val} ${c.unit}` : String(val);
      })
      .filter((part): part is string => Boolean(part));
    if (parts.length > 0) return parts.join(" / ");
  }
  return "—";
}
