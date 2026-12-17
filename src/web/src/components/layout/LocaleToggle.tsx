"use client";
import { Button } from "@/components/ui/button";

import { useLocale, useTranslations } from "next-intl";
import { useRouter } from "next/navigation";
import { Languages } from "lucide-react";

export function LocaleToggle() {
  const t = useTranslations("workspace");
  const locale = useLocale();
  const changeLanguage = t(locale === "ur" ? "english" : "urdu");
  const router = useRouter();
  const nextLocale = locale === "ur" ? "en" : "ur";

  const handleToggle = () => {
    document.cookie = `hd_locale=${nextLocale}; path=/; max-age=31536000; SameSite=Lax`;
    router.refresh();
  };

  return (
    <Button
      type="button"
      variant="ghost"
      size="icon"
      onClick={handleToggle}
      aria-label={changeLanguage}
      title={changeLanguage}
      className="min-w-hd-target text-hd-caption gap-1.5 px-2.5 font-semibold"
    >
      <Languages aria-hidden="true" className="h-3.5 w-3.5" />
    </Button>
  );
}
