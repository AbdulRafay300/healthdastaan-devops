"use client";

import { setThemePreference, useThemePreference } from "./ThemePreference";
import { useTranslations } from "next-intl";
import { Moon, Sun } from "lucide-react";

export function ThemeToggle() {
  const t = useTranslations("workspace");
  const isDark = useThemePreference() === "dark";

  return (
    <button
      type="button"
      onClick={() => setThemePreference(isDark ? "light" : "dark")}
      className="size-hd-target rounded-hd-pill border-hd-border bg-hd-surface/90 text-hd-text-secondary hover:border-hd-secondary/50 hover:bg-hd-surface-muted hover:text-hd-primary dark:bg-hd-surface-muted flex items-center justify-center border shadow-xs transition-all"
      aria-label={t(isDark ? "light" : "dark")}
      aria-pressed={isDark}
      title={t(isDark ? "light" : "dark")}
    >
      {isDark ? (
        <Sun className="text-hd-warning h-4 w-4 transition-transform duration-300 hover:rotate-45" />
      ) : (
        <Moon className="text-hd-secondary h-4 w-4 transition-transform duration-300 hover:-rotate-12" />
      )}
    </button>
  );
}
