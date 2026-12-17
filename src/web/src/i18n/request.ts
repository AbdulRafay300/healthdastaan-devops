import { cookies } from "next/headers";
import { getRequestConfig } from "next-intl/server";
import { SupportedLocale } from "@/types";

export const locales: SupportedLocale[] = ["en", "ur"];
export const defaultLocale: SupportedLocale = "en";

export function isRtlLocale(locale: SupportedLocale): boolean {
  return locale === "ur";
}

export default getRequestConfig(async () => {
  let locale: SupportedLocale = defaultLocale;
  try {
    const cookieStore = await cookies();
    const raw = cookieStore.get("hd_locale")?.value;
    if (raw === "ur" || raw === "en") {
      locale = raw;
    }
  } catch {
    locale = defaultLocale;
  }

  return {
    locale,
    messages: (await import(`../../messages/${locale}.json`)).default,
  };
});
