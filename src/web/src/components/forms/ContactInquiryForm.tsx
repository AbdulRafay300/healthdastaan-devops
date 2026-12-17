import { getTranslations } from "next-intl/server";
import { EmptyState } from "@/components/ui/states";

export async function ContactInquiryForm() {
  const t = await getTranslations("workspace");
  return (
    <section className="space-y-4">
      <h2 className="text-hd-h2 text-hd-primary font-bold">{t("contactInquiry")}</h2>
      <EmptyState>{t("planned")}</EmptyState>
    </section>
  );
}
