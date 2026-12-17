import type { Metadata } from "next";
import localFont from "next/font/local";
import { getLocale, getMessages } from "next-intl/server";
import { NextIntlClientProvider } from "next-intl";
import { ThemePreference } from "@/components/layout/ThemePreference";
import { AlertProvider } from "@/components/ui/alert-system";
import { isRtlLocale } from "@/i18n/request";
import { SupportedLocale } from "@/types";
import "./globals.css";

const plusJakarta = localFont({
  src: "../styles/fonts/PlusJakartaSans.ttf",
  weight: "200 800",
  display: "swap",
  variable: "--font-plus-jakarta",
});

const nastaliq = localFont({
  src: "../styles/fonts/NotoNastaliqUrdu-Regular.ttf",
  weight: "400",
  display: "swap",
  preload: false,
  variable: "--font-nastaliq",
});

export const metadata: Metadata = {
  title: "HealthDastaan | Personal Health Record & Mental Health Platform",
  description:
    "Interoperable personal health record platform with consent-driven access and integrated mental health analytics.",
  icons: {
    icon: "/favicon.ico",
    shortcut: "/favicon.ico",
    apple: "/favicon.ico",
  },
};

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  const locale = (await getLocale()) as SupportedLocale;
  const messages = await getMessages();
  const dir = isRtlLocale(locale) ? "rtl" : "ltr";

  return (
    <html
      lang={locale}
      dir={dir}
      suppressHydrationWarning
      className={`h-full ${plusJakarta.variable} ${nastaliq.variable}`}
    >
      <head>
        <script
          dangerouslySetInnerHTML={{
            __html: `(function(){try{var t=localStorage.getItem('healthdastaan-theme');var d=document.documentElement;var dark=t==='dark'||(t!=='light'&&window.matchMedia('(prefers-color-scheme: dark)').matches);d.classList.toggle('dark',dark);d.style.colorScheme=dark?'dark':'light';}catch(e){}})();`,
          }}
        />
      </head>
      <body className="selection:bg-hd-accent selection:text-hd-accent-foreground bg-hd-background text-hd-text-primary min-h-full antialiased">
        <NextIntlClientProvider locale={locale} messages={messages}>
          <ThemePreference />
          <AlertProvider>{children}</AlertProvider>
        </NextIntlClientProvider>
      </body>
    </html>
  );
}
