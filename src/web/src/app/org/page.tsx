import { getTranslations } from "next-intl/server";
import { DashboardCounts } from "@/components/ui/dashboard-counts";

export default async function Page() {
  const t = await getTranslations("workspace");
  return <DashboardCounts title={t("org")} organization />;
}
