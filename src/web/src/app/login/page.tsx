import { Suspense } from "react";
import { LoginForm } from "@/features/auth/LoginForm";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { PublicFooter } from "@/components/layout/PublicFooter";

export default async function LoginPage() {
  return (
    <div className="bg-hd-background text-hd-text-primary flex min-h-screen flex-col">
      <PublicHeader />

      {/* Main Form Center */}
      <main className="flex flex-1 items-center justify-center p-4 py-12 sm:p-6 lg:p-8">
        <Suspense
          fallback={
            <div className="rounded-hd-xlarge bg-hd-surface-muted h-96 w-full max-w-md animate-pulse p-8" />
          }
        >
          <LoginForm />
        </Suspense>
      </main>
      <PublicFooter />
    </div>
  );
}
