import { PageHeader } from "@/components/ui/states";
import { ButtonLink } from "@/components/ui/button-link";
import { ShieldAlert, KeyRound, LayoutDashboard, Building2, LogIn } from "lucide-react";

import { Card, CardContent, CardDescription, CardHeader } from "@/components/ui/card";
import { BrandEmblem } from "@/components/ui/brand-emblem";
import { getTranslations } from "next-intl/server";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default async function UnauthorizedPage({
  searchParams,
}: {
  searchParams: Promise<{
    required?: string;
    current?: string;
    reason?: string;
    status?: string;
  }>;
}) {
  const t = await getTranslations("unauthorized");
  const workspace = await getTranslations("workspace");
  const clinical = await getTranslations("clinical");
  const params = await searchParams;

  const isDoctor = params.current === "doctor";
  const isOrg = params.current === "org";
  const isPendingPractitioner =
    params.reason === "PRACTITIONER_NOT_APPROVED" && params.status !== "rejected";
  const isRejectedPractitioner =
    params.reason === "PRACTITIONER_NOT_APPROVED" && params.status === "rejected";

  const requiredLabel =
    params.required === "org"
      ? workspace("org")
      : params.required === "doctor"
        ? workspace("doctor")
        : t("restricted");

  const currentLabel = isPendingPractitioner
    ? t("awaiting")
    : isRejectedPractitioner
      ? t("rejected")
      : isDoctor
        ? workspace("doctor")
        : isOrg
          ? workspace("org")
          : t("noSession");

  const primaryHref = isDoctor ? "/doctor" : isOrg ? "/org" : "/login";
  const primaryLabel = isDoctor
    ? t("returnDoctor")
    : isOrg
      ? t("returnOrg")
      : t("signInAccess");

  return (
    <div className="bg-hd-background flex min-h-screen flex-col overflow-hidden">
      <PublicHeader />
      <main className="relative flex flex-1 items-center justify-center p-4">
        {/* Background radial glow */}
        <div className="rounded-hd-pill bg-hd-danger-background pointer-events-none absolute -top-40 left-1/2 h-96 w-96 -translate-x-1/2 blur-3xl" />

        <Card accent="critical" className="shadow-clinical-2 relative w-full max-w-lg">
          <CardHeader className="text-center">
            <div className="mx-auto mb-2 flex items-center justify-center">
              <BrandEmblem size={44} />
            </div>
            <div className="rounded-hd-large bg-hd-danger-background text-hd-danger mx-auto my-2 flex h-12 w-12 items-center justify-center">
              <ShieldAlert className="h-6 w-6" />
            </div>
            <PageHeader
              title={
                isPendingPractitioner
                  ? t("awaiting")
                  : isRejectedPractitioner
                    ? t("rejected")
                    : t("title")
              }
              size="compact"
            />
            <CardDescription className="text-hd-caption text-hd-text-secondary mx-auto max-w-sm leading-relaxed">
              {isPendingPractitioner
                ? t("awaitingDetail")
                : isRejectedPractitioner
                  ? t("rejectedDetail")
                  : t("message")}
            </CardDescription>
          </CardHeader>

          <CardContent className="space-y-6">
            <div className="rounded-hd-large border-hd-border text-hd-caption bg-hd-surface-muted border p-4">
              <div className="border-hd-border flex justify-between border-b py-2">
                <span className="text-hd-text-disabled dark:text-hd-text-secondary">
                  {clinical("requiredAccess")}
                </span>
                <span className="text-hd-primary dark:text-hd-text-primary font-bold">
                  {requiredLabel}
                </span>
              </div>
              <div className="flex justify-between py-2 pt-2.5">
                <span className="text-hd-text-disabled dark:text-hd-text-secondary">
                  {clinical("currentAccess")}
                </span>
                <span
                  className={`font-bold ${isDoctor || isOrg ? "text-hd-secondary" : "text-hd-danger"}`}
                >
                  {currentLabel}
                </span>
              </div>
            </div>

            <div className="flex flex-col gap-2.5 sm:flex-row">
              <ButtonLink href={primaryHref} className="flex-1 gap-2 font-bold shadow-xs">
                {isDoctor ? (
                  <LayoutDashboard className="h-4 w-4" />
                ) : isOrg ? (
                  <Building2 className="h-4 w-4" />
                ) : (
                  <LogIn className="h-4 w-4" />
                )}
                <span>{primaryLabel}</span>
              </ButtonLink>

              <ButtonLink
                href="/login?switch=true"
                variant="outline"
                className="flex-1 gap-2 font-bold"
              >
                <KeyRound className="text-hd-secondary h-4 w-4" />
                <span>{isDoctor || isOrg ? t("switchAccount") : t("useOther")}</span>
              </ButtonLink>
            </div>

            <p className="text-hd-caption text-hd-text-secondary text-center leading-relaxed">
              {t("accessHelp")}
            </p>
          </CardContent>
        </Card>
      </main>
      <PublicFooter />
    </div>
  );
}
