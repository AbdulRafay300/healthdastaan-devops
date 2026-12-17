import { PageHeader } from "@/components/ui/states";
import Link from "next/link";
import { getLocale } from "next-intl/server";
import { errorMessage } from "@/lib/error-message";
export default async function PendingApproval() {
  const locale = await getLocale();
  return (
    <main className="mx-auto max-w-xl space-y-4 p-8">
      <PageHeader title={errorMessage("ORGANIZATION_PENDING", locale)} />
      <Link href="/login?portal=org">
        {locale === "ur" ? "\u0648\u0627\u067e\u0633" : "Back to sign-in"}
      </Link>
    </main>
  );
}
