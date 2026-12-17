import { UserRole } from "@/types";

export interface ProfileStatusSummary {
  status: "complete" | "incomplete" | "pending_review";
  missingFields: string[];
}

export interface DecodedTokenPayload {
  sub?: string;
  email?: string;
  roles?: string[];
  role?: string;
  practitioner?: {
    id?: string;
    verified?: boolean;
    verificationStatus?: string;
  } | null;
  organizations?: Array<{ id?: string; role?: string; status?: string }>;
  profile?: ProfileStatusSummary;
  profilesByRole?: Record<string, ProfileStatusSummary>;
  unverifiedChannels?: string[];
  exp?: number;
  iat?: number;
  [key: string]: unknown;
}

export interface TokenVerificationResult {
  isValid: boolean;
  isExpired: boolean;
  userId?: string;
  email?: string;
  verifiedRoles: UserRole[];
  practitionerStatus?: string;
  doctorProfileStatus?: ProfileStatusSummary["status"];
  orgProfileStatus?: ProfileStatusSummary["status"];
  missingFields?: string[];
  unverifiedChannels?: string[];
}

function decodeBase64Url(base64Url: string): string {
  let base64 = base64Url.replace(/-/g, "+").replace(/_/g, "/");
  while (base64.length % 4) {
    base64 += "=";
  }
  if (typeof atob === "function") {
    return atob(base64);
  }
  return Buffer.from(base64, "base64").toString("utf-8");
}

function base64UrlToUint8Array(base64Url: string): Uint8Array<ArrayBuffer> {
  const binary = decodeBase64Url(base64Url);
  const buffer = new ArrayBuffer(binary.length);
  const bytes = new Uint8Array(buffer);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes;
}

/**
 * Parses the payload segment of a JWT token without trusting its signature.
 * Never use for authorization alone; always verify signature or backend session.
 */
export function parseJwtPayload(
  token: string | null | undefined
): DecodedTokenPayload | null {
  if (!token || typeof token !== "string") return null;
  const parts = token.split(".");
  if (parts.length !== 3 || !parts[0] || !parts[1] || !parts[2]) return null;

  try {
    const jsonStr = decodeBase64Url(parts[1]);
    return JSON.parse(jsonStr) as DecodedTokenPayload;
  } catch {
    return null;
  }
}

/**
 * Verifies an HS256 JWT cryptographic signature via Web Crypto API.
 * Compatible with Next.js Edge Runtime, Node.js >=20, and modern browsers.
 */
export async function verifyJwtSignatureHs256(
  token: string,
  secret: string
): Promise<boolean> {
  const parts = token.split(".");
  if (parts.length !== 3 || !parts[0] || !parts[1] || !parts[2] || !secret) {
    return false;
  }

  try {
    const headerJson = JSON.parse(decodeBase64Url(parts[0])) as { alg?: string };
    if (headerJson.alg !== "HS256") {
      return false;
    }

    const subtle = globalThis.crypto?.subtle;
    if (!subtle) {
      return false;
    }

    const encoder = new TextEncoder();
    const key = await subtle.importKey(
      "raw",
      encoder.encode(secret),
      { name: "HMAC", hash: "SHA-256" },
      false,
      ["verify"]
    );

    const signingInput = encoder.encode(`${parts[0]}.${parts[1]}`);
    const signatureBytes = base64UrlToUint8Array(parts[2]);
    return await subtle.verify("HMAC", key, signatureBytes, signingInput);
  } catch {
    return false;
  }
}

/**
 * Extracts authorized HealthDastaan web portal roles ('doctor' | 'org')
 * strictly from backend-verified claims and approval states.
 */
export function resolveRolesFromPayload(payload: DecodedTokenPayload): UserRole[] {
  const rawRoles: string[] = [];

  if (Array.isArray(payload.roles)) {
    rawRoles.push(...payload.roles.map((r) => String(r).toLowerCase()));
  }
  if (typeof payload.role === "string") {
    rawRoles.push(payload.role.toLowerCase());
  }

  const verified: UserRole[] = [];
  const set = new Set(rawRoles);

  // Doctor authorization: requires 'practitioner' or 'doctor' role AND, when present, approved practitioner profile
  const practitionerProfileValid =
    !payload.practitioner || payload.practitioner.verificationStatus === "approved";

  if ((set.has("practitioner") || set.has("doctor")) && practitionerProfileValid) {
    verified.push("doctor");
  }

  // Organization authorization: when organizations[] is present, require at least one verified org;
  // otherwise fall back to backend-issued org role claim.
  const hasOrgsArray =
    Array.isArray(payload.organizations) && payload.organizations.length > 0;
  const hasVerifiedOrg =
    hasOrgsArray && payload.organizations!.some((org) => org?.status === "verified");
  const hasOrgRole = hasOrgsArray
    ? hasVerifiedOrg
    : set.has("org_admin") ||
      set.has("org_owner") ||
      set.has("org_staff") ||
      set.has("organization");

  if (hasOrgRole) {
    verified.push("org");
  }

  return verified;
}

/**
 * Synchronous structural & expiration parser for non-privileged client UI hints.
 * Server guards must use verifyAccessTokenCrypto / verifyServerAccessToken.
 */
export function verifyAccessToken(
  token: string | null | undefined
): TokenVerificationResult {
  const payload = parseJwtPayload(token);
  if (!payload) {
    return {
      isValid: false,
      isExpired: false,
      verifiedRoles: [],
    };
  }

  if (typeof payload.exp === "number") {
    const nowInSeconds = Math.floor(Date.now() / 1000);
    if (payload.exp < nowInSeconds) {
      return {
        isValid: false,
        isExpired: true,
        userId: payload.sub,
        email: payload.email,
        verifiedRoles: [],
      };
    }
  }

  return {
    isValid: true,
    isExpired: false,
    userId: payload.sub,
    email: payload.email,
    verifiedRoles: resolveRolesFromPayload(payload),
  };
}

/**
 * Cryptographic HS256 signature & expiration verification.
 */
export async function verifyAccessTokenCrypto(
  token: string | null | undefined,
  secret?: string
): Promise<TokenVerificationResult> {
  const structural = verifyAccessToken(token);
  if (!structural.isValid || structural.isExpired || !token) {
    return structural;
  }

  const hmacSecret = secret || process.env.JWT_ACCESS_SECRET;
  if (!hmacSecret) {
    return {
      isValid: false,
      isExpired: false,
      verifiedRoles: [],
    };
  }

  const sigValid = await verifyJwtSignatureHs256(token, hmacSecret);
  if (!sigValid) {
    return {
      isValid: false,
      isExpired: false,
      verifiedRoles: [],
    };
  }

  return structural;
}

/**
 * Authoritative server-side verifier used by Next.js middleware & layout guards.
 * Enforces cryptographic JWT signature (when JWT_ACCESS_SECRET is set) AND
 * validates live session + admin approval state against Backend GET /v1/auth/me.
 */
export async function verifyServerAccessToken(
  token: string | null | undefined
): Promise<TokenVerificationResult> {
  const structural = verifyAccessToken(token);
  if (!structural.isValid || structural.isExpired || !token) {
    return structural;
  }

  const secret = process.env.JWT_ACCESS_SECRET;
  if (secret) {
    const cryptoResult = await verifyAccessTokenCrypto(token, secret);
    if (!cryptoResult.isValid) {
      return cryptoResult;
    }
  }

  // Under unit tests without a running backend, rely on verified cryptographic HMAC check
  if (process.env.VITEST) {
    return secret ? structural : { isValid: false, isExpired: false, verifiedRoles: [] };
  }

  const rawBackendUrl =
    process.env.INTERNAL_API_BASE_URL ||
    process.env.NEXT_PUBLIC_API_BASE_URL ||
    "http://127.0.0.1:3000";
  const baseUrl = rawBackendUrl.replace(/\/+$/, "").replace(/\/v1$/, "");

  try {
    const res = await fetch(`${baseUrl}/v1/auth/me`, {
      method: "GET",
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: "application/json",
      },
      cache: "no-store",
    });

    if (!res.ok) {
      return {
        isValid: false,
        isExpired: res.status === 401 && structural.isExpired,
        verifiedRoles: [],
      };
    }

    const me = (await res.json()) as DecodedTokenPayload;
    const verifiedRoles = resolveRolesFromPayload(me);
    const doctorProfile =
      me.profilesByRole?.practitioner ??
      (me.role === "practitioner" ? me.profile : undefined);
    const orgProfile =
      me.profilesByRole?.org_staff ?? (me.role === "org_staff" ? me.profile : undefined);
    const activeProfile = me.profile ?? doctorProfile ?? orgProfile;

    return {
      isValid: true,
      isExpired: false,
      userId: (me.id as string) || structural.userId,
      email: me.email || structural.email,
      verifiedRoles,
      practitionerStatus: me.practitioner?.verificationStatus,
      doctorProfileStatus: doctorProfile?.status,
      orgProfileStatus: orgProfile?.status,
      missingFields: activeProfile?.missingFields,
      unverifiedChannels: Array.isArray(me.unverifiedChannels)
        ? me.unverifiedChannels
        : undefined,
    };
  } catch {
    return {
      isValid: false,
      isExpired: false,
      verifiedRoles: [],
    };
  }
}

export function isAuthorizedForPortalRole(
  token: string | null | undefined,
  requiredRole: UserRole
): boolean {
  const result = verifyAccessToken(token);
  if (!result.isValid || result.isExpired) return false;
  return result.verifiedRoles.includes(requiredRole);
}
