import { PageHeader } from "@/components/ui/states";
import Link from "next/link";
import { getLocale } from "next-intl/server";
import { errorMessage } from "@/lib/error-message";

export default async function WrongPortal({
  searchParams,
}: {
  searchParams: Promise<{ destination?: string }>;
}) {
  const { destination } = await searchParams;
  const locale = await getLocale();
  return (
    <main className="mx-auto max-w-xl space-y-4 p-8">
      <PageHeader title={errorMessage("WRONG_PORTAL", locale)} />
      {destination === "admin" && (
        <a href="https://admin.healthdastaan.com/login">
          {locale === "ur"
            ? "\u0645\u0646\u062a\u0638\u0645 \u06a9\u0627 \u067e\u0648\u0631\u0679\u0644"
            : "Admin sign-in"}
        </a>
      )}{" "}
      <Link href="/login">
        {locale === "ur" ? "\u0648\u0627\u067e\u0633" : "Back to sign-in"}
      </Link>
    </main>
  );
}
