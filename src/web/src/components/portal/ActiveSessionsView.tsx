"use client";

import { useCallback, useEffect, useState } from "react";
import { Laptop, LogOut, RefreshCw } from "lucide-react";
import { useLocale, useTranslations } from "next-intl";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  EmptyState,
  ErrorState,
  LoadingSkeleton,
  PageHeader,
} from "@/components/ui/states";
import { useAlert } from "@/components/ui/alert-system";
import type { ActiveSessionInfoDto } from "@/features/auth/auth-contracts";
import { authService } from "@/features/auth/auth-service";
import { formatDate } from "@/lib/display-formats";
import { getErrorReferenceLabel, getUserFacingErrorMessage } from "@/lib/api-client";

export function ActiveSessionsView() {
  const t = useTranslations("refinement");
  const locale = useLocale();
  const { success: announceSuccess, error: announceError } = useAlert();

  const [sessions, setSessions] = useState<ActiveSessionInfoDto[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [errorRef, setErrorRef] = useState<string | null>(null);
  const [busyId, setBusyId] = useState<string | null>(null);

  const loadSessions = useCallback(async () => {
    setLoading(true);
    setError(null);
    setErrorRef(null);
    try {
      const list = await authService.listSessions();
      setSessions(Array.isArray(list) ? list : []);
    } catch (err) {
      setError(getUserFacingErrorMessage(err));
      setErrorRef(getErrorReferenceLabel(err, locale));
    } finally {
      setLoading(false);
    }
  }, [locale]);

  useEffect(() => {
    const id = setTimeout(() => {
      void loadSessions();
    }, 0);
    return () => clearTimeout(id);
  }, [loadSessions]);

  const handleRevoke = async (id: string) => {
    setBusyId(id);
    try {
      await authService.revokeSession(id);
      announceSuccess(t("sessionRevoked"));
      await loadSessions();
    } catch (err) {
      announceError(getUserFacingErrorMessage(err));
    } finally {
      setBusyId(null);
    }
  };

  const handleSignOutOthers = async () => {
    setBusyId("others");
    try {
      await authService.signOutOtherSessions();
      announceSuccess(t("otherSessionsRevoked"));
      await loadSessions();
    } catch (err) {
      announceError(getUserFacingErrorMessage(err));
    } finally {
      setBusyId(null);
    }
  };

  const hasOtherSessions = sessions.some((s) => !s.current);

  return (
    <div className="space-y-6">
      <PageHeader
        title={t("activeSessionsTitle")}
        description={t("activeSessionsSubtitle")}
        action={
          <div className="flex flex-wrap gap-2">
            <Button
              type="button"
              variant="outline"
              onClick={() => void loadSessions()}
              className="gap-1.5"
            >
              <RefreshCw className="h-4 w-4" />
              Refresh
            </Button>
            {hasOtherSessions && (
              <Button
                type="button"
                variant="destructive"
                disabled={busyId !== null}
                onClick={() => void handleSignOutOthers()}
                className="gap-1.5"
              >
                <LogOut className="h-4 w-4" />
                {t("signOutOthers")}
              </Button>
            )}
          </div>
        }
      />

      {loading && <LoadingSkeleton />}
      {error && (
        <ErrorState retry={() => void loadSessions()}>
          <div className="space-y-1">
            <p>{error}</p>
            {errorRef && <p className="text-xs opacity-90">{errorRef}</p>}
          </div>
        </ErrorState>
      )}

      {!loading && !error && sessions.length === 0 && (
        <EmptyState>{t("noOtherSessions")}</EmptyState>
      )}

      {!loading && !error && sessions.length > 0 && (
        <div className="space-y-3">
          {sessions.map((session) => (
            <Card key={session.id}>
              <CardHeader className="pb-2">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div className="flex items-center gap-2">
                    <Laptop className="text-hd-secondary h-5 w-5" />
                    <CardTitle className="text-hd-body font-bold">
                      {session.device || "Web Browser Session"}
                    </CardTitle>
                  </div>
                  {session.current && (
                    <Badge variant="secondary">{t("currentDeviceBadge")}</Badge>
                  )}
                </div>
              </CardHeader>
              <CardContent className="flex flex-wrap items-center justify-between gap-3">
                <div className="text-hd-caption text-hd-text-secondary space-y-1">
                  <p>
                    {t("createdLabel")}: {formatDate(session.createdAt, locale)}
                  </p>
                  <p>
                    {t("lastActiveLabel")}: {formatDate(session.lastActiveAt, locale)}
                  </p>
                </div>
                {!session.current && (
                  <Button
                    type="button"
                    variant="outline"
                    disabled={busyId !== null}
                    onClick={() => void handleRevoke(session.id)}
                  >
                    {t("revokeSession")}
                  </Button>
                )}
              </CardContent>
            </Card>
          ))}
        </div>
      )}
    </div>
  );
}
