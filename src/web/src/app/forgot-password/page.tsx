import { LoadingSkeleton } from "@/components/ui/states";
import { Suspense } from "react";
import { ForgotPasswordForm } from "@/features/auth/ForgotPasswordForm";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default function ForgotPasswordPage() {
  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen flex-col">
      <PublicHeader />
      <main className="flex flex-1 items-center justify-center p-4 py-12">
        <Suspense fallback={<LoadingSkeleton />}>
          <ForgotPasswordForm />
        </Suspense>
      </main>
      <PublicFooter />
    </div>
  );
}
