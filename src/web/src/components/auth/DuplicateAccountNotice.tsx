"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";

export const DUPLICATE_ERROR_CODES = new Set([
  "PHONE_ALREADY_REGISTERED",
  "EMAIL_ALREADY_REGISTERED",
  "NATIONAL_ID_ALREADY_REGISTERED",
  "DUPLICATE_REGISTRATION_NUMBER",
  "ACCOUNT_EXISTS",
  "REGISTRATION_CONFLICT",
]);

export function DuplicateAccountNotice({
  message,
  showRecoveryLinks = true,
}: {
  message: string;
  showRecoveryLinks?: boolean;
}) {
  const copy = useTranslations("authCopy");
  return (
    <div
      role="alert"
      className="rounded-hd-field border-hd-danger/40 bg-hd-danger-background text-hd-small text-hd-danger space-y-1.5 border p-3"
    >
      <p className="font-medium">{message}</p>
      {showRecoveryLinks && (
        <div className="flex flex-wrap items-center gap-3 text-xs font-semibold">
          <Link href="/login" className="text-hd-secondary underline">
            {copy("signIn")}
          </Link>
          <Link href="/forgot-password" className="text-hd-secondary underline">
            {copy("forgotPasswordLink")}
          </Link>
        </div>
      )}
    </div>
  );
}
