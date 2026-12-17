import { z } from "zod";

export const otpCode = z.string().regex(/^[0-9]{6}$/, "Enter the six-digit code");

export const strongPassword = z
  .string()
  .min(8)
  .regex(/[A-Z]/)
  .regex(/[a-z]/)
  .regex(/[0-9]/)
  .regex(/[@$!%*?&#^()_+\-=\[\]{}|;:,.<>]/, "Include a supported symbol");

export function normalizePkMobilePhone(raw: string): string {
  const cleaned = raw.trim().replace(/[\s().-]/g, "");
  const pk = /^(?:0|\+?92)(3[0-9]{9})$/.exec(cleaned);
  return pk ? `+92${pk[1]}` : cleaned;
}

export function normalizeFacilityPhone(raw: string): string {
  const cleaned = raw.trim().replace(/[\s().-]/g, "");
  const pkMobile = /^(?:0|\+?92)(3[0-9]{9})$/.exec(cleaned);
  if (pkMobile) return `+92${pkMobile[1]}`;
  const pkLandline = /^0([2-9][0-9]{8,9})$/.exec(cleaned);
  if (pkLandline) return `+92${pkLandline[1]}`;
  return cleaned;
}

export function normalizeCnicDigits(raw: string): string {
  return raw.trim().replace(/-/g, "");
}

export function normalizePmdcNumber(raw: string): string {
  return raw.trim().toUpperCase().replace(/\s+/g, "");
}

export function normalizePersonName(raw: string): string {
  return raw.trim().replace(/\s+/g, " ");
}

export const pkMobilePhone = z
  .string()
  .trim()
  .transform(normalizePkMobilePhone)
  .refine(
    (value) => /^\+923[0-9]{9}$/.test(value),
    "Enter a valid Pakistani mobile number"
  );

export const facilityPhone = z
  .string()
  .trim()
  .transform(normalizeFacilityPhone)
  .refine(
    (value) => /^\+92[2-9][0-9]{8,10}$/.test(value) || /^\+[1-9][0-9]{7,14}$/.test(value),
    "Enter a valid Pakistani facility phone number"
  );

export const personName = z
  .string()
  .transform(normalizePersonName)
  .refine(
    (value) => value.length >= 2 && value.length <= 100,
    "Enter 2 to 100 characters"
  )
  .refine(
    (value) =>
      /^[a-zA-Z\u0621-\u063A\u0641-\u064A\u0671-\u06D3\u06D5\s.'’-]+$/u.test(value),
    "Enter letters only without digits"
  );

export const emailAddress = z
  .string()
  .trim()
  .toLowerCase()
  .max(254, "Email cannot exceed 254 characters")
  .email("Enter a valid email address");

export const cnicNumber = z
  .string()
  .transform(normalizeCnicDigits)
  .refine((value) => /^[0-9]{13}$/.test(value), "Enter a 13-digit CNIC");

export const optionalCnicNumber = z.union([z.literal(""), cnicNumber]).optional();

export const passportNumber = z
  .string()
  .trim()
  .toUpperCase()
  .refine((value) => /^[A-Z0-9]{6,9}$/.test(value), "Enter a valid passport number");

export const isoCountryCode = z
  .string()
  .trim()
  .toUpperCase()
  .refine((value) => /^[A-Z]{2}$/.test(value), "Enter a 2-letter country code");

export const pmdcNumber = z
  .string()
  .transform(normalizePmdcNumber)
  .refine(
    (value) => /^[0-9]{1,7}-[A-Z]{1,2}$/.test(value),
    "Enter a valid PMDC number (e.g. 12345-P)"
  );

export const dateOfBirth = z
  .string()
  .trim()
  .refine((value) => /^\d{4}-\d{2}-\d{2}$/.test(value), "Enter date as YYYY-MM-DD")
  .refine((value) => {
    const [y, m, d] = value.split("-").map(Number);
    const dt = new Date(Date.UTC(y, m - 1, d));
    if (
      dt.getUTCFullYear() !== y ||
      dt.getUTCMonth() !== m - 1 ||
      dt.getUTCDate() !== d
    ) {
      return false;
    }
    const today = new Date();
    const todayUtc = Date.UTC(
      today.getUTCFullYear(),
      today.getUTCMonth(),
      today.getUTCDate()
    );
    if (dt.getTime() > todayUtc) return false;
    const minYear = today.getUTCFullYear() - 120;
    return y >= minYear;
  }, "Enter a valid past date within 120 years");

export const pkrFeeAmount = z
  .number({ message: "Enter a whole PKR amount" })
  .int("Fee must be a whole PKR amount")
  .min(0, "Fee cannot be negative")
  .max(50000, "Fee cannot exceed PKR 50,000");

export function validateQualificationYear(
  year: number | null | undefined,
  dobValue: string | null | undefined
): boolean {
  if (year === null || year === undefined) return true;
  const currentYear = new Date().getUTCFullYear();
  if (!Number.isInteger(year) || year > currentYear) return false;
  if (!dobValue || !dateOfBirth.safeParse(dobValue).success) return false;
  const birthYear = Number(dobValue.slice(0, 4));
  return year >= birthYear + 16;
}

export const loginIdentifier = z
  .string()
  .trim()
  .transform((value) => {
    if (value.includes("@")) return value.toLowerCase();
    if (/^[0-9]{5}-?[0-9]{7}-?[0-9]$/.test(value)) return value.replaceAll("-", "");
    const normalized = value.replace(/[\s().-]/g, "");
    const pk = /^(?:0|\+?92)(3[0-9]{9})$/.exec(normalized);
    return pk
      ? "+92" + pk[1]
      : normalized.startsWith("+")
        ? normalized
        : "+" + normalized;
  })
  .refine(
    (value) =>
      z.string().email().safeParse(value).success ||
      /^[0-9]{13}$/.test(value) ||
      /^\+[1-9][0-9]{7,14}$/.test(value),
    "Enter a valid email, phone or CNIC"
  );

export const mobilePhone = z
  .string()
  .trim()
  .transform((value) => value.replace(/[\s().-]/g, ""))
  .refine(
    (value) =>
      /^(?:0|\+?92)3[0-9]{9}$/.test(value) || /^\+(?!92)[1-9][0-9]{7,14}$/.test(value),
    "Enter a valid mobile number"
  )
  .transform((value) => (/^(?:0|\+?92)3/.test(value) ? "+92" + value.slice(-10) : value));

export const optionalMobilePhone = z.union([z.literal(""), mobilePhone]).optional();

/** Display input mask: formats 13 digits into 12345-1234567-1 as typed. */
export function formatCnicInputMask(raw: string): string {
  const digits = raw.replace(/\D/g, "").slice(0, 13);
  if (digits.length <= 5) return digits;
  if (digits.length <= 12) return `${digits.slice(0, 5)}-${digits.slice(5)}`;
  return `${digits.slice(0, 5)}-${digits.slice(5, 12)}-${digits.slice(12)}`;
}

/** Display input mask: formats Pakistani mobile numbers nicely (0300-1234567 or +923001234567). */
export function formatPkPhoneInputMask(raw: string): string {
  const trimmed = raw.trim();
  if (trimmed.startsWith("+")) {
    return "+" + trimmed.slice(1).replace(/\D/g, "").slice(0, 12);
  }
  const digits = trimmed.replace(/\D/g, "").slice(0, 11);
  if (digits.startsWith("03") && digits.length > 4) {
    return `${digits.slice(0, 4)}-${digits.slice(4)}`;
  }
  return digits;
}

/** Uppercases and trims PMDC input while typing (e.g., 12345-p -> 12345-P). */
export function formatPmdcInputMask(raw: string): string {
  return raw
    .toUpperCase()
    .replace(/[^0-9A-Z-]/g, "")
    .slice(0, 10);
}
