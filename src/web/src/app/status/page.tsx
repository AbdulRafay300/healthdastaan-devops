"use client";

import { useEffect, useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import { PublicFooter } from "@/components/layout/PublicFooter";
import { PublicHeader } from "@/components/layout/PublicHeader";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { ErrorState, LoadingSkeleton, PageHeader } from "@/components/ui/states";
import { getApiBaseUrl } from "@/lib/config";
import { formatPakistanTime } from "@/lib/display-formats";

type Health =
  | { status: "loading" }
  | { status: "unavailable" }
  | { status: "ready"; latency: number; checkedAt: Date };

export default function StatusPage() {
  const locale = useLocale();
  const t = useTranslations("serviceHealth");
  const [revision, setRevision] = useState(0);
  const [health, setHealth] = useState<Health>({ status: "loading" });

  useEffect(() => {
    const controller = new AbortController();
    const start = performance.now();
    fetch(`${getApiBaseUrl()}/v1/health`, {
      headers: { Accept: "application/json" },
      signal: controller.signal,
    })
      .then((response) => {
        if (controller.signal.aborted) return;
        setHealth(
          response.ok
            ? {
                status: "ready",
                latency: Math.round(performance.now() - start),
                checkedAt: new Date(),
              }
            : { status: "unavailable" }
        );
      })
      .catch(() => {
        if (!controller.signal.aborted) setHealth({ status: "unavailable" });
      });
    return () => controller.abort();
  }, [revision]);

  function refresh() {
    setHealth({ status: "loading" });
    setRevision((previous) => previous + 1);
  }

  return (
    <div className="bg-hd-background flex min-h-screen flex-col">
      <PublicHeader />
      <main className="mx-auto w-full max-w-5xl flex-1 space-y-6 px-4 py-8">
        <PageHeader
          title={t("title")}
          description={t("description")}
          action={
            <Button
              variant="outline"
              disabled={health.status === "loading"}
              onClick={refresh}
            >
              {t("refresh")}
            </Button>
          }
        />
        {health.status === "loading" && <LoadingSkeleton />}
        {health.status === "unavailable" && (
          <ErrorState retry={refresh}>{t("unavailable")}</ErrorState>
        )}
        {health.status === "ready" && (
          <Card>
            <CardContent>
              <dl className="grid gap-4 pt-4 sm:grid-cols-3" aria-live="polite">
                <div>
                  <dt className="font-semibold">{t("api")}</dt>
                  <dd className="text-hd-success">{t("responding")}</dd>
                </div>
                <div>
                  <dt className="font-semibold">{t("latency")}</dt>
                  <dd>{t("milliseconds", { latency: String(health.latency) })}</dd>
                </div>
                <div>
                  <dt className="font-semibold">{t("checkedAt")}</dt>
                  <dd>
                    <time dateTime={health.checkedAt.toISOString()}>
                      {formatPakistanTime(health.checkedAt, locale)}
                    </time>
                  </dd>
                </div>
              </dl>
            </CardContent>
          </Card>
        )}
      </main>
      <PublicFooter />
    </div>
  );
}
