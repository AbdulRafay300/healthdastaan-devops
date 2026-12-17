import { PageHeader } from "@/components/ui/states";
import Link from "next/link";
import { ButtonLink } from "@/components/ui/button-link";
import { getTranslations } from "next-intl/server";
import { ArrowRight, Building2, Stethoscope, KeyRound } from "lucide-react";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default async function ServicesPage() {
  const t = await getTranslations();
  const services = [
    [
      "/signup",
      Stethoscope,
      t("marketing.doctorWorkspace"),
      t("marketing.doctorWorkspaceDetail"),
    ],
    [
      "/organization/register",
      Building2,
      t("marketing.facilityWorkspace"),
      t("marketing.facilityWorkspaceDetail"),
    ],
    ["/signup", KeyRound, t("marketing.secure"), t("marketing.secureDetail")],
  ] as const;
  return (
    <div className="bg-hd-background text-hd-text-primary min-h-screen">
      <PublicHeader />
      <main className="mx-auto max-w-7xl px-4 py-20 sm:px-6 lg:px-8">
        <p className="text-hd-small text-hd-secondary font-bold tracking-[0.2em] uppercase">
          {t("marketing.two")}
        </p>
        <PageHeader
          title={t("marketing.servicesTitle")}
          size="display"
          className="mt-4 max-w-3xl"
        />
        <div className="mt-14 grid gap-6 lg:grid-cols-3">
          {services.map(([href, Icon, title, description]) => {
            const ServiceIcon = Icon as typeof Stethoscope;
            return (
              <div
                key={String(title)}
                className="rounded-hd-xlarge border-hd-border bg-hd-surface border p-7 shadow-xs transition-all duration-300 ease-[cubic-bezier(0.16,1,0.3,1)] hover:-translate-y-1 hover:shadow-md"
              >
                <ServiceIcon className="text-hd-secondary h-8 w-8" />
                <h2 className="text-hd-h3 mt-6 font-bold">{String(title)}</h2>
                <p className="text-hd-small text-hd-text-disabled dark:text-hd-text-secondary mt-3 min-h-20 leading-6">
                  {String(description)}
                </p>
                <Link
                  href={href}
                  className="text-hd-small text-hd-secondary hover:text-hd-secondary mt-7 inline-flex items-center gap-2 font-bold transition-all hover:translate-x-0.5"
                >
                  {t("marketing.start")}{" "}
                  <ArrowRight aria-hidden="true" className="h-4 w-4 rtl:rotate-180" />
                </Link>
              </div>
            );
          })}
        </div>
        <div className="shadow-clinical-2 rounded-hd-xlarge bg-hd-primary text-hd-primary-foreground mt-16 p-8 sm:p-12">
          <h2 className="text-hd-h2 font-bold">{t("marketing.ready")}</h2>
          <p className="text-hd-small text-hd-info mt-2 max-w-xl leading-6">
            {t("marketing.choose")}
          </p>
          <div className="mt-6 flex flex-wrap gap-3">
            <ButtonLink
              href="/signup"
              variant="secondary"
              className="shadow-glow-aqua font-bold"
            >
              {t("marketing.join")}
            </ButtonLink>
            <ButtonLink
              href="/organization/register"
              variant="outline"
              className="border-hd-primary-foreground/30 text-hd-primary-foreground hover:bg-hd-surface/10 bg-transparent font-bold"
            >
              {t("marketing.register")}
            </ButtonLink>
          </div>
        </div>
      </main>
      <PublicFooter />
    </div>
  );
}
