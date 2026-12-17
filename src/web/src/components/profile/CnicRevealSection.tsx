"use client";

import { useEffect, useState } from "react";
import { Eye, EyeOff, Shield } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Modal } from "@/components/ui/modal";
import { FormField, PasswordField } from "@/components/ui/auth-fields";
import { profileService } from "@/features/profile/profile-service";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";

const REVEAL_TTL_MS = 30_000;

export function CnicRevealSection({ maskedValue }: { maskedValue?: string }) {
  const t = useTranslations("refinement");
  const locale = useLocale();

  const [modalOpen, setModalOpen] = useState(false);
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);
  const [revealedValue, setRevealedValue] = useState<string | null>(null);
  const [expiresAt, setExpiresAt] = useState<number>(0);
  const [secondsLeft, setSecondsLeft] = useState<number>(0);

  const hideNow = () => {
    setRevealedValue(null);
    setExpiresAt(0);
    setSecondsLeft(0);
  };

  useEffect(() => {
    if (!revealedValue || !expiresAt) return;
    const tick = () => {
      const left = Math.max(0, Math.ceil((expiresAt - Date.now()) / 1000));
      setSecondsLeft(left);
      if (left === 0) {
        setRevealedValue(null);
        setExpiresAt(0);
      }
    };
    tick();
    const id = setInterval(tick, 1000);
    const onVisibility = () => {
      if (document.hidden) hideNow();
    };
    const onBlur = () => hideNow();
    document.addEventListener("visibilitychange", onVisibility);
    window.addEventListener("blur", onBlur);
    return () => {
      clearInterval(id);
      document.removeEventListener("visibilitychange", onVisibility);
      window.removeEventListener("blur", onBlur);
    };
  }, [revealedValue, expiresAt]);

  useEffect(() => {
    return () => {
      setRevealedValue(null);
      setPassword("");
    };
  }, []);

  const handleRevealSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!password) return;
    setBusy(true);
    setError(null);
    setErrorRef(null);
    try {
      const res = await profileService.revealIdentity(password);
      setPassword("");
      setModalOpen(false);
      setRevealedValue(res.value);
      setExpiresAt(Date.now() + REVEAL_TTL_MS);
      setSecondsLeft(30);
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setBusy(false);
    }
  };

  const displayMasked = maskedValue || "*****-*******-*";

  return (
    <div className="space-y-2">
      <Label htmlFor="doc-cnic">{t("cnicLabel")}</Label>
      <div className="flex flex-wrap items-center gap-2">
        <Input
          id="doc-cnic"
          dir="ltr"
          readOnly
          autoComplete="off"
          value={revealedValue ?? displayMasked}
          className={`flex-1 font-mono ${revealedValue ? "select-none" : ""}`}
        />
        {!revealedValue ? (
          <Button
            type="button"
            variant="outline"
            className="gap-1.5"
            onClick={() => {
              setPassword("");
              setError(null);
              setErrorRef(null);
              setModalOpen(true);
            }}
          >
            <Eye className="h-4 w-4" />
            {t("showCnic")}
          </Button>
        ) : (
          <Button type="button" variant="outline" className="gap-1.5" onClick={hideNow}>
            <EyeOff className="h-4 w-4" />
            {t("hideCnic")} ({secondsLeft}s)
          </Button>
        )}
      </div>
      {revealedValue && (
        <p className="text-hd-caption text-hd-text-secondary flex items-center gap-1.5">
          <Shield className="h-3.5 w-3.5 shrink-0" />
          <span>{t("revealNotice")}</span>
        </p>
      )}

      {modalOpen && (
        <Modal
          label={t("revealTitle")}
          busy={busy}
          onClose={() => {
            if (!busy) {
              setPassword("");
              setModalOpen(false);
            }
          }}
        >
          <form onSubmit={(e) => void handleRevealSubmit(e)} className="space-y-4">
            <h2 className="text-hd-h2 font-bold">{t("revealTitle")}</h2>
            <p className="text-hd-small text-hd-text-secondary">{t("revealNotice")}</p>
            <FormField id="cnic-reveal-password" label={t("currentPassword")} required>
              <PasswordField
                id="cnic-reveal-password"
                autoComplete="current-password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
              />
            </FormField>
            {error && (
              <div
                role="alert"
                className="rounded-hd-field bg-hd-danger-background text-hd-danger space-y-1 p-3 text-sm"
              >
                <p>{error}</p>
                {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
              </div>
            )}
            <div className="flex flex-wrap gap-2">
              <Button
                type="button"
                variant="outline"
                data-initial-focus
                disabled={busy}
                onClick={() => {
                  setPassword("");
                  setModalOpen(false);
                }}
              >
                {t("hideCnic")}
              </Button>
              <Button type="submit" disabled={busy || !password}>
                {t("confirmReveal")}
              </Button>
            </div>
          </form>
        </Modal>
      )}
    </div>
  );
}
