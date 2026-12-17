"use client";

import { useEffect, useSyncExternalStore } from "react";

const key = "healthdastaan-theme";
const media = "(prefers-color-scheme: dark)";
const changeEvent = "healthdastaan-theme-change";
type Theme = "light" | "dark";

function getTheme(): Theme {
  const saved = localStorage.getItem(key);
  return saved === "light" || saved === "dark"
    ? saved
    : matchMedia(media).matches
      ? "dark"
      : "light";
}

function subscribe(callback: () => void) {
  const preference = matchMedia(media);
  preference.addEventListener("change", callback);
  window.addEventListener("storage", callback);
  window.addEventListener(changeEvent, callback);
  return () => {
    preference.removeEventListener("change", callback);
    window.removeEventListener("storage", callback);
    window.removeEventListener(changeEvent, callback);
  };
}

export function useThemePreference() {
  return useSyncExternalStore(subscribe, getTheme, () => "light");
}

export function setThemePreference(theme: Theme) {
  localStorage.setItem(key, theme);
  window.dispatchEvent(new Event(changeEvent));
}

export function ThemePreference() {
  const theme = useThemePreference();
  useEffect(() => {
    document.documentElement.classList.toggle("dark", theme === "dark");
    document.documentElement.style.colorScheme = theme;
  }, [theme]);
  return null;
}
