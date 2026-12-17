"use client";
import { Button } from "@/components/ui/button";

import { useTranslations } from "next-intl";
import React, { useEffect, useState, useSyncExternalStore } from "react";
import { createPortal } from "react-dom";
import { AlertTriangle, Loader2, LogOut } from "lucide-react";

const emptySubscribe = () => () => {};

interface LogoutConfirmDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  onConfirm: () => Promise<void> | void;
}

export function LogoutConfirmDialog({
  open,
  onOpenChange,
  onConfirm,
}: LogoutConfirmDialogProps) {
  const copy = useTranslations("authCopy");
  const workspace = useTranslations("workspace");
  const [isSubmitting, setIsSubmitting] = useState(false);
  const mounted = useSyncExternalStore(
    emptySubscribe,
    () => true,
    () => false
  );

  useEffect(() => {
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape" && !isSubmitting) {
        onOpenChange(false);
      }
    };

    if (open) {
      window.addEventListener("keydown", handleKeyDown);
      document.body.style.overflow = "hidden";
    }

    return () => {
      window.removeEventListener("keydown", handleKeyDown);
      document.body.style.overflow = "";
    };
  }, [open, isSubmitting, onOpenChange]);

  if (!open || !mounted) return null;

  const handleConfirm = async () => {
    setIsSubmitting(true);
    try {
      await onConfirm();
    } finally {
      setIsSubmitting(false);
      onOpenChange(false);
    }
  };

  const dialogContent = (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="logout-dialog-title"
      className="fixed inset-0 z-[100] flex items-center justify-center overflow-y-auto p-4 sm:p-6"
    >
      {/* Dimmed full-screen backdrop */}
      <div
        className="bg-hd-text-primary/40 fixed inset-0 backdrop-blur-sm transition-opacity"
        onClick={() => {
          if (!isSubmitting) onOpenChange(false);
        }}
      />

      {/* Modal Dialog Card */}
      <div className="rounded-hd-xlarge border-hd-border bg-hd-surface relative z-10 my-auto w-full max-w-md overflow-hidden border p-6 shadow-2xl transition-all sm:p-7">
        <div className="flex items-start gap-4">
          <div className="rounded-hd-xlarge bg-hd-danger-background text-hd-danger flex h-12 w-12 shrink-0 items-center justify-center">
            <AlertTriangle className="h-6 w-6" />
          </div>
          <div className="space-y-1">
            <h2
              id="logout-dialog-title"
              className="text-hd-h3 text-hd-primary dark:text-hd-text-primary font-extrabold tracking-tight"
            >
              {copy("signOutConfirm")}
            </h2>
            <p className="text-hd-caption text-hd-text-secondary leading-relaxed">
              {workspace("signOutDescription")}
            </p>
          </div>
        </div>

        <div className="mt-6 flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
          <Button
            type="button"
            variant="outline"
            disabled={isSubmitting}
            onClick={() => onOpenChange(false)}
            className="text-hd-caption h-10 font-semibold"
          >
            {copy("staySigned")}
          </Button>
          <Button
            type="button"
            disabled={isSubmitting}
            onClick={handleConfirm}
            className="bg-hd-destructive-fill text-hd-caption text-hd-destructive-foreground hover:bg-hd-danger dark:bg-hd-danger-background dark:hover:bg-hd-danger-background h-10 gap-1.5 font-bold"
          >
            {isSubmitting ? (
              <>
                <Loader2 className="h-3.5 w-3.5 animate-spin" />
                {copy("signOutBusy")}
              </>
            ) : (
              <>
                <LogOut className="h-3.5 w-3.5" />
                {copy("signOutYes")}
              </>
            )}
          </Button>
        </div>
      </div>
    </div>
  );

  return createPortal(dialogContent, document.body);
}
