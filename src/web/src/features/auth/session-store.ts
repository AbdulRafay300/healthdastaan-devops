import type { AuthUserDto } from "./auth-contracts";

export interface StoredUser extends AuthUserDto {
  profileId?: string;
  organizationId?: string;
}

export interface StoredSession {
  user?: StoredUser;
}

let memorySession: StoredSession | null = null;
let refreshPromise: Promise<boolean> | null = null;
let sessionExpiredLock = false;

/**
 * Tokens are stored exclusively in server-managed HttpOnly, Secure, SameSite=Strict cookies.
 * Client JavaScript never stores or reads access/refresh tokens.
 */
export function getAccessToken(): string | null {
  return null;
}

export function getRefreshToken(): string | null {
  return null;
}

export function getStoredUser(): StoredUser | undefined {
  return memorySession?.user;
}

export function notifyAuthChange(): void {
  if (typeof window !== "undefined") {
    window.dispatchEvent(new Event("healthdastaan-auth-changed"));
  }
}

export function subscribeAuth(callback: () => void): () => void {
  if (typeof window === "undefined") return () => {};
  window.addEventListener("healthdastaan-auth-changed", callback);
  return () => {
    window.removeEventListener("healthdastaan-auth-changed", callback);
  };
}

export function saveSession(session: StoredSession): void {
  sessionExpiredLock = false;
  memorySession = { user: session.user };
  notifyAuthChange();
}

export function isSessionExpiredLocked(): boolean {
  return sessionExpiredLock;
}

export function notifySessionExpired(reason?: string): void {
  sessionExpiredLock = true;
  if (typeof window !== "undefined") {
    window.dispatchEvent(
      new CustomEvent("hd:session-expired", {
        detail: { reason: reason || "SESSION_EXPIRED" },
      })
    );
  }
}

export function clearSession(): void {
  memorySession = null;
  if (typeof window !== "undefined") {
    // Clean up any legacy reset/session keys on logout
    try {
      window.sessionStorage.removeItem("healthdastaan-session");
      window.sessionStorage.removeItem("hd_password_reset_identifier");
      window.sessionStorage.removeItem("hd_password_reset_userId");
    } catch {
      // Ignore storage access errors
    }
  }
  notifyAuthChange();
}

/**
 * Fetches the authoritative current user from BFF GET /api/auth/me and hydrates memorySession.
 */
export async function hydrateSession(options?: {
  background?: boolean;
}): Promise<StoredUser | null> {
  if (typeof window === "undefined" || sessionExpiredLock) return null;
  try {
    const headers: Record<string, string> = { Accept: "application/json" };
    if (options?.background) {
      headers["X-Background-Request"] = "1";
    }
    const res = await fetch("/api/auth/me", {
      method: "GET",
      credentials: "include",
      headers,
      cache: "no-store",
    });
    if (!res.ok) {
      if (res.status === 401) {
        const errBody = (await res.json().catch(() => null)) as {
          errorCode?: string;
        } | null;
        if (
          errBody?.errorCode === "SESSION_IDLE_TIMEOUT" ||
          errBody?.errorCode === "SESSION_EXPIRED"
        ) {
          notifySessionExpired(errBody.errorCode);
        }
      }
      clearSession();
      return null;
    }
    const user = (await res.json()) as StoredUser;
    saveSession({ user });
    return user;
  } catch {
    return null;
  }
}

/**
 * Concurrency-safe token rotation via BFF POST /api/auth/refresh.
 * Server reads the HttpOnly refresh token cookie and rotates both HttpOnly cookies.
 */
export async function refreshSession(): Promise<boolean> {
  if (refreshPromise) {
    return refreshPromise;
  }

  refreshPromise = (async () => {
    try {
      const response = await fetch("/api/auth/refresh", {
        method: "POST",
        credentials: "include",
        headers: {
          Accept: "application/json",
        },
        cache: "no-store",
      });

      if (!response.ok) {
        const errBody = (await response.json().catch(() => null)) as {
          errorCode?: string;
        } | null;
        if (
          errBody?.errorCode === "SESSION_IDLE_TIMEOUT" ||
          errBody?.errorCode === "SESSION_EXPIRED"
        ) {
          notifySessionExpired(errBody.errorCode);
        }
        clearSession();
        return false;
      }

      return true;
    } catch {
      clearSession();
      return false;
    } finally {
      refreshPromise = null;
    }
  })();

  return refreshPromise;
}
