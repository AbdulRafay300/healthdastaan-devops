import { PageHeader } from "@/components/ui/states";
import { ButtonLink } from "@/components/ui/button-link";
import Link from "next/link";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { getTranslations } from "next-intl/server";
import { verifyServerAccessToken } from "@/lib/jwt-auth";
import { ArrowRight, HeartHandshake, ShieldCheck, Users } from "lucide-react";
import { Button } from "@/components/ui/button";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default async function HomePage() {
  const cookieStore = await cookies();
  const token = cookieStore.get("hd_access_token")?.value;

  if (token) {
    const auth = await verifyServerAccessToken(token);
    if (auth.isValid && !auth.isExpired && auth.verifiedRoles.length > 0) {
      redirect(`/${auth.verifiedRoles[0]}`);
    }
  }

  const t = await getTranslations();

  const highlights = [
    {
      icon: ShieldCheck,
      title: t("marketing.privacy"),
      description: t("marketing.privacyDetail"),
    },
    {
      icon: Users,
      title: t("marketing.conversations"),
      description: t("marketing.conversationsDetail"),
    },
    {
      icon: HeartHandshake,
      title: t("marketing.connected"),
      description: t("marketing.connectedDetail"),
    },
  ];

  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen flex-col">
      <PublicHeader />

      <main className="flex-1">
        <section className="relative overflow-hidden px-4 py-20 sm:px-6 sm:py-28 lg:px-8">
          <div className="rounded-hd-pill bg-hd-accent pointer-events-none absolute -top-32 left-1/2 -z-10 h-96 w-96 -translate-x-1/2 blur-3xl" />
          <div className="mx-auto max-w-4xl text-center">
            <p className="text-hd-small text-hd-secondary font-bold tracking-[0.2em] uppercase">
              {t("landing.badge")}
            </p>
            <PageHeader title={t("landing.heroTitle")} size="display" className="mt-5" />
            <p className="text-hd-h3 text-hd-text-secondary mx-auto mt-6 max-w-2xl leading-8">
              {t("landing.heroSubtitle")}
            </p>
            <div className="mt-9 flex flex-wrap items-center justify-center gap-4">
              <ButtonLink
                href="/about"
                size="lg"
                className="shadow-hd-secondary/15 h-12 gap-2 px-7 shadow-lg"
              >
                {t("marketing.learn")}
                <ArrowRight aria-hidden="true" className="h-4 w-4 rtl:rotate-180" />
              </ButtonLink>
              <ButtonLink
                href="/contact"
                variant="secondary"
                size="lg"
                className="h-12 px-7"
              >
                {t("marketing.talk")}
              </ButtonLink>
            </div>
          </div>
        </section>

        <section className="mx-auto grid max-w-6xl gap-5 px-4 pb-20 sm:px-6 md:grid-cols-3 lg:px-8">
          {highlights.map(({ icon: Icon, title, description }) => (
            <article
              key={title}
              className="rounded-hd-xlarge border-hd-border bg-hd-surface border p-7 shadow-xs transition-all duration-300 ease-[cubic-bezier(0.16,1,0.3,1)] hover:-translate-y-1 hover:shadow-md"
            >
              <div className="rounded-hd-xlarge bg-hd-success-background text-hd-success flex h-12 w-12 items-center justify-center">
                <Icon className="h-6 w-6" />
              </div>
              <h2 className="text-hd-h3 text-hd-primary dark:text-hd-text-primary mt-6 font-bold">
                {title}
              </h2>
              <p className="text-hd-small text-hd-text-disabled dark:text-hd-text-secondary mt-3 leading-6">
                {description}
              </p>
            </article>
          ))}
        </section>

        <section className="rounded-hd-xlarge bg-hd-primary text-hd-primary-foreground mx-4 mb-20 px-6 py-12 text-center sm:mx-6 lg:mx-auto lg:max-w-6xl lg:px-12">
          <h2 className="text-hd-h1 font-bold">{t("marketing.homeClosing")}</h2>
          <p className="text-hd-primary-foreground/90 mx-auto mt-3 max-w-xl leading-7">
            {t("marketing.homeClosingDetail")}
          </p>
          <Link href="/contact" className="mt-7 inline-block">
            <Button variant="secondary" size="lg">
              {t("marketing.touch")}
            </Button>
          </Link>
        </section>
      </main>

      <PublicFooter />
    </div>
  );
}
