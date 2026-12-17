import { PageHeader } from "@/components/ui/states";
import { getTranslations } from "next-intl/server";
import { Bell, Download, Smartphone, ShieldCheck } from "lucide-react";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default async function MobileAppPage() {
  const t = await getTranslations();
  const benefits = [
    {
      icon: Smartphone,
      title: t("workspace.mobileNear"),
      description: t("workspace.mobileNearDetail"),
    },
    {
      icon: Bell,
      title: t("workspace.mobileUp"),
      description: t("workspace.mobileUpDetail"),
    },
    {
      icon: ShieldCheck,
      title: t("workspace.mobilePrivacy"),
      description: t("workspace.mobilePrivacyDetail"),
    },
  ];

  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen flex-col">
      <PublicHeader />
      <main className="flex-1">
        <section className="relative overflow-hidden px-4 py-20 sm:px-6 sm:py-28 lg:px-8">
          <div className="rounded-hd-pill bg-hd-accent pointer-events-none absolute -top-32 left-1/2 -z-10 h-96 w-96 -translate-x-1/2 blur-3xl" />
          <div className="mx-auto max-w-3xl text-center">
            <div className="rounded-hd-xlarge bg-hd-success-background text-hd-secondary mx-auto flex h-16 w-16 items-center justify-center">
              <Smartphone className="h-8 w-8" />
            </div>
            <p className="text-hd-small text-hd-secondary mt-7 font-bold tracking-[0.2em] uppercase">
              {t("marketing.mobileTitle")}
            </p>
            <PageHeader
              title={t("marketing.mobileHero")}
              size="display"
              className="mt-4"
            />
            <p className="text-hd-h3 text-hd-text-secondary mx-auto mt-6 max-w-2xl leading-8">
              {t("marketing.mobileDetail")}
            </p>
            <div className="mt-9 flex flex-wrap justify-center gap-4">
              <div className="shadow-clinical-1 rounded-hd-xlarge border-hd-border bg-hd-surface hover:border-hd-secondary flex items-center gap-3 border px-5 py-3 text-left transition-all">
                <Download className="text-hd-secondary h-6 w-6" />
                <span>
                  <span className="text-hd-caption text-hd-text-disabled dark:text-hd-text-secondary block font-bold tracking-wider uppercase">
                    {t("marketing.coming")}
                  </span>
                  <span className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
                    {t("marketing.playStore")}
                  </span>
                </span>
              </div>
              <div className="shadow-clinical-1 rounded-hd-xlarge border-hd-border bg-hd-surface hover:border-hd-secondary flex items-center gap-3 border px-5 py-3 text-left transition-all">
                <Smartphone className="text-hd-primary dark:text-hd-info h-6 w-6" />
                <span>
                  <span className="text-hd-caption text-hd-text-disabled dark:text-hd-text-secondary block font-bold tracking-wider uppercase">
                    {t("marketing.coming")}
                  </span>
                  <span className="text-hd-small text-hd-primary dark:text-hd-text-primary font-bold">
                    {t("marketing.appStore")}
                  </span>
                </span>
              </div>
            </div>
          </div>
        </section>

        <section className="mx-auto grid max-w-6xl gap-5 px-4 pb-20 sm:px-6 md:grid-cols-3 lg:px-8">
          {benefits.map(({ icon: Icon, title, description }) => (
            <article
              key={title}
              className="rounded-hd-xlarge border-hd-border bg-hd-surface border p-7 shadow-xs transition-all duration-300 ease-[cubic-bezier(0.16,1,0.3,1)] hover:-translate-y-1 hover:shadow-md"
            >
              <Icon className="text-hd-secondary h-7 w-7" />
              <h2 className="text-hd-h3 text-hd-primary dark:text-hd-text-primary mt-5 font-bold">
                {title}
              </h2>
              <p className="text-hd-small text-hd-text-disabled dark:text-hd-text-secondary mt-3 leading-6">
                {description}
              </p>
            </article>
          ))}
        </section>

        <section className="rounded-hd-xlarge bg-hd-primary text-hd-primary-foreground mx-4 mb-20 px-6 py-10 text-center sm:mx-6 lg:mx-auto lg:max-w-6xl">
          <h2 className="text-hd-h2 font-bold">{t("marketing.announce")}</h2>
          <p className="text-hd-info mx-auto mt-3 max-w-xl leading-7">
            {t("marketing.follow")}
          </p>
        </section>
      </main>
      <PublicFooter />
    </div>
  );
}
