import { PageHeader } from "@/components/ui/states";
import { ButtonLink } from "@/components/ui/button-link";
import { FileQuestion, ArrowLeft } from "lucide-react";
import { Card, CardContent, CardDescription, CardHeader } from "@/components/ui/card";
import { BrandEmblem } from "@/components/ui/brand-emblem";
import { getTranslations } from "next-intl/server";

export default async function NotFoundPage() {
  const t = await getTranslations("notFound");

  return (
    <main className="bg-hd-background relative flex min-h-screen items-center justify-center overflow-hidden p-4">
      <div className="rounded-hd-pill bg-hd-secondary/10 pointer-events-none absolute -top-40 left-1/2 h-96 w-96 -translate-x-1/2 blur-3xl" />

      <Card
        accent="monitoring"
        className="shadow-clinical-2 relative w-full max-w-md text-center"
      >
        <CardHeader>
          <div className="mx-auto mb-2 flex items-center justify-center">
            <BrandEmblem size={44} />
          </div>
          <div className="rounded-hd-large text-hd-secondary bg-hd-surface-muted mx-auto my-2 flex h-12 w-12 items-center justify-center">
            <FileQuestion className="h-6 w-6" />
          </div>
          <PageHeader title={t("title")} size="compact" />
          <CardDescription className="text-hd-caption text-hd-text-secondary">
            {t("message")}
          </CardDescription>
        </CardHeader>
        <CardContent>
          <ButtonLink href="/" className="w-full gap-2 font-semibold">
            <ArrowLeft aria-hidden="true" className="h-4 w-4 rtl:rotate-180" />
            <span>{t("backHome")}</span>
          </ButtonLink>
        </CardContent>
      </Card>
    </main>
  );
}
