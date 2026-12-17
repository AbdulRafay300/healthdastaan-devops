import { SignupForm } from "@/features/auth/SignupForm";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default async function SignupPage() {
  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen flex-col">
      <PublicHeader />
      <main className="flex flex-1 items-center justify-center p-4 py-12">
        <SignupForm />
      </main>
      <PublicFooter />
    </div>
  );
}
