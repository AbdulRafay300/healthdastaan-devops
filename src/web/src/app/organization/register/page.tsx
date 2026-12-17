import { OrganizationRegistrationForm } from "@/features/org/OrganizationRegistrationForm";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default function OrganizationRegisterPage() {
  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen flex-col">
      <PublicHeader />
      <main className="flex flex-1 justify-center p-4 py-12 sm:p-8">
        <OrganizationRegistrationForm />
      </main>
      <PublicFooter />
    </div>
  );
}
