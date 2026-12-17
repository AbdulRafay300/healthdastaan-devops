import { PageHeader } from "@/components/ui/states";
import { ButtonLink } from "@/components/ui/button-link";
import { getTranslations } from "next-intl/server";
import {
  ShieldCheck,
  Users,
  Network,
  ArrowRight,
  HeartPulse,
  Sparkles,
} from "lucide-react";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default async function AboutPage() {
  const t = await getTranslations();
  const pillars = [
    {
      icon: ShieldCheck,
      title: t("marketing.trust"),
      description: t("marketing.trustDetail"),
      accent: "text-hd-success",
      bg: "bg-hd-success-background",
    },
    {
      icon: Users,
      title: t("marketing.clinical"),
      description: t("marketing.clinicalDetail"),
      accent: "text-hd-secondary",
      bg: "bg-hd-accent",
    },
    {
      icon: Network,
      title: t("marketing.openHealth"),
      description: t("marketing.openHealthDetail"),
      accent: "text-hd-primary dark:text-hd-info",
      bg: "bg-hd-info-background",
    },
  ];

  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen flex-col">
      <PublicHeader />
      <main className="flex-1">
        {/* Hero Section */}
        <section className="relative overflow-hidden px-4 py-20 sm:px-6 sm:py-28 lg:px-8">
          <div className="rounded-hd-pill bg-hd-accent pointer-events-none absolute -top-32 left-1/2 -z-10 h-96 w-96 -translate-x-1/2 blur-3xl" />
          <div className="mx-auto max-w-4xl text-center">
            <div className="rounded-hd-pill border-hd-border bg-hd-accent text-hd-caption text-hd-secondary inline-flex items-center gap-2 border px-3.5 py-1 font-bold uppercase">
              <Sparkles className="h-3.5 w-3.5" />
              <span>{t("marketing.why")}</span>
            </div>
            <PageHeader
              title={t("marketing.aboutTitle")}
              size="display"
              className="mt-5"
            />
            <p className="text-hd-h3 text-hd-text-secondary mx-auto mt-6 max-w-2xl leading-8">
              {t("marketing.aboutDetail")}
            </p>
          </div>
        </section>

        {/* Pillars Grid */}
        <section className="mx-auto max-w-6xl px-4 pb-20 sm:px-6 lg:px-8">
          <div className="grid gap-6 md:grid-cols-3">
            {pillars.map(({ icon: Icon, title, description, accent, bg }) => (
              <div
                key={title}
                className="shadow-clinical-1 hover:shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface border p-7 transition-all duration-300 hover:-translate-y-1"
              >
                <div
                  className={`rounded-hd-xlarge flex h-12 w-12 items-center justify-center ${bg} ${accent}`}
                >
                  <Icon className="h-6 w-6" />
                </div>
                <h2 className="text-hd-h3 text-hd-primary dark:text-hd-text-primary mt-6 font-bold">
                  {title}
                </h2>
                <p className="text-hd-small text-hd-text-disabled dark:text-hd-text-secondary mt-3 leading-6">
                  {description}
                </p>
              </div>
            ))}
          </div>
        </section>

        {/* Banner CTA */}
        <section className="rounded-hd-xlarge bg-hd-primary text-hd-primary-foreground mx-4 mb-20 px-6 py-12 text-center sm:mx-6 lg:mx-auto lg:max-w-6xl lg:px-12">
          <div className="rounded-hd-xlarge bg-hd-surface/10 text-hd-secondary mx-auto flex h-14 w-14 items-center justify-center">
            <HeartPulse className="h-7 w-7" />
          </div>
          <h2 className="text-hd-h1 mt-4 font-bold">{t("marketing.network")}</h2>
          <p className="text-hd-info mx-auto mt-3 max-w-xl leading-7">
            {t("marketing.networkDetail")}
          </p>
          <div className="mt-7 flex flex-wrap items-center justify-center gap-4">
            <ButtonLink
              href="/signup"
              size="lg"
              className="shadow-glow-aqua gap-2 font-bold"
            >
              {t("marketing.join")}
              <ArrowRight aria-hidden="true" className="h-4 w-4 rtl:rotate-180" />
            </ButtonLink>
            <ButtonLink
              href="/organization/register"
              variant="outline"
              size="lg"
              className="border-hd-primary-foreground/30 text-hd-primary-foreground hover:bg-hd-surface/10 bg-transparent font-bold"
            >
              {t("marketing.register")}
            </ButtonLink>
          </div>
        </section>
      </main>
      <PublicFooter />
    </div>
  );
}
