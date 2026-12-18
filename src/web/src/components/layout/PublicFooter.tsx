import { useTranslations } from "next-intl";
import Link from "next/link";
import { BrandEmblem } from "@/components/ui/brand-emblem";
import { Mail } from "lucide-react";

export function PublicFooter() {
  const t = useTranslations();
  const socialChannels = [
    {
      name: "LinkedIn",
      href: "https://www.linkedin.com/company/healthdastaan",
      icon: (
        <svg className="h-4 w-4 fill-current" viewBox="0 0 24 24" aria-hidden="true">
          <path d="M19 0h-14c-2.761 0-5 2.239-5 5v14c0 2.761 2.239 5 5 5h14c2.762 0 5-2.239 5-5v-14c0-2.761-2.238-5-5-5zm-11 19h-3v-11h3v11zm-1.5-12.268c-.966 0-1.75-.79-1.75-1.764s.784-1.764 1.75-1.764 1.75.79 1.75 1.764-.783 1.764-1.75 1.764zm13.5 12.268h-3v-5.604c0-3.368-4-3.113-4 0v5.604h-3v-11h3v1.765c1.396-2.586 7-2.777 7 2.476v6.759z" />
        </svg>
      ),
    },
    {
      name: "Instagram",
      href: "https://www.instagram.com/healthdastaan",
      icon: (
        <svg className="h-4 w-4 fill-current" viewBox="0 0 24 24" aria-hidden="true">
          <path d="M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zm0-2.163c-3.259 0-3.667.014-4.947.072-4.358.2-6.78 2.618-6.98 6.98-.059 1.281-.073 1.689-.073 4.948 0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98 1.281.058 1.689.072 4.948.072 3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98-1.281-.059-1.69-.073-4.949-.073zm0 5.838c-3.403 0-6.162 2.759-6.162 6.162s2.759 6.163 6.162 6.163 6.162-2.759 6.162-6.163c0-3.403-2.759-6.162-6.162-6.162zm0 10.162c-2.209 0-4-1.79-4-4 0-2.209 1.791-4 4-4s4 1.791 4 4c0 2.21-1.791 4-4 4zm6.406-11.845c-.796 0-1.441.645-1.441 1.44s.645 1.44 1.441 1.44c.795 0 1.439-.645 1.439-1.44s-.644-1.44-1.439-1.44z" />
        </svg>
      ),
    },
    {
      name: "Facebook",
      href: "https://www.facebook.com/healthdastaan",
      icon: (
        <svg className="h-4 w-4 fill-current" viewBox="0 0 24 24" aria-hidden="true">
          <path d="M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z" />
        </svg>
      ),
    },
    {
      name: "Threads",
      href: "https://www.threads.net/@healthdastaan",
      icon: (
        <svg className="h-4 w-4 fill-current" viewBox="0 0 24 24" aria-hidden="true">
          <path d="M12.186 24C5.464 24 0 18.536 0 11.814 0 5.092 5.464 0 12.186 0c6.643 0 11.966 5.26 12.184 11.884h-2.673c-.213-5.167-4.498-9.21-9.511-9.21-5.26 0-9.512 4.252-9.512 9.512 0 5.26 4.252 9.513 9.512 9.513 4.298 0 7.971-2.973 9.176-7.014h2.72c-1.282 5.516-5.834 9.689-11.89 9.689v.626z" />
        </svg>
      ),
    },
    {
      name: "TikTok",
      href: "https://www.tiktok.com/@healthdastaan",
      icon: (
        <svg className="h-4 w-4 fill-current" viewBox="0 0 24 24" aria-hidden="true">
          <path d="M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.24 1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-12.07z" />
        </svg>
      ),
    },
  ];

  return (
    <footer className="border-hd-border bg-hd-background border-t transition-colors duration-300">
      {/* Main Grid Content */}
      <div className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 gap-12 lg:grid-cols-12">
          {/* Brand & Mission Column */}
          <div className="space-y-5 lg:col-span-4">
            <Link href="/" className="inline-flex items-center gap-2.5">
              <BrandEmblem size={34} decorative />
              <div className="flex flex-col">
                <span className="text-hd-h3 text-hd-primary dark:text-hd-text-primary font-extrabold tracking-tight">
                  HealthDastaan
                </span>
                <span className="text-hd-caption text-hd-secondary font-bold tracking-[0.14em] uppercase">
                  {t("marketing.brandTag")}
                </span>
              </div>
            </Link>

            <p className="text-hd-caption text-hd-text-secondary max-w-sm leading-relaxed">
              {t("marketing.footerDetail")}
            </p>
          </div>

          {/* Nav Links Column 1: Platform */}
          <div className="space-y-4 lg:col-span-2">
            <p className="text-hd-caption text-hd-primary dark:text-hd-text-primary font-bold tracking-[0.14em] uppercase">
              {t("marketing.platform")}
            </p>
            <ul className="text-hd-caption text-hd-text-secondary space-y-2.5">
              <li>
                <Link
                  href="/"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.home")}
                </Link>
              </li>
              <li>
                <Link
                  href="/about"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.aboutBrand")}
                </Link>
              </li>
              <li>
                <Link
                  href="/services"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.forTeams")}
                </Link>
              </li>
              <li>
                <Link
                  href="/mobile-app"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.mobileLong")}
                </Link>
              </li>
              <li>
                <Link
                  href="/contact"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.desk")}
                </Link>
              </li>
            </ul>
          </div>

          {/* Nav Links Column 2: Workspaces */}
          <div className="space-y-4 lg:col-span-3">
            <p className="text-hd-caption text-hd-primary dark:text-hd-text-primary font-bold tracking-[0.14em] uppercase">
              {t("marketing.workspaces")}
            </p>
            <ul className="text-hd-caption text-hd-text-secondary space-y-2.5">
              <li>
                <Link
                  href="/doctor"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.clinicianPortal")}
                </Link>
              </li>
              <li>
                <Link
                  href="/org"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.facilityPortal")}
                </Link>
              </li>
              <li>
                <Link
                  href="/signup"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.clinicianRegistration")}
                </Link>
              </li>
              <li>
                <Link
                  href="/organization/register"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.register")}
                </Link>
              </li>
              <li>
                <Link
                  href="/login"
                  className="min-h-hd-target hover:text-hd-secondary inline-flex items-center transition-colors"
                >
                  {t("marketing.workspaceSignIn")}
                </Link>
              </li>
            </ul>
          </div>

          {/* Connect & Follow Column */}
          <div className="space-y-4 lg:col-span-3">
            <p className="text-hd-caption text-hd-primary dark:text-hd-text-primary font-bold tracking-[0.14em] uppercase">
              {t("marketing.connectSupport")}
            </p>

            <div className="text-hd-caption text-hd-text-secondary space-y-2">
              <p className="leading-relaxed">{t("marketing.supportDetail")}</p>
              <a
                href="mailto:support@healthdastaan.com"
                className="min-h-hd-target text-hd-secondary hover:text-hd-secondary inline-flex items-center gap-1.5 font-bold"
              >
                <Mail className="h-3.5 w-3.5" />
                <span>support@healthdastaan.com</span>
              </a>
            </div>

            {/* Social Icon Buttons */}
            <div className="pt-2">
              <p className="text-hd-caption text-hd-text-secondary mb-2.5 font-bold tracking-wider uppercase">
                {t("marketing.channels")}
              </p>
              <div className="flex flex-wrap items-center gap-2">
                {socialChannels.map((item) => (
                  <a
                    key={item.name}
                    href={item.href}
                    target="_blank"
                    rel="noreferrer"
                    aria-label={t("marketing.followChannel", { channel: item.name })}
                    title={item.name}
                    className="min-h-hd-target rounded-hd-pill border-hd-border bg-hd-surface text-hd-primary hover:border-hd-secondary hover:bg-hd-surface-muted hover:text-hd-secondary dark:bg-hd-surface-muted dark:text-hd-text-secondary min-w-hd-target inline-flex items-center justify-center border shadow-2xs transition-all duration-200 ease-[cubic-bezier(0.16,1,0.3,1)] hover:-translate-y-0.5 hover:shadow-xs"
                  >
                    {item.icon}
                  </a>
                ))}
              </div>
            </div>
          </div>
        </div>

        {/* Bottom Bar */}
        <div className="border-hd-border text-hd-caption text-hd-text-secondary mt-14 flex flex-col gap-4 border-t pt-6 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex flex-wrap items-center gap-x-6 gap-y-2">
            <span>{t("marketing.copyright")}</span>
            <span className="text-hd-text-secondary hidden sm:inline">•</span>
            <span className="text-hd-caption text-hd-secondary inline-flex items-center gap-1 font-semibold">
              <span>{t("marketing.privacyGovernance")}</span>
            </span>
            <span>{t("marketing.appVersion")}</span>
          </div>

          <div className="flex items-center gap-3">
            <span className="rounded-hd-pill border-hd-border bg-hd-surface text-hd-caption text-hd-text-secondary dark:bg-hd-surface-muted border px-3 py-1 font-semibold shadow-2xs">
              {t("marketing.country")}
            </span>
          </div>
        </div>
      </div>
    </footer>
  );
}
