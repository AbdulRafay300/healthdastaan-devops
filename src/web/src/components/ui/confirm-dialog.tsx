"use client";
import { Modal } from "./modal";
import { Button } from "@/components/ui/button";

import { useId, useState, type FormEvent } from "react";
import { useTranslations } from "next-intl";

export function ConfirmDialog({
  title,
  consequence,
  action,
  reasonRequired,
  onConfirm,
  onClose,
}: {
  title: string;
  consequence: string;
  action: string;
  reasonRequired?: boolean;
  onConfirm: (reason: string) => Promise<void>;
  onClose: () => void;
}) {
  const t = useTranslations("workspace");
  const reasonId = useId();
  const [reason, setReason] = useState("");
  const [busy, setBusy] = useState(false);
  const [failed, setFailed] = useState(false);
  async function submit(event: FormEvent) {
    event.preventDefault();
    setBusy(true);
    setFailed(false);
    try {
      await onConfirm(reason.trim());
      onClose();
    } catch {
      setFailed(true);
    } finally {
      setBusy(false);
    }
  }
  return (
    <Modal label={title} busy={busy} onClose={onClose}>
      <form className="space-y-4" onSubmit={submit}>
        <h2 className="font-bold">{title}</h2>
        <p>{consequence}</p>
        {reasonRequired && (
          <label htmlFor={reasonId} className="block space-y-2">
            {t("reason")}{" "}
            <textarea
              id={reasonId}
              className="min-h-hd-target rounded-hd-field border-hd-border bg-hd-surface block w-full border p-2"
              required
              value={reason}
              onChange={(event) => setReason(event.target.value)}
            />
          </label>
        )}
        {failed && <p role="alert">{t("actionFailed")}</p>}
        <Button
          type="button"
          variant="outline"
          data-initial-focus
          onClick={onClose}
          disabled={busy}
        >
          {t("cancel")}
        </Button>
        <Button
          type="submit"
          variant="destructive"
          disabled={busy || Boolean(reasonRequired && !reason.trim())}
        >
          {action}
        </Button>
      </form>
    </Modal>
  );
}
