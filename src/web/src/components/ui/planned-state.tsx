import { getTranslations } from "next-intl/server";
import { EmptyState, PageHeader } from "./states";

export async function PlannedState({ title }: { title: string }) {
  const t = await getTranslations("workspace");
  return (
    <section className="space-y-4">
      <PageHeader title={t(title)} />
      <EmptyState>{t("planned")}</EmptyState>
    </section>
  );
}
