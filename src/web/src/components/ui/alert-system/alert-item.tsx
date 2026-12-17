"use client";

import { useTranslations } from "next-intl";
import React, { useEffect, useState } from "react";
import { CheckCircle2, AlertCircle, AlertTriangle, Info, X } from "lucide-react";
import type { AlertData, AlertType } from "./alert-context";
import { cn } from "@/lib/utils";

interface AlertItemProps {
  alert: AlertData;
  onDismiss: (id: string) => void;
}

const alertConfig: Record<
  AlertType,
  {
    icon: typeof CheckCircle2;
    containerClass: string;
    iconClass: string;
    progressClass: string;
  }
> = {
  success: {
    icon: CheckCircle2,
    containerClass:
      "border-hd-border bg-hd-success-background text-hd-success shadow-[var(--hd-shadow-floating)]",
    iconClass: "text-hd-success",
    progressClass: "bg-hd-success",
  },
  error: {
    icon: AlertCircle,
    containerClass:
      "border-hd-border bg-hd-danger-background text-hd-danger shadow-[var(--hd-shadow-floating)]",
    iconClass: "text-hd-danger",
    progressClass: "bg-hd-danger",
  },
  warning: {
    icon: AlertTriangle,
    containerClass:
      "border-hd-border bg-hd-warning-background text-hd-warning shadow-[var(--hd-shadow-floating)]",
    iconClass: "text-hd-warning",
    progressClass: "bg-hd-warning",
  },
  info: {
    icon: Info,
    containerClass:
      "border-hd-border bg-hd-info-background text-hd-info shadow-[var(--hd-shadow-floating)]",
    iconClass: "text-hd-info",
    progressClass: "bg-hd-info",
  },
};

export function AlertItem({ alert, onDismiss }: AlertItemProps) {
  const t = useTranslations("workspace");
  const { id, type, title, message, duration = 4500 } = alert;
  const config = alertConfig[type];
  const Icon = config.icon;
  const [progress, setProgress] = useState(100);
  const [isPaused, setIsPaused] = useState(false);

  useEffect(() => {
    if (duration <= 0) return;

    const startTime = Date.now();
    const interval = setInterval(() => {
      if (isPaused) return;

      const elapsed = Date.now() - startTime;
      const remaining = Math.max(0, 100 - (elapsed / duration) * 100);
      setProgress(remaining);

      if (remaining <= 0) {
        clearInterval(interval);
        onDismiss(id);
      }
    }, 50);

    return () => clearInterval(interval);
  }, [id, duration, isPaused, onDismiss]);

  return (
    <div
      role={type === "error" ? "alert" : "status"}
      aria-live={type === "error" ? "assertive" : "polite"}
      onMouseEnter={() => setIsPaused(true)}
      onMouseLeave={() => setIsPaused(false)}
      className={cn(
        "rounded-hd-xlarge pointer-events-auto relative flex w-full max-w-sm flex-col overflow-hidden border p-4 shadow-xl backdrop-blur-xl transition-all duration-300 ease-[cubic-bezier(0.16,1,0.3,1)] sm:max-w-md",
        config.containerClass
      )}
    >
      <div className="flex items-start gap-3">
        <div className={cn("mt-0.5 shrink-0", config.iconClass)}>
          <Icon className="h-5 w-5" />
        </div>
        <div className="flex-1 pe-2">
          <h4 className="text-hd-small font-bold tracking-tight">{title}</h4>
          {message && (
            <p className="text-hd-caption text-hd-text-secondary mt-1 leading-relaxed">
              {message}
            </p>
          )}
        </div>
        <button
          type="button"
          onClick={() => onDismiss(id)}
          aria-label={t("dismiss")}
          className="rounded-hd-field text-hd-text-secondary hover:bg-hd-surface-muted hover:text-hd-text-primary min-w-hd-target flex items-center justify-center transition-colors"
        >
          <X className="h-4 w-4" />
        </button>
      </div>

      {duration > 0 && (
        <div className="bg-hd-surface-muted absolute right-0 bottom-0 left-0 h-1">
          <div
            className={cn("h-full transition-all duration-75", config.progressClass)}
            style={{ width: `${progress}%` }}
          />
        </div>
      )}
    </div>
  );
}
