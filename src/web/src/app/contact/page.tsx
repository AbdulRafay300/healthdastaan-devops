import { PageHeader } from "@/components/ui/states";
import { getTranslations } from "next-intl/server";
import { Mail, MapPin, MessageCircle, Sparkles } from "lucide-react";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";
import { ContactInquiryForm } from "@/components/forms/ContactInquiryForm";

export default async function ContactPage() {
  const t = await getTranslations();
  const contactDetails = [
    {
      icon: Mail,
      title: t("marketing.emailSupport"),
      value: "support@healthdastaan.com",
      description: t("marketing.emailSupportDetail"),
    },
    {
      icon: MessageCircle,
      title: t("marketing.onboarding"),
      value: "onboarding@healthdastaan.com",
      description: t("marketing.onboardingDetail"),
    },
    {
      icon: MapPin,
      title: t("marketing.reach"),
      value: t("marketing.nationwide"),
      description: t("marketing.reachDetail"),
    },
  ];

  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen flex-col">
      <PublicHeader />
      <main className="flex-1">
        <section className="relative overflow-hidden px-4 py-16 sm:px-6 sm:py-20 lg:px-8">
          <div className="rounded-hd-pill bg-hd-accent pointer-events-none absolute -top-32 left-1/2 -z-10 h-96 w-96 -translate-x-1/2 blur-3xl" />
          <div className="mx-auto max-w-7xl">
            <div className="mb-12">
              <div className="rounded-hd-pill border-hd-border bg-hd-accent text-hd-caption text-hd-secondary inline-flex items-center gap-2 border px-3.5 py-1 font-bold uppercase">
                <Sparkles className="h-3.5 w-3.5" />
                <span>{t("marketing.contactBrand")}</span>
              </div>
              <PageHeader
                title={t("marketing.careEasier")}
                size="display"
                className="mt-4"
              />
              <p className="text-hd-h3 text-hd-text-secondary mt-4 max-w-2xl">
                {t("marketing.contactDetail")}
              </p>
            </div>

            <div className="grid gap-10 lg:grid-cols-12">
              {/* Left Column: Contact Cards */}
              <div className="space-y-4 lg:col-span-5">
                {contactDetails.map(({ icon: Icon, title, value, description }) => (
                  <div
                    key={title}
                    className="shadow-clinical-1 hover:shadow-clinical-2 rounded-hd-xlarge border-hd-border bg-hd-surface flex gap-4 border p-6 transition-all duration-300"
                  >
                    <div className="rounded-hd-xlarge bg-hd-accent text-hd-secondary flex h-12 w-12 shrink-0 items-center justify-center">
                      <Icon className="h-6 w-6" />
                    </div>
                    <div>
                      <h2 className="text-hd-small text-hd-text-disabled dark:text-hd-text-secondary font-bold tracking-wider uppercase">
                        {title}
                      </h2>
                      <div className="text-hd-body text-hd-primary dark:text-hd-text-primary mt-0.5 font-extrabold">
                        {value}
                      </div>
                      <p className="text-hd-caption text-hd-text-disabled dark:text-hd-text-secondary mt-1 leading-5">
                        {description}
                      </p>
                    </div>
                  </div>
                ))}
              </div>

              {/* Right Column: Interactive Form */}
              <div className="lg:col-span-7">
                <ContactInquiryForm />
              </div>
            </div>
          </div>
        </section>
      </main>
      <PublicFooter />
    </div>
  );
}
