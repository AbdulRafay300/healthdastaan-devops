"use client";

import React, { createContext, useContext, useState, useCallback, useMemo } from "react";
import { AlertContainer } from "./alert-container";

export type AlertType = "success" | "error" | "warning" | "info";

export interface AlertData {
  id: string;
  type: AlertType;
  title: string;
  message?: string;
  duration?: number;
}

interface AlertContextValue {
  alerts: AlertData[];
  showAlert: (options: Omit<AlertData, "id">) => string;
  dismiss: (id: string) => void;
  clear: () => void;
  success: (title: string, message?: string, duration?: number) => string;
  error: (title: string, message?: string, duration?: number) => string;
  warning: (title: string, message?: string, duration?: number) => string;
  info: (title: string, message?: string, duration?: number) => string;
}

const AlertContext = createContext<AlertContextValue | null>(null);

export function AlertProvider({ children }: { children: React.ReactNode }) {
  const [alerts, setAlerts] = useState<AlertData[]>([]);

  const dismiss = useCallback((id: string) => {
    setAlerts((prev) => prev.filter((a) => a.id !== id));
  }, []);

  const clear = useCallback(() => {
    setAlerts([]);
  }, []);

  const showAlert = useCallback(
    ({ type, title, message, duration = 4500 }: Omit<AlertData, "id">): string => {
      const id =
        typeof crypto !== "undefined" && typeof crypto.randomUUID === "function"
          ? crypto.randomUUID()
          : `alert_${Date.now()}_${Math.random().toString(36).substring(2, 7)}`;

      setAlerts((prev) => {
        // Keep at most 4 active alerts on screen
        const trimmed = prev.length >= 4 ? prev.slice(prev.length - 3) : prev;
        return [...trimmed, { id, type, title, message, duration }];
      });

      return id;
    },
    []
  );

  const success = useCallback(
    (title: string, message?: string, duration = 4500) =>
      showAlert({ type: "success", title, message, duration }),
    [showAlert]
  );

  const error = useCallback(
    (title: string, message?: string, duration = 5500) =>
      showAlert({ type: "error", title, message, duration }),
    [showAlert]
  );

  const warning = useCallback(
    (title: string, message?: string, duration = 5000) =>
      showAlert({ type: "warning", title, message, duration }),
    [showAlert]
  );

  const info = useCallback(
    (title: string, message?: string, duration = 4500) =>
      showAlert({ type: "info", title, message, duration }),
    [showAlert]
  );

  const value = useMemo(
    () => ({
      alerts,
      showAlert,
      dismiss,
      clear,
      success,
      error,
      warning,
      info,
    }),
    [alerts, showAlert, dismiss, clear, success, error, warning, info]
  );

  return (
    <AlertContext.Provider value={value}>
      {children}
      <AlertContainer alerts={alerts} onDismiss={dismiss} />
    </AlertContext.Provider>
  );
}

const noopAlert: AlertContextValue = {
  alerts: [],
  showAlert: () => "",
  dismiss: () => {},
  clear: () => {},
  success: () => "",
  error: () => "",
  warning: () => "",
  info: () => "",
};

export function useAlert(): AlertContextValue {
  const context = useContext(AlertContext);
  if (!context) {
    return noopAlert;
  }
  return context;
}
