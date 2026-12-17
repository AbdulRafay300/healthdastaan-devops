"use client";

import { useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import { Mail, Phone, ShieldCheck } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { FormField, OtpInput } from "@/components/ui/auth-fields";
import { Modal } from "@/components/ui/modal";
import { useAlert } from "@/components/ui/alert-system";
import type { AuthUserDto, OtpChannel } from "@/features/auth/auth-contracts";
import { authService } from "@/features/auth/auth-service";
import {
  emailAddress,
  formatPkPhoneInputMask,
  otpCode,
  pkMobilePhone,
} from "@/features/auth/field-rules";
import { formatPakistanPhone } from "@/lib/display-formats";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";

export function ContactVerificationCard({
  user,
  onUpdated,
}: {
  user: AuthUserDto;
  onUpdated: () => Promise<void> | void;
}) {
  const t = useTranslations("refinement");
  const authCopy = useTranslations("authCopy");
  const locale = useLocale();
  const { success: announceSuccess } = useAlert();

  const [modalChannel, setModalChannel] = useState<OtpChannel | null>(null);
  const [modalMode, setModalMode] = useState<"verify" | "change">("verify");
  const [newValue, setNewValue] = useState("");
  const [codeSent, setCodeSent] = useState(false);
  const [otpValue, setOtpValue] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);

  const unverified = new Set(user.unverifiedChannels ?? []);
  const phoneUnverified = unverified.has("phone") || !user.phone;
  const emailUnverified = unverified.has("email") || !user.email;

  const openModal = (channel: OtpChannel, mode: "verify" | "change") => {
    setModalChannel(channel);
    setModalMode(mode);
    setNewValue("");
    setCodeSent(false);
    setOtpValue("");
    setError(null);
    setErrorRef(null);
  };

  const handleSendCode = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!modalChannel) return;
    setError(null);
    setErrorRef(null);

    let normalizedNewValue: string | undefined;
    if (modalMode === "change") {
      if (modalChannel === "phone") {
        const parsed = pkMobilePhone.safeParse(newValue);
        if (!parsed.success) {
          setError(authCopy("validateMobilePk"));
          return;
        }
        normalizedNewValue = parsed.data;
      } else {
        const parsed = emailAddress.safeParse(newValue);
        if (!parsed.success) {
          setError(authCopy("validateProfessionalEmail"));
          return;
        }
        normalizedNewValue = parsed.data;
      }
    }

    setBusy(true);
    try {
      await authService.startContactVerification({
        channel: modalChannel,
        ...(normalizedNewValue ? { newValue: normalizedNewValue } : {}),
      });
      setCodeSent(true);
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setBusy(false);
    }
  };

  const handleConfirmOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!modalChannel) return;
    setError(null);
    setErrorRef(null);

    const parsed = otpCode.safeParse(otpValue.trim());
    if (!parsed.success) {
      setError(authCopy("validateOtp"));
      return;
    }

    setBusy(true);
    try {
      await authService.confirmContactVerification({
        channel: modalChannel,
        code: parsed.data,
      });
      announceSuccess(t("contactUpdated"));
      setModalChannel(null);
      await onUpdated();
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setBusy(false);
    }
  };

  return (
    <Card>
      <CardHeader>
        <div className="flex items-center gap-2">
          <ShieldCheck className="text-hd-secondary h-5 w-5" />
          <CardTitle className="text-hd-body text-hd-primary dark:text-hd-text-primary font-bold">
            {t("contactsTitle")}
          </CardTitle>
        </div>
        <CardDescription className="text-hd-caption">
          {authCopy("enterOtp")}
        </CardDescription>
      </CardHeader>
      <CardContent className="space-y-4">
        <div className="border-hd-border rounded-hd-field flex flex-wrap items-center justify-between gap-3 border p-3">
          <div className="flex items-center gap-2.5">
            <Mail className="text-hd-secondary h-4 w-4 shrink-0" />
            <div>
              <p className="text-hd-small font-semibold" dir="ltr">
                {user.email || "—"}
              </p>
              <Badge variant={emailUnverified ? "outline" : "secondary"}>
                {emailUnverified ? t("unverified") : t("verified")}
              </Badge>
            </div>
          </div>
          <div className="flex flex-wrap gap-2">
            {emailUnverified && user.email && (
              <Button
                type="button"
                variant="outline"
                onClick={() => openModal("email", "verify")}
              >
                {t("verifyEmail")}
              </Button>
            )}
            <Button
              type="button"
              variant="outline"
              onClick={() => openModal("email", "change")}
            >
              {t("newEmail")}
            </Button>
          </div>
        </div>

        <div className="border-hd-border rounded-hd-field flex flex-wrap items-center justify-between gap-3 border p-3">
          <div className="flex items-center gap-2.5">
            <Phone className="text-hd-secondary h-4 w-4 shrink-0" />
            <div>
              <p className="text-hd-small font-semibold" dir="ltr">
                {user.phone ? formatPakistanPhone(user.phone) : "—"}
              </p>
              <Badge variant={phoneUnverified ? "outline" : "secondary"}>
                {phoneUnverified ? t("unverified") : t("verified")}
              </Badge>
            </div>
          </div>
          <div className="flex flex-wrap gap-2">
            {phoneUnverified && user.phone && (
              <Button
                type="button"
                variant="outline"
                onClick={() => openModal("phone", "verify")}
              >
                {t("verifyPhone")}
              </Button>
            )}
            <Button
              type="button"
              variant="outline"
              onClick={() => openModal("phone", "change")}
            >
              {t("newPhone")}
            </Button>
          </div>
        </div>
      </CardContent>

      {modalChannel && (
        <Modal
          label={modalChannel === "phone" ? t("verifyPhone") : t("verifyEmail")}
          busy={busy}
          onClose={() => {
            if (!busy) setModalChannel(null);
          }}
        >
          <div className="space-y-4">
            <h2 className="text-hd-h2 font-bold">
              {modalMode === "change"
                ? modalChannel === "phone"
                  ? t("newPhone")
                  : t("newEmail")
                : modalChannel === "phone"
                  ? t("verifyPhone")
                  : t("verifyEmail")}
            </h2>

            {error && (
              <div
                role="alert"
                className="rounded-hd-field bg-hd-danger-background text-hd-danger space-y-1 p-3 text-sm"
              >
                <p>{error}</p>
                {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
              </div>
            )}

            {!codeSent ? (
              <form onSubmit={(e) => void handleSendCode(e)} className="space-y-4">
                {modalMode === "change" && (
                  <FormField
                    id="contact-change-value"
                    label={modalChannel === "phone" ? t("newPhone") : t("newEmail")}
                    required
                    hint={modalChannel === "phone" ? authCopy("phoneExample") : undefined}
                  >
                    <Input
                      id="contact-change-value"
                      dir="ltr"
                      type={modalChannel === "phone" ? "tel" : "email"}
                      placeholder={
                        modalChannel === "phone" ? "0300-1234567" : "doctor@example.com"
                      }
                      value={newValue}
                      onChange={(e) =>
                        setNewValue(
                          modalChannel === "phone"
                            ? formatPkPhoneInputMask(e.target.value)
                            : e.target.value
                        )
                      }
                    />
                  </FormField>
                )}
                <div className="flex flex-wrap gap-2">
                  <Button
                    type="button"
                    variant="outline"
                    data-initial-focus
                    disabled={busy}
                    onClick={() => setModalChannel(null)}
                  >
                    {authCopy("cancel") || "Cancel"}
                  </Button>
                  <Button type="submit" disabled={busy}>
                    {t("sendCode")}
                  </Button>
                </div>
              </form>
            ) : (
              <form onSubmit={(e) => void handleConfirmOtp(e)} className="space-y-4">
                <FormField id="contact-otp-code" label={t("enterSixDigit")} required>
                  <OtpInput
                    id="contact-otp-code"
                    inputMode="numeric"
                    maxLength={6}
                    placeholder="123456"
                    value={otpValue}
                    onChange={(e) => setOtpValue(e.target.value)}
                    className="text-center font-mono font-bold tracking-widest"
                  />
                </FormField>
                <div className="flex flex-wrap gap-2">
                  <Button
                    type="button"
                    variant="outline"
                    data-initial-focus
                    disabled={busy}
                    onClick={() => setModalChannel(null)}
                  >
                    {authCopy("cancel") || "Cancel"}
                  </Button>
                  <Button type="submit" disabled={busy}>
                    {t("confirmCode")}
                  </Button>
                </div>
              </form>
            )}
          </div>
        </Modal>
      )}
    </Card>
  );
}
