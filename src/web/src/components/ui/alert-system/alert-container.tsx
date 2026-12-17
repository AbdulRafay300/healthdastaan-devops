"use client";

import { useTranslations } from "next-intl";
import React, { useSyncExternalStore } from "react";
import { createPortal } from "react-dom";
import type { AlertData } from "./alert-context";
import { AlertItem } from "./alert-item";

interface AlertContainerProps {
  alerts: AlertData[];
  onDismiss: (id: string) => void;
}

const emptySubscribe = () => () => {};

export function AlertContainer({ alerts, onDismiss }: AlertContainerProps) {
  const t = useTranslations("workspace");
  const mounted = useSyncExternalStore(
    emptySubscribe,
    () => true,
    () => false
  );

  if (!mounted || alerts.length === 0) return null;

  const content = (
    <aside
      aria-label={t("notifications")}
      className="pointer-events-none fixed end-0 bottom-4 z-[9999] flex w-full max-w-sm flex-col-reverse gap-2.5 px-4 sm:end-6 sm:bottom-6 sm:max-w-md sm:px-0"
    >
      {alerts.map((alert) => (
        <AlertItem key={alert.id} alert={alert} onDismiss={onDismiss} />
      ))}
    </aside>
  );

  return createPortal(content, document.body);
}
