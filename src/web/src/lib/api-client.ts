import { errorMessage, formatErrorReference } from "./error-message";
import { getApiBaseUrl } from "./config";
import {
  clearSession,
  notifySessionExpired,
  refreshSession,
} from "@/features/auth/session-store";

export interface ApiFieldError {
  field: string;
  errorCode: string;
}

export interface ApiErrorShape {
  statusCode: number;
  errorCode: string;
  message: string;
  requestId?: string;
  field?: string;
  feature?: string;
  missingFields?: string[];
  retryAfterSeconds?: number;
  errors?: ApiFieldError[];
  raw?: unknown;
}

export class ApiError extends Error {
  readonly statusCode: number;
  readonly errorCode: string;
  readonly requestId?: string;
  readonly field?: string;
  readonly feature?: string;
  readonly missingFields?: string[];
  readonly retryAfterSeconds?: number;
  readonly errors?: ApiFieldError[];
  readonly raw?: unknown;

  constructor(shape: ApiErrorShape) {
    super(shape.message);
    this.name = "ApiError";
    this.statusCode = shape.statusCode;
    this.errorCode = shape.errorCode;
    this.requestId = shape.requestId;
    this.field = shape.field;
    this.feature = shape.feature;
    this.missingFields = shape.missingFields;
    this.retryAfterSeconds = shape.retryAfterSeconds;
    this.errors = shape.errors;
    this.raw = shape.raw;
    Object.setPrototypeOf(this, ApiError.prototype);
  }
}

export type TransportErrorCode =
  | "NETWORK_ERROR"
  | "NETWORK_UNAVAILABLE"
  | "REQUEST_ABORTED"
  | "REQUEST_TIMEOUT"
  | "SERVER_UNREACHABLE";

export class ApiTransportError extends ApiError {
  readonly cause: unknown;

  constructor(
    errorCode: TransportErrorCode,
    message: string,
    requestId: string,
    cause: unknown
  ) {
    super({
      statusCode: 0,
      errorCode,
      message,
      requestId,
      raw: cause,
    });
    this.name = "ApiTransportError";
    this.cause = cause;
    Object.setPrototypeOf(this, ApiTransportError.prototype);
  }
}

function resolveClientLocale(): string {
  return typeof document === "undefined" ? "en" : document.documentElement.lang || "en";
}

export function getUserFacingErrorMessage(error: unknown, fallback?: string): string {
  const locale = resolveClientLocale();
  return error instanceof ApiError
    ? errorMessage(error.errorCode, locale)
    : (fallback ?? errorMessage(null, locale));
}

export function getErrorReferenceLabel(error: unknown, locale?: string): string | null {
  if (!(error instanceof ApiError)) return null;
  return formatErrorReference(error.requestId, locale ?? resolveClientLocale());
}

export function extractApiFieldErrors(
  error: unknown,
  locale?: string
): Record<string, string> {
  if (!(error instanceof ApiError)) return {};
  const loc = locale ?? resolveClientLocale();
  const mapped: Record<string, string> = {};
  if (Array.isArray(error.errors)) {
    for (const item of error.errors) {
      if (item.field) {
        mapped[item.field] = errorMessage(item.errorCode, loc);
      }
    }
  }
  if (error.field && !mapped[error.field]) {
    mapped[error.field] = errorMessage(error.errorCode, loc);
  }
  return mapped;
}

/**
 * Normalizes backend error payloads into a typed ApiError instance.
 * Backend standard error shape: { statusCode, errorCode, message, requestId }
 */
export function normalizeApiError(
  responseStatus: number,
  data: unknown,
  fallbackRequestId?: string
): ApiError {
  const locale = resolveClientLocale();
  if (typeof data === "object" && data !== null) {
    const errorObj = data as Record<string, unknown>;
    const statusCode =
      typeof errorObj.statusCode === "number" ? errorObj.statusCode : responseStatus;
    const errorCode =
      typeof errorObj.errorCode === "string"
        ? errorObj.errorCode
        : `ERR_HTTP_${statusCode}`;

    const message = errorMessage(errorCode, locale);
    const requestId =
      typeof errorObj.requestId === "string" ? errorObj.requestId : fallbackRequestId;
    const field = typeof errorObj.field === "string" ? errorObj.field : undefined;
    const feature = typeof errorObj.feature === "string" ? errorObj.feature : undefined;
    const retryAfterSeconds =
      typeof errorObj.retryAfterSeconds === "number"
        ? errorObj.retryAfterSeconds
        : undefined;
    const missingFields = Array.isArray(errorObj.missingFields)
      ? errorObj.missingFields.filter((v): v is string => typeof v === "string")
      : undefined;
    const errors = Array.isArray(errorObj.errors)
      ? errorObj.errors
          .filter(
            (v): v is { field?: unknown; errorCode?: unknown } =>
              typeof v === "object" && v !== null
          )
          .map((v) => ({
            field: typeof v.field === "string" ? v.field : "",
            errorCode: typeof v.errorCode === "string" ? v.errorCode : errorCode,
          }))
          .filter((v) => v.field.length > 0)
      : undefined;

    return new ApiError({
      statusCode,
      errorCode,
      message,
      requestId,
      field,
      feature,
      missingFields,
      retryAfterSeconds,
      errors,
      raw: data,
    });
  }

  return new ApiError({
    statusCode: responseStatus,
    errorCode: `ERR_HTTP_${responseStatus}`,
    message: errorMessage(null, locale),
    requestId: fallbackRequestId,
    raw: data,
  });
}

function generateRequestId(): string {
  if (typeof crypto !== "undefined" && typeof crypto.randomUUID === "function") {
    return crypto.randomUUID();
  }
  return `req_${Date.now()}_${Math.random().toString(36).substring(2, 9)}`;
}

export interface RequestOptions extends Omit<RequestInit, "body"> {
  body?: unknown;
  params?: Record<string, string | number | boolean | undefined>;
  baseUrl?: string;
  background?: boolean;
  timeoutMs?: number;
  retries?: number;
}

function isAuthEndpoint(endpoint: string): boolean {
  return (
    endpoint.includes("/auth/login") ||
    endpoint.includes("/auth/refresh") ||
    endpoint.includes("/auth/logout") ||
    endpoint.startsWith("/v1/practitioners/me/application") ||
    endpoint.startsWith("/v1/practitioners/me/credentials")
  );
}

/**
 * Unwraps standard backend envelope `{ success: true, data: T, meta?, requestId }`.
 * Falls back to returning the payload directly for non-enveloped endpoints (/v1/auth/*, /v1/fhir/*).
 */
export function unwrapEnvelope<T>(payload: unknown): T {
  if (
    typeof payload === "object" &&
    payload !== null &&
    "success" in payload &&
    "data" in payload
  ) {
    return (payload as { data: T }).data;
  }
  return payload as T;
}

export interface PaginatedResult<T> {
  items: T[];
  meta: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
}

export function unwrapPaginatedEnvelope<T>(payload: unknown): PaginatedResult<T> {
  if (typeof payload === "object" && payload !== null) {
    const obj = payload as Record<string, unknown>;
    if ("success" in obj && "data" in obj && Array.isArray(obj.data)) {
      const metaObj = (obj.meta as Record<string, unknown>) || {};
      return {
        items: obj.data as T[],
        meta: {
          page: Number(metaObj.page ?? 1),
          limit: Number(metaObj.limit ?? 20),
          total: Number(metaObj.total ?? obj.data.length),
          totalPages: Number(metaObj.totalPages ?? 1),
        },
      };
    }
    if (Array.isArray(obj.items)) {
      const metaObj = (obj.meta as Record<string, unknown>) || {};
      return {
        items: obj.items as T[],
        meta: {
          page: Number(metaObj.page ?? 1),
          limit: Number(metaObj.limit ?? 20),
          total: Number(metaObj.total ?? obj.items.length),
          totalPages: Number(metaObj.totalPages ?? 1),
        },
      };
    }
    if (Array.isArray(payload)) {
      return {
        items: payload as T[],
        meta: { page: 1, limit: payload.length, total: payload.length, totalPages: 1 },
      };
    }
  }
  return { items: [], meta: { page: 1, limit: 20, total: 0, totalPages: 1 } };
}

function buildTargetUrl(
  endpoint: string,
  baseUrl?: string,
  params?: Record<string, string | number | boolean | undefined>
): string {
  const normalizedEndpoint = endpoint.startsWith("/") ? endpoint : `/${endpoint}`;

  let target: URL;
  if (typeof window !== "undefined" && !baseUrl) {
    // Browser calls go strictly through Next.js BFF (/api/* or /api/proxy/v1/*)
    const bffPath = normalizedEndpoint.startsWith("/api/")
      ? normalizedEndpoint
      : normalizedEndpoint.startsWith("/v1/")
        ? `/api/proxy${normalizedEndpoint}`
        : `/api/proxy/v1${normalizedEndpoint}`;
    target = new URL(bffPath, window.location.origin);
  } else {
    const resolvedBase = (baseUrl || getApiBaseUrl())
      .replace(/\/+$/, "")
      .replace(/\/v1$/, "");
    target = new URL(`${resolvedBase}${normalizedEndpoint}`);
  }

  if (params) {
    Object.entries(params).forEach(([key, val]) => {
      if (val !== undefined) {
        target.searchParams.append(key, String(val));
      }
    });
  }

  return typeof window !== "undefined" && !baseUrl
    ? `${target.pathname}${target.search}`
    : target.toString();
}

export async function apiClient<T = unknown>(
  endpoint: string,
  options: RequestOptions = {}
): Promise<T> {
  const {
    body,
    params,
    headers: customHeaders = {},
    baseUrl,
    background,
    timeoutMs = 15_000,
    retries,
    signal: callerSignal,
    ...fetchOptions
  } = options;

  const method = (fetchOptions.method || "GET").toUpperCase();
  const maxTransientRetries = typeof retries === "number" ? retries : 0;

  let attempt = 0;
  while (true) {
    const requestId = generateRequestId();
    const targetUrl = buildTargetUrl(endpoint, baseUrl, params);

    const headers = new Headers(customHeaders as HeadersInit);
    const multipart = typeof FormData !== "undefined" && body instanceof FormData;
    if (!multipart && !headers.has("Content-Type") && body !== undefined) {
      headers.set("Content-Type", "application/json");
    }
    if (!headers.has("Accept")) {
      headers.set("Accept", "application/json");
    }
    if (!headers.has("X-Request-Id")) {
      headers.set("X-Request-Id", requestId);
    }
    if (background && !headers.has("X-Background-Request")) {
      headers.set("X-Background-Request", "1");
    }

    const controller = new AbortController();
    let timedOut = false;
    const onCallerAbort = () => controller.abort();
    if (callerSignal) {
      if (callerSignal.aborted) {
        controller.abort();
      } else {
        callerSignal.addEventListener("abort", onCallerAbort, { once: true });
      }
    }
    const timerId =
      timeoutMs > 0
        ? setTimeout(() => {
            timedOut = true;
            controller.abort();
          }, timeoutMs)
        : null;

    let response: Response;
    try {
      response = await fetch(targetUrl, {
        ...fetchOptions,
        method,
        signal: controller.signal,
        credentials: fetchOptions.credentials ?? "include",
        cache: "no-store",
        headers,
        body: multipart ? body : body !== undefined ? JSON.stringify(body) : undefined,
      });
    } catch (error) {
      if (timerId !== null) clearTimeout(timerId);
      if (callerSignal) callerSignal.removeEventListener("abort", onCallerAbort);

      if (error instanceof ApiError) {
        throw error;
      }

      if (timedOut) {
        if (attempt < maxTransientRetries) {
          attempt += 1;
          await new Promise((resolve) => setTimeout(resolve, 150));
          continue;
        }
        throw new ApiTransportError(
          "REQUEST_TIMEOUT",
          errorMessage("REQUEST_TIMEOUT", resolveClientLocale()),
          requestId,
          error
        );
      }

      const isAbort =
        (error instanceof DOMException || error instanceof Error) &&
        error.name === "AbortError";
      if (isAbort || callerSignal?.aborted) {
        throw new ApiTransportError(
          "REQUEST_ABORTED",
          errorMessage("REQUEST_ABORTED", resolveClientLocale()),
          requestId,
          error
        );
      }

      if (attempt < maxTransientRetries) {
        attempt += 1;
        await new Promise((resolve) => setTimeout(resolve, 150));
        continue;
      }

      const offline = typeof navigator !== "undefined" && navigator.onLine === false;
      const transportCode: TransportErrorCode = offline
        ? "NETWORK_UNAVAILABLE"
        : "SERVER_UNREACHABLE";
      throw new ApiTransportError(
        transportCode,
        errorMessage(transportCode, resolveClientLocale()),
        requestId,
        error
      );
    }

    if (timerId !== null) clearTimeout(timerId);
    if (callerSignal) callerSignal.removeEventListener("abort", onCallerAbort);

    if (!response || typeof response.ok !== "boolean") {
      throw new ApiTransportError(
        "SERVER_UNREACHABLE",
        errorMessage("SERVER_UNREACHABLE", resolveClientLocale()),
        requestId,
        new Error("Missing response object")
      );
    }

    const responseRequestId = response.headers.get("x-request-id") || requestId;

    if (
      !response.ok &&
      (response.status === 502 || response.status === 504) &&
      attempt < maxTransientRetries
    ) {
      attempt += 1;
      await new Promise((resolve) => setTimeout(resolve, 150));
      continue;
    }

    // Read response body safely
    let responseData: unknown = null;
    const contentType = response.headers.get("content-type") || "";
    if (contentType.includes("application/json")) {
      try {
        responseData = await response.json();
      } catch (error) {
        if (response.ok) {
          throw new ApiError({
            statusCode: response.status,
            errorCode: "RESPONSE_PARSE_ERROR",
            message: errorMessage("RESPONSE_PARSE_ERROR", resolveClientLocale()),
            requestId: responseRequestId,
            raw: error,
          });
        }
        responseData = null;
      }
    } else {
      try {
        responseData = await response.text();
      } catch (error) {
        if (response.ok) {
          throw new ApiError({
            statusCode: response.status,
            errorCode: "RESPONSE_READ_ERROR",
            message: errorMessage("RESPONSE_READ_ERROR", resolveClientLocale()),
            requestId: responseRequestId,
            raw: error,
          });
        }
        responseData = null;
      }
    }

    if (!response.ok && response.status === 401) {
      const candidate = normalizeApiError(
        response.status,
        responseData,
        responseRequestId
      );
      if (
        candidate.errorCode === "SESSION_IDLE_TIMEOUT" ||
        candidate.errorCode === "SESSION_EXPIRED"
      ) {
        notifySessionExpired(candidate.errorCode);
        clearSession();
        throw candidate;
      }
      if (!isAuthEndpoint(endpoint)) {
        const refreshed = await refreshSession();
        if (refreshed) {
          return apiClient<T>(endpoint, { ...options, retries: 0 });
        }
        clearSession();
      }
      throw candidate;
    }

    if (!response.ok) {
      const normalized = normalizeApiError(
        response.status,
        responseData,
        responseRequestId
      );
      if (typeof window !== "undefined") {
        if (
          normalized.statusCode === 403 &&
          normalized.errorCode === "PROFILE_INCOMPLETE"
        ) {
          window.dispatchEvent(
            new CustomEvent("hd:profile-incomplete", {
              detail: { missingFields: normalized.missingFields ?? [] },
            })
          );
        } else if (
          normalized.statusCode === 503 &&
          (normalized.errorCode === "FEATURE_DISABLED" ||
            normalized.errorCode === "SERVICE_TEMPORARILY_DISABLED")
        ) {
          window.dispatchEvent(
            new CustomEvent("hd:feature-disabled", {
              detail: {
                feature: normalized.feature,
                errorCode: normalized.errorCode,
                requestId: normalized.requestId,
              },
            })
          );
        }
      }
      throw normalized;
    }

    return responseData as T;
  }
}

apiClient.get = <T>(endpoint: string, options?: RequestOptions) =>
  apiClient<T>(endpoint, { ...options, method: "GET" });

apiClient.post = <T>(endpoint: string, body?: unknown, options?: RequestOptions) =>
  apiClient<T>(endpoint, { ...options, method: "POST", body });

apiClient.put = <T>(endpoint: string, body?: unknown, options?: RequestOptions) =>
  apiClient<T>(endpoint, { ...options, method: "PUT", body });

apiClient.patch = <T>(endpoint: string, body?: unknown, options?: RequestOptions) =>
  apiClient<T>(endpoint, { ...options, method: "PATCH", body });

apiClient.delete = <T>(endpoint: string, options?: RequestOptions) =>
  apiClient<T>(endpoint, { ...options, method: "DELETE" });
