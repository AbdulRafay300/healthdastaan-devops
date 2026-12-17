"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import { Clock } from "lucide-react";
import { useTranslations } from "next-intl";
import { Button } from "@/components/ui/button";
import { Modal } from "@/components/ui/modal";
import { authService } from "@/features/auth/auth-service";
import { clearSession } from "@/features/auth/session-store";
import { ApiError } from "@/lib/api-client";

const IDLE_POLL_INTERVAL_MS = 30_000;
const WARNING_THRESHOLD_SECONDS = 60;
const BROADCAST_CHANNEL_NAME = "hd_session_sync";

export function broadcastSessionEvent(type: "activity" | "logout" | "idle_logout"): void {
  if (typeof BroadcastChannel === "undefined") return;
  try {
    const channel = new BroadcastChannel(BROADCAST_CHANNEL_NAME);
    channel.postMessage({ type, at: Date.now() });
    channel.close();
  } catch {
    // Ignore restricted context BroadcastChannel errors
  }
}

export function IdleSessionGuard() {
  const t = useTranslations("refinement");
  const router = useRouter();

  const [warningSeconds, setWarningSeconds] = useState<number | null>(null);
  const [stayBusy, setStayBusy] = useState(false);
  const signedOutRef = useRef(false);

  const performSignOut = useCallback(
    (reason: "idle" | "logout" = "idle", shouldBroadcast = false) => {
      if (signedOutRef.current) return;
      signedOutRef.current = true;
      setWarningSeconds(null);
      if (shouldBroadcast) {
        broadcastSessionEvent(reason === "idle" ? "idle_logout" : "logout");
      }
      if (reason === "idle" && typeof window !== "undefined") {
        window.dispatchEvent(new CustomEvent("hd:idle-signout"));
      }
      clearSession();
      void authService.logout().finally(() => {
        router.replace(reason === "idle" ? "/login?reason=idle" : "/login");
      });
    },
    [router]
  );

  const checkSessionStatus = useCallback(async () => {
    if (signedOutRef.current) return;
    try {
      const status = await authService.getSessionStatus(true);
      const remaining =
        typeof status?.idleRemainingSeconds === "number"
          ? status.idleRemainingSeconds
          : typeof status?.remainingSeconds === "number"
            ? status.remainingSeconds
            : null;

      if (remaining !== null && remaining <= 0) {
        performSignOut("idle", true);
        return;
      }
      if (remaining !== null && remaining <= WARNING_THRESHOLD_SECONDS) {
        setWarningSeconds(remaining);
      } else if (remaining !== null) {
        setWarningSeconds(null);
      }
    } catch (err) {
      if (
        err instanceof ApiError &&
        (err.errorCode === "SESSION_IDLE_TIMEOUT" || err.errorCode === "SESSION_EXPIRED")
      ) {
        performSignOut("idle", true);
      }
    }
  }, [performSignOut]);

  useEffect(() => {
    const pollId = setInterval(() => {
      void checkSessionStatus();
    }, IDLE_POLL_INTERVAL_MS);

    const onSessionExpired = () => {
      performSignOut("idle", true);
    };
    window.addEventListener("hd:session-expired", onSessionExpired);

    let channel: BroadcastChannel | null = null;
    if (typeof BroadcastChannel !== "undefined") {
      try {
        channel = new BroadcastChannel(BROADCAST_CHANNEL_NAME);
        channel.onmessage = (event: MessageEvent<{ type?: string }>) => {
          if (event.data?.type === "idle_logout") {
            performSignOut("idle", false);
          } else if (event.data?.type === "logout") {
            performSignOut("logout", false);
          } else if (event.data?.type === "activity") {
            setWarningSeconds(null);
          }
        };
      } catch {
        channel = null;
      }
    }

    return () => {
      clearInterval(pollId);
      window.removeEventListener("hd:session-expired", onSessionExpired);
      if (channel) channel.close();
    };
  }, [checkSessionStatus, performSignOut]);

  useEffect(() => {
    if (warningSeconds === null) return;
    const countdownId = setInterval(() => {
      setWarningSeconds((prev) => {
        if (prev === null) return null;
        if (prev <= 1) {
          performSignOut("idle", true);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);
    return () => clearInterval(countdownId);
  }, [warningSeconds, performSignOut]);

  const handleStaySignedIn = async () => {
    setStayBusy(true);
    try {
      await authService.me();
      setWarningSeconds(null);
      broadcastSessionEvent("activity");
    } catch (err) {
      if (
        err instanceof ApiError &&
        (err.errorCode === "SESSION_IDLE_TIMEOUT" || err.errorCode === "SESSION_EXPIRED")
      ) {
        performSignOut("idle", true);
      }
    } finally {
      setStayBusy(false);
    }
  };

  if (warningSeconds === null) return null;

  return (
    <Modal
      label={t("idleTitle")}
      busy={stayBusy}
      onClose={() => {
        if (!stayBusy) void handleStaySignedIn();
      }}
    >
      <div className="space-y-4">
        <div className="flex items-center gap-2">
          <Clock className="text-hd-secondary h-5 w-5" />
          <h2 className="text-hd-h2 font-bold">{t("idleTitle")}</h2>
        </div>
        <p className="text-hd-small text-hd-text-secondary">
          {t("idleBody", { seconds: warningSeconds })}
        </p>
        <div className="flex flex-wrap gap-2">
          <Button
            type="button"
            variant="outline"
            disabled={stayBusy}
            onClick={async () => {
              await authService.logout();
              performSignOut("logout", true);
            }}
          >
            {t("signOutNow")}
          </Button>
          <Button
            type="button"
            data-initial-focus
            disabled={stayBusy}
            onClick={() => void handleStaySignedIn()}
          >
            {t("staySignedIn")}
          </Button>
        </div>
      </div>
    </Modal>
  );
}
