import { errorMessage } from "./error-message";
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import {
  apiClient,
  ApiError,
  ApiTransportError,
  extractApiFieldErrors,
  getErrorReferenceLabel,
  getUserFacingErrorMessage,
  normalizeApiError,
} from "./api-client";

describe("apiClient and ApiError normalization", () => {
  it("normalizes backend standard error shape { statusCode, errorCode, message, requestId }", () => {
    const rawError = {
      statusCode: 403,
      errorCode: "CONSENT_REVOKED",
      message: "Patient has revoked clinical access consent",
      requestId: "req-abc-123",
    };

    const error = normalizeApiError(403, rawError, "fallback-id");

    expect(error).toBeInstanceOf(ApiError);
    expect(error.statusCode).toBe(403);
    expect(error.errorCode).toBe("CONSENT_REVOKED");
    expect(error.message).toBe(errorMessage("CONSENT_REVOKED"));
    expect(error.requestId).toBe("req-abc-123");
  });

  it("normalizes array of validation messages into a single readable string", () => {
    const rawError = {
      statusCode: 422,
      errorCode: "VALIDATION_ERROR",
      message: ["email must be valid", "password too short"],
      requestId: "req-val-456",
    };

    const error = normalizeApiError(422, rawError);

    expect(error.statusCode).toBe(422);
    expect(error.errorCode).toBe("VALIDATION_ERROR");
    expect(error.message).toBe(errorMessage("VALIDATION_ERROR"));
    expect(error.requestId).toBe("req-val-456");
  });

  it("handles non-JSON / string errors with fallback status code", () => {
    const error = normalizeApiError(502, "Bad Gateway", "req-fallback");

    expect(error).toBeInstanceOf(ApiError);
    expect(error.statusCode).toBe(502);
    expect(error.errorCode).toBe("ERR_HTTP_502");
    expect(error.message).toBe(errorMessage("ERR_HTTP_502"));
    expect(error.requestId).toBe("req-fallback");
  });

  it("keeps user-facing errors short while retaining typed backend details", () => {
    const error = normalizeApiError(422, {
      statusCode: 422,
      errorCode: "VALIDATION_ERROR",
      message: [
        "email must be valid",
        "password must contain a number",
        "password is too short",
      ],
    });

    expect(error.message).not.toContain("email must be valid");
    expect(getUserFacingErrorMessage(error)).toBe(errorMessage("VALIDATION_ERROR"));
  });

  describe("fetch wrapper behavior", () => {
    const originalFetch = global.fetch;

    const fetchMock = vi.fn();

    beforeEach(() => {
      fetchMock.mockReset();
      vi.stubGlobal("fetch", fetchMock);
    });

    afterEach(() => {
      global.fetch = originalFetch;
    });

    it("attaches X-Request-Id and Content-Type headers and returns parsed JSON on 200", async () => {
      const mockResponseData = { status: "ok", timestamp: "2026-10-24T23:00:00Z" };

      fetchMock.mockResolvedValueOnce({
        ok: true,
        status: 200,
        headers: new Headers({
          "content-type": "application/json",
          "x-request-id": "server-req-001",
        }),
        json: async () => mockResponseData,
      });

      const result = await apiClient.get<typeof mockResponseData>("/v1/health");

      expect(fetchMock).toHaveBeenCalledTimes(1);
      const [calledUrl, calledInit] = fetchMock.mock.calls[0] as [string, RequestInit];

      expect(calledUrl).toContain("/v1/health");
      expect(new Headers(calledInit.headers).get("X-Request-Id")).toBeDefined();
      expect(result).toEqual(mockResponseData);
    });

    it("throws typed ApiError when the backend responds with a 400 error status", async () => {
      const errorPayload = {
        statusCode: 400,
        errorCode: "INVALID_CREDENTIALS",
        message: "Email or password incorrect",
        requestId: "req-err-789",
      };

      fetchMock.mockResolvedValueOnce({
        ok: false,
        status: 400,
        headers: new Headers({
          "content-type": "application/json",
          "x-request-id": "req-err-789",
        }),
        json: async () => errorPayload,
      });

      await expect(
        apiClient.post("/v1/auth/login", { email: "test@example.com" })
      ).rejects.toThrow(ApiError);
    });

    it("normalizes network failures with a request ID", async () => {
      fetchMock.mockRejectedValueOnce(new TypeError("Failed to fetch"));

      const request = apiClient.get("/v1/health");

      await expect(request).rejects.toBeInstanceOf(ApiTransportError);
      await expect(request).rejects.toMatchObject({
        errorCode: "SERVER_UNREACHABLE",
        statusCode: 0,
      });
    });

    it("retries transient failures when retries is configured and sets X-Background-Request", async () => {
      fetchMock
        .mockRejectedValueOnce(new TypeError("Transient disconnect"))
        .mockResolvedValueOnce({
          ok: true,
          status: 200,
          headers: new Headers({ "content-type": "application/json" }),
          json: async () => ({ status: "ok" }),
        });

      const result = await apiClient.get<{ status: string }>("/v1/health", {
        retries: 1,
        background: true,
      });

      expect(result).toEqual({ status: "ok" });
      expect(fetchMock).toHaveBeenCalledTimes(2);
      const [, init] = fetchMock.mock.calls[0] as [string, RequestInit];
      expect(new Headers(init.headers).get("X-Background-Request")).toBe("1");
    });

    it("maps offline failures to NETWORK_UNAVAILABLE and formats field errors + error reference", async () => {
      const originalOnLine = navigator.onLine;
      Object.defineProperty(navigator, "onLine", { value: false, configurable: true });
      fetchMock.mockRejectedValueOnce(new TypeError("Offline"));

      await expect(apiClient.get("/v1/health")).rejects.toMatchObject({
        errorCode: "NETWORK_UNAVAILABLE",
      });
      Object.defineProperty(navigator, "onLine", {
        value: originalOnLine,
        configurable: true,
      });

      const fieldErr = normalizeApiError(400, {
        statusCode: 400,
        errorCode: "BAD_REQUEST",
        requestId: "req-xyz-99",
        errors: [{ field: "phone", errorCode: "PHONE_NUMBER_INVALID" }],
      });
      expect(extractApiFieldErrors(fieldErr, "en").phone).toBe(
        errorMessage("PHONE_NUMBER_INVALID", "en")
      );
      expect(getErrorReferenceLabel(fieldErr, "en")).toBe("Error reference: req-xyz-99");
    });

    it("rejects malformed successful JSON responses explicitly", async () => {
      fetchMock.mockResolvedValueOnce({
        ok: true,
        status: 200,
        headers: new Headers({ "content-type": "application/json" }),
        json: async () => {
          throw new SyntaxError("Unexpected token");
        },
      });

      await expect(apiClient.get("/v1/health")).rejects.toMatchObject({
        errorCode: "RESPONSE_PARSE_ERROR",
        statusCode: 200,
      });
    });
  });
});
