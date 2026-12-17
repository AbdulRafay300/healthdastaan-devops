"use client";
import { Button } from "@/components/ui/button";

import { ButtonLink } from "@/components/ui/button-link";

import { useTranslations } from "next-intl";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { ArrowRight, LayoutDashboard, LogOut, Menu, X } from "lucide-react";
import { useState, useSyncExternalStore } from "react";
import { BrandEmblem } from "@/components/ui/brand-emblem";
import { ThemeToggle } from "./ThemeToggle";
import { LocaleToggle } from "./LocaleToggle";
import { LogoutConfirmDialog } from "./LogoutConfirmDialog";
import { authService, subscribeAuth } from "@/features/auth/auth-service";

export function PublicHeader() {
  const t = useTranslations();
  const pathname = usePathname();
  const router = useRouter();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [logoutModalOpen, setLogoutModalOpen] = useState(false);
  const activeRole = useSyncExternalStore(
    subscribeAuth,
    () => authService.getPortalRole(),
    () => null
  );

  const handleSignOut = async () => {
    await authService.logout();
    setMobileMenuOpen(false);
    router.push("/");
    router.refresh();
  };

  const isActive = (href: string) =>
    href === "/"
      ? pathname === "/"
      : pathname === href || pathname.startsWith(`${href}/`);
  const navLinkClass = (href: string) =>
    `inline-flex min-h-hd-target items-center rounded-hd-pill px-3.5 py-1.5 text-hd-caption font-bold transition-all duration-200 ease-[cubic-bezier(0.16,1,0.3,1)] hover:scale-[1.02] active:scale-[0.98] ${
      isActive(href)
        ? "bg-hd-success-background text-hd-secondary shadow-xs dark:bg-hd-success-background dark:text-hd-secondary"
        : "text-hd-text-secondary hover:bg-hd-surface-muted hover:text-hd-primary dark:text-hd-text-secondary dark:hover:bg-hd-surface-muted dark:hover:text-hd-primary"
    }`;

  const dashboardLabel =
    activeRole === "doctor"
      ? t("marketing.doctorDashboard")
      : activeRole === "org"
        ? t("marketing.orgDashboard")
        : t("marketing.dashboard");

  return (
    <header className="border-hd-border bg-hd-surface/75 dark:bg-hd-background/75 sticky top-0 z-40 border-b shadow-xs saturate-180 backdrop-blur-xl transition-colors duration-300">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        <Link
          href={activeRole ? `/${activeRole}` : "/"}
          className="group min-h-hd-target flex items-center gap-2.5"
          onClick={() => setMobileMenuOpen(false)}
        >
          <BrandEmblem size={34} decorative />
          <div className="flex flex-col">
            <span className="text-hd-body text-hd-primary group-hover:text-hd-secondary dark:text-hd-text-primary font-extrabold tracking-tight transition-colors">
              HealthDastaan
            </span>
            <span className="text-hd-caption text-hd-secondary hidden font-bold tracking-[0.14em] uppercase sm:block">
              {t("marketing.brandTag")}
            </span>
          </div>
        </Link>

        {/* Primary Desktop Nav */}
        <nav className="rounded-hd-pill border-hd-border bg-hd-surface-muted hidden items-center gap-1 border p-1 shadow-2xs lg:flex">
          <Link
            href="/"
            aria-current={isActive("/") ? "page" : undefined}
            className={navLinkClass("/")}
          >
            {t("marketing.home")}
          </Link>
          <Link
            href="/about"
            aria-current={isActive("/about") ? "page" : undefined}
            className={navLinkClass("/about")}
          >
            {t("marketing.about")}
          </Link>
          <Link
            href="/services"
            aria-current={isActive("/services") ? "page" : undefined}
            className={navLinkClass("/services")}
          >
            {t("marketing.forTeams")}
          </Link>
          <Link
            href="/mobile-app"
            aria-current={isActive("/mobile-app") ? "page" : undefined}
            className={navLinkClass("/mobile-app")}
          >
            {t("marketing.app")}
          </Link>
          <Link
            href="/contact"
            aria-current={isActive("/contact") ? "page" : undefined}
            className={navLinkClass("/contact")}
          >
            {t("marketing.contact")}
          </Link>
        </nav>

        {/* Right Utility Controls */}
        <div className="flex items-center gap-2">
          <LocaleToggle />
          <ThemeToggle />

          {activeRole ? (
            <div className="hidden items-center gap-2 sm:flex">
              <ButtonLink
                href={`/${activeRole}`}
                size="sm"
                className="min-h-hd-target rounded-hd-pill text-hd-caption shadow-hd-secondary/15 gap-1.5 px-4 font-bold shadow-sm transition-transform duration-200 hover:-translate-y-0.5"
              >
                <LayoutDashboard className="h-3.5 w-3.5" />
                <span>{dashboardLabel}</span>
              </ButtonLink>
              <button
                type="button"
                onClick={() => setLogoutModalOpen(true)}
                className="min-h-hd-target rounded-hd-pill border-hd-border bg-hd-danger-background text-hd-caption text-hd-danger hover:border-hd-border hover:bg-hd-danger-background flex items-center gap-1.5 border px-3 font-bold transition-all"
                title="Sign Out"
                aria-label={t("workspace.signOut")}
              >
                <LogOut className="h-3.5 w-3.5" />
                <span>Sign Out</span>
              </button>
            </div>
          ) : (
            <Link href="/login" className="hidden sm:block">
              <Button
                size="sm"
                variant={isActive("/login") ? "secondary" : "default"}
                className="min-h-hd-target rounded-hd-pill text-hd-caption shadow-hd-secondary/15 gap-1.5 px-5 font-bold shadow-sm transition-transform duration-200 hover:-translate-y-0.5"
              >
                <span>{t("marketing.signIn")}</span>
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 rtl:rotate-180" />
              </Button>
            </Link>
          )}

          <button
            type="button"
            aria-label={t(mobileMenuOpen ? "workspace.close" : "workspace.open")}
            aria-expanded={mobileMenuOpen}
            onClick={() => setMobileMenuOpen((open) => !open)}
            className="min-h-hd-target min-w-hd-target rounded-hd-pill border-hd-border bg-hd-surface/90 text-hd-primary hover:bg-hd-surface-muted dark:bg-hd-surface-muted dark:text-hd-text-primary flex items-center justify-center border shadow-xs transition-all lg:hidden"
          >
            {mobileMenuOpen ? <X className="h-4 w-4" /> : <Menu className="h-4 w-4" />}
          </button>
        </div>
      </div>

      {mobileMenuOpen && (
        <nav className="border-hd-border bg-hd-surface/95 dark:bg-hd-background/95 border-t px-4 py-3 shadow-lg backdrop-blur-xl lg:hidden">
          <div className="text-hd-small mx-auto flex max-w-7xl flex-col gap-1 font-semibold">
            {[
              ["/", t("marketing.home")],
              ["/about", t("marketing.about")],
              ["/services", t("marketing.forTeams")],
              ["/mobile-app", t("marketing.app")],
              ["/contact", t("marketing.contact")],
            ].map(([href, label]) => (
              <Link
                key={href}
                href={href}
                onClick={() => setMobileMenuOpen(false)}
                aria-current={isActive(href) ? "page" : undefined}
                className={`rounded-hd-large px-4 py-2.5 transition-colors ${
                  isActive(href)
                    ? "bg-hd-success-background text-hd-secondary dark:bg-hd-success-background dark:text-hd-secondary"
                    : "text-hd-text-secondary hover:bg-hd-surface-muted dark:text-hd-text-secondary dark:hover:bg-hd-surface-muted"
                }`}
              >
                {label}
              </Link>
            ))}
            {activeRole ? (
              <>
                <Link
                  href={`/${activeRole}`}
                  onClick={() => setMobileMenuOpen(false)}
                  className="rounded-hd-large bg-hd-success-background text-hd-secondary px-4 py-3 font-bold"
                >
                  {dashboardLabel}
                </Link>
                <button
                  type="button"
                  onClick={() => setLogoutModalOpen(true)}
                  className="rounded-hd-large text-hd-danger hover:bg-hd-danger-background flex items-center gap-2 px-4 py-3 text-start font-bold"
                >
                  <LogOut className="h-4 w-4" />
                  {t("workspace.signOut")}
                </button>
              </>
            ) : (
              <Link
                href="/login"
                onClick={() => setMobileMenuOpen(false)}
                className={`rounded-hd-large px-4 py-3 transition-colors ${
                  isActive("/login")
                    ? "bg-hd-success-background text-hd-secondary dark:bg-hd-success-background dark:text-hd-secondary"
                    : "text-hd-text-secondary hover:bg-hd-surface-muted dark:text-hd-text-secondary dark:hover:bg-hd-surface-muted"
                }`}
              >
                {t("marketing.signIn")}
              </Link>
            )}
          </div>
        </nav>
      )}

      <LogoutConfirmDialog
        open={logoutModalOpen}
        onOpenChange={setLogoutModalOpen}
        onConfirm={handleSignOut}
      />
    </header>
  );
}
