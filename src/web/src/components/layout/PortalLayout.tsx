"use client";

import React, { useState, useEffect, useSyncExternalStore, useRef } from "react";
import { useTranslations } from "next-intl";
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import NextLink from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  Menu,
  X,
  Activity,
  LogOut,
  Stethoscope,
  Users,
  FileHeart,
  BrainCircuit,
  Calendar,
  CalendarDays,
  House,
  Settings,
  Building2,
  Users2,
  GitFork,
  ShieldCheck,
  FileSpreadsheet,
  ShieldAlert,
  Server,
  KeyRound,
  FileText,
  LucideIcon,
  Loader2,
  AlertTriangle,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { BrandEmblem } from "@/components/ui/brand-emblem";
import { ThemeToggle } from "./ThemeToggle";
import { LocaleToggle } from "./LocaleToggle";
import { authService, subscribeAuth } from "@/features/auth/auth-service";
import { isSessionExpiredLocked } from "@/features/auth/session-store";
import { getProfileCompletionRedirect } from "@/lib/profile-guard";
import {
  referenceService,
  type PublicFeatureFlag,
} from "@/features/reference/reference-service";
import {
  IdleSessionGuard,
  broadcastSessionEvent,
} from "@/components/portal/IdleSessionGuard";
import { UserRole } from "@/types";

const iconMap: Record<string, LucideIcon> = {
  house: House,
  stethoscope: Stethoscope,
  users: Users,
  fileHeart: FileHeart,
  brainCircuit: BrainCircuit,
  calendar: Calendar,
  calendarDays: CalendarDays,
  settings: Settings,
  building: Building2,
  users2: Users2,
  gitFork: GitFork,
  shieldCheck: ShieldCheck,
  fileSpreadsheet: FileSpreadsheet,
  shieldAlert: ShieldAlert,
  server: Server,
  keyRound: KeyRound,
  fileText: FileText,
  activity: Activity,
};

export interface PortalNavItem {
  title: string;
  href: string;
  iconName: string;
  featureKey?: string;
}

interface PortalLayoutProps {
  role: UserRole;
  navItems: PortalNavItem[];
  children: React.ReactNode;
}

export function PortalLayout({ role, navItems, children }: PortalLayoutProps) {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [logoutModalOpen, setLogoutModalOpen] = useState(false);
  const [hydrating, setHydrating] = useState(() => authService.getPortalRole() === null);
  const [features, setFeatures] = useState<PublicFeatureFlag[]>([]);
  const [liveDisabledFeature, setLiveDisabledFeature] = useState<string | null>(null);
  const t = useTranslations("workspace");
  const tr = useTranslations("refinement");
  const sidebar = useRef<HTMLDialogElement>(null);
  const idleRedirectingRef = useRef(false);
  const pathname = usePathname();
  const router = useRouter();

  const verifiedRole = useSyncExternalStore(
    subscribeAuth,
    () => authService.getPortalRole(),
    () => role
  );
  const storedUser = useSyncExternalStore(
    subscribeAuth,
    () => authService.getStoredUser(),
    () => undefined
  );

  useEffect(() => {
    let cancelled = false;
    if (idleRedirectingRef.current || isSessionExpiredLocked()) {
      return;
    }
    if (verifiedRole === null) {
      void authService.hydrate().finally(() => {
        if (!cancelled) setHydrating(false);
      });
    } else {
      void Promise.resolve().then(() => {
        if (!cancelled) setHydrating(false);
      });
    }
    return () => {
      cancelled = true;
    };
  }, [verifiedRole]);

  useEffect(() => {
    let active = true;
    void referenceService
      .getFeatures()
      .then((list) => {
        if (active) setFeatures(list);
      })
      .catch(() => {
        // Ignore unauthenticated/unavailable feature catalog cleanly
      });

    const onFeatureDisabled = (event: Event) => {
      const detail = (event as CustomEvent<{ feature?: string }>).detail;
      if (detail?.feature) {
        setLiveDisabledFeature(detail.feature);
      }
    };
    const onProfileIncomplete = () => {
      router.push(role === "org" ? "/org/profile/complete" : "/doctor/profile/complete");
    };
    const onIdleRedirect = () => {
      idleRedirectingRef.current = true;
    };
    window.addEventListener("hd:feature-disabled", onFeatureDisabled);
    window.addEventListener("hd:profile-incomplete", onProfileIncomplete);
    window.addEventListener("hd:session-expired", onIdleRedirect);
    window.addEventListener("hd:idle-signout", onIdleRedirect);
    return () => {
      active = false;
      window.removeEventListener("hd:feature-disabled", onFeatureDisabled);
      window.removeEventListener("hd:profile-incomplete", onProfileIncomplete);
      window.removeEventListener("hd:session-expired", onIdleRedirect);
      window.removeEventListener("hd:idle-signout", onIdleRedirect);
    };
  }, [role, router]);

  useEffect(() => {
    if (typeof window !== "undefined" && !hydrating && verifiedRole !== role) {
      if (idleRedirectingRef.current || isSessionExpiredLocked()) return;
      if (!verifiedRole) {
        router.replace("/login");
      } else {
        router.replace(`/unauthorized?required=${role}&current=${verifiedRole}`);
      }
    }
  }, [verifiedRole, hydrating, role, router]);

  const doctorProfileStatus =
    storedUser?.profilesByRole?.practitioner?.status ??
    (storedUser?.role === "practitioner" ? storedUser?.profile?.status : undefined);
  const orgProfileStatus =
    storedUser?.profilesByRole?.org_staff?.status ??
    (storedUser?.role === "org_staff" ? storedUser?.profile?.status : undefined);
  const activeProfileStatus = role === "org" ? orgProfileStatus : doctorProfileStatus;

  useEffect(() => {
    if (typeof window === "undefined" || hydrating || verifiedRole !== role) return;
    const redirectTarget = getProfileCompletionRedirect(
      pathname,
      doctorProfileStatus,
      orgProfileStatus
    );
    if (redirectTarget && pathname !== redirectTarget) {
      router.replace(redirectTarget);
    }
  }, [
    pathname,
    hydrating,
    verifiedRole,
    role,
    doctorProfileStatus,
    orgProfileStatus,
    router,
  ]);

  useEffect(() => {
    if (sidebarOpen) sidebar.current?.showModal();
    else sidebar.current?.close();
  }, [sidebarOpen]);

  if (hydrating || verifiedRole !== role) {
    return (
      <div className="bg-hd-background flex min-h-screen items-center justify-center">
        <div className="flex flex-col items-center gap-3 text-center">
          <Loader2 className="text-hd-secondary h-8 w-8 animate-spin" />
          <p className="text-hd-caption text-hd-text-secondary font-semibold">
            {t("checking")}
          </p>
        </div>
      </div>
    );
  }

  const handleLogoutClick = () => {
    setLogoutModalOpen(true);
  };

  const handleLogoutConfirm = async () => {
    await authService.logout();
    broadcastSessionEvent("logout");
    router.push("/login");
  };

  const disabledFeatureKeys = new Set(
    features.filter((f) => f.enabled === false).map((f) => f.key)
  );
  if (liveDisabledFeature) {
    disabledFeatureKeys.add(liveDisabledFeature);
  }
  const disabledFeaturesList = Array.from(disabledFeatureKeys);

  const title = t(role === "doctor" ? "doctor" : "org");

  const navigation = (
    <nav aria-label={t("navigation")} className="space-y-1 overflow-y-auto p-4">
      {navItems.map((item) => {
        const Icon = iconMap[item.iconName] || Activity;
        const active = pathname === item.href;
        const isFeatureOff = Boolean(
          item.featureKey && disabledFeatureKeys.has(item.featureKey)
        );
        if (isFeatureOff) {
          return (
            <div
              key={item.href}
              aria-disabled="true"
              className="min-h-hd-target rounded-hd-field text-hd-small text-hd-text-secondary flex cursor-not-allowed items-center justify-between gap-2 border-s-4 border-transparent px-3 opacity-60"
            >
              <span className="flex items-center gap-3">
                <Icon aria-hidden="true" className="size-5 shrink-0" />
                {t(item.title)}
              </span>
              <Badge variant="outline" className="text-[11px]">
                {tr("featureDisabledNav")}
              </Badge>
            </div>
          );
        }
        return (
          <NextLink
            key={item.href}
            href={item.href}
            aria-current={active ? "page" : undefined}
            onClick={() => setSidebarOpen(false)}
            className={`min-h-hd-target rounded-hd-field text-hd-small flex items-center gap-3 border-s-4 px-3 transition-colors ${
              active
                ? "border-hd-secondary bg-hd-accent text-hd-accent-foreground font-semibold"
                : "text-hd-text-secondary hover:bg-hd-surface-muted border-transparent"
            }`}
          >
            <Icon aria-hidden="true" className="size-5 shrink-0" />
            {t(item.title)}
          </NextLink>
        );
      })}
    </nav>
  );

  const completionHref =
    role === "org" ? "/org/profile/complete" : "/doctor/profile/complete";
  const showProfileBanner =
    activeProfileStatus === "incomplete" || activeProfileStatus === "pending_review";

  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen">
      <IdleSessionGuard />
      <a
        href="#workspace-content"
        className="focus:bg-hd-surface sr-only focus:not-sr-only focus:fixed focus:start-4 focus:top-4 focus:z-50 focus:p-3"
      >
        {t("skip")}
      </a>
      <aside className="border-hd-border bg-hd-surface hidden w-60 shrink-0 border-e md:block">
        <div className="text-hd-primary dark:text-hd-text-primary px-4 pt-4 font-bold">
          {title}
        </div>
        {navigation}
      </aside>

      <dialog
        ref={sidebar}
        aria-label={t("navigation")}
        onCancel={() => setSidebarOpen(false)}
        className="border-hd-border bg-hd-surface text-hd-text-primary backdrop:bg-hd-text-primary/40 fixed inset-y-0 start-0 m-0 h-dvh max-h-dvh w-72 max-w-full border-e md:hidden"
      >
        <div className="flex items-center justify-between gap-2 px-4 pt-4">
          <span className="text-hd-primary dark:text-hd-text-primary font-bold">
            {title}
          </span>
          <Button
            variant="ghost"
            size="icon"
            aria-label={t("close")}
            onClick={() => setSidebarOpen(false)}
          >
            <X aria-hidden="true" className="size-5" />
          </Button>
        </div>
        {navigation}
      </dialog>

      <div className="min-w-0 flex-1">
        <header className="min-h-hd-target border-hd-border bg-hd-surface flex flex-wrap items-center justify-between gap-2 border-b p-2 sm:px-4">
          <div className="flex min-w-0 items-center gap-2">
            <Button
              variant="ghost"
              size="icon"
              className="md:hidden"
              onClick={() => setSidebarOpen(true)}
              aria-label={t("open")}
              aria-expanded={sidebarOpen}
            >
              <Menu aria-hidden="true" className="size-5" />
            </Button>
            <NextLink
              href="/"
              className="min-h-hd-target text-hd-primary dark:text-hd-text-primary flex items-center gap-2 font-semibold"
            >
              <BrandEmblem size={28} decorative />
              <span className="hidden sm:inline">HealthDastaan</span>
              <span className="sr-only sm:hidden">HealthDastaan</span>
            </NextLink>
          </div>
          <div className="flex items-center gap-1">
            <LocaleToggle />
            <ThemeToggle />
            <Button
              variant="ghost"
              size="icon"
              onClick={handleLogoutClick}
              aria-label={t("signOut")}
              title={t("signOut")}
            >
              <LogOut aria-hidden="true" className="size-5 rtl:rotate-180" />
            </Button>
          </div>
        </header>
        <main id="workspace-content" tabIndex={-1} className="p-4 sm:p-6 lg:p-8">
          <div className="mx-auto w-full max-w-7xl space-y-4">
            {disabledFeaturesList.length > 0 && (
              <div
                role="status"
                className="rounded-hd-field border-hd-border bg-hd-surface-muted text-hd-small flex flex-wrap items-center gap-2 border p-3"
              >
                <AlertTriangle className="text-hd-secondary h-4 w-4 shrink-0" />
                <span>
                  {tr("featureDisabledBanner", {
                    features: disabledFeaturesList.join(", "),
                  })}
                </span>
              </div>
            )}

            {showProfileBanner && (
              <div
                role="status"
                className="rounded-hd-field border-hd-secondary/40 bg-hd-accent text-hd-small flex flex-wrap items-center justify-between gap-3 border p-3"
              >
                <span className="font-medium">
                  {activeProfileStatus === "incomplete"
                    ? tr("incompleteProfileBanner")
                    : tr("pendingReviewBanner")}
                </span>
                {activeProfileStatus === "incomplete" && pathname !== completionHref && (
                  <NextLink
                    href={completionHref}
                    className="rounded-hd-field bg-hd-secondary text-hd-caption text-hd-secondary-foreground min-h-hd-target inline-flex items-center px-3 font-bold"
                  >
                    {tr("openProfileCompletion")}
                  </NextLink>
                )}
              </div>
            )}

            {children}
          </div>
        </main>
      </div>

      {logoutModalOpen && (
        <ConfirmDialog
          title={t("signOutTitle")}
          consequence={t("signOutDescription")}
          action={t("signOut")}
          onConfirm={handleLogoutConfirm}
          onClose={() => setLogoutModalOpen(false)}
        />
      )}
    </div>
  );
}
