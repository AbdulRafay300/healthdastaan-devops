const UUID_PATTERN = "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}";

const FHIR_RESOURCE_TYPES =
  "(?:Patient|Observation|Condition|AllergyIntolerance|MedicationStatement|MedicationRequest|Encounter|DocumentReference)";

export interface AllowlistRule {
  methods: ReadonlyArray<"GET" | "POST" | "PUT" | "PATCH" | "DELETE">;
  pattern: RegExp;
  requiresAuth: boolean;
  application?: true;
}

/**
 * Strict server-side BFF proxy allowlist.
 * Every route and HTTP method must match an explicit contract entry from API_CATALOGUE.md.
 */
export const BFF_PROXY_ALLOWLIST: ReadonlyArray<AllowlistRule> = [
  // Auth, Contact Verification, Sessions & Role Switching
  { methods: ["GET"], pattern: /^\/v1\/auth\/me$/, requiresAuth: true },
  { methods: ["POST"], pattern: /^\/v1\/auth\/me\/verify\/start$/, requiresAuth: true },
  { methods: ["POST"], pattern: /^\/v1\/auth\/me\/verify\/confirm$/, requiresAuth: true },
  { methods: ["GET"], pattern: /^\/v1\/auth\/session$/, requiresAuth: true },
  { methods: ["GET"], pattern: /^\/v1\/auth\/sessions$/, requiresAuth: true },
  {
    methods: ["POST"],
    pattern: /^\/v1\/auth\/sessions\/sign-out-others$/,
    requiresAuth: true,
  },
  {
    methods: ["DELETE"],
    pattern: new RegExp(`^\\/v1\\/auth\\/sessions\\/${UUID_PATTERN}$`, "i"),
    requiresAuth: true,
  },
  { methods: ["POST"], pattern: /^\/v1\/auth\/switch-role$/, requiresAuth: true },
  {
    methods: ["POST"],
    pattern: /^\/v1\/auth\/register\/practitioner$/,
    requiresAuth: false,
  },
  { methods: ["POST"], pattern: /^\/v1\/auth\/verify-otp$/, requiresAuth: false },
  { methods: ["POST"], pattern: /^\/v1\/auth\/resend-otp$/, requiresAuth: false },
  { methods: ["POST"], pattern: /^\/v1\/auth\/forgot-password$/, requiresAuth: false },
  { methods: ["POST"], pattern: /^\/v1\/auth\/reset-password$/, requiresAuth: false },

  // Identity Reveal & Locked-Field Change Requests (CR-02-11, CR-02-13)
  { methods: ["POST"], pattern: /^\/v1\/me\/identity\/reveal$/, requiresAuth: true },
  {
    methods: ["GET", "POST"],
    pattern: /^\/v1\/me\/profile-change-requests$/,
    requiresAuth: true,
  },
  {
    methods: ["PATCH"],
    pattern: new RegExp(
      `^\\/v1\\/me\\/profile-change-requests\\/${UUID_PATTERN}\\/cancel$`,
      "i"
    ),
    requiresAuth: true,
  },

  // Reference Data & Public Features (CR-02-06, CR-02-10)
  {
    methods: ["GET"],
    pattern:
      /^\/v1\/reference\/(?:practitioner-categories|qualifications|specializations)$/,
    requiresAuth: false,
  },
  { methods: ["GET"], pattern: /^\/v1\/features$/, requiresAuth: false },

  // Practitioner profile (UC-03)
  { methods: ["GET", "PATCH"], pattern: /^\/v1\/practitioners\/me$/, requiresAuth: true },

  {
    methods: ["GET"],
    pattern: /^\/v1\/practitioners\/me\/application$/,
    requiresAuth: true,
    application: true,
  },
  {
    methods: ["POST"],
    pattern: /^\/v1\/practitioners\/me\/(?:credentials|application\/resubmit)$/,
    requiresAuth: true,
    application: true,
  },
  {
    methods: ["DELETE"],
    pattern: new RegExp("^/v1/practitioners/me/credentials/" + UUID_PATTERN + "$", "i"),
    requiresAuth: true,
    application: true,
  },

  // Organization onboarding & API clients (UC-M8)
  { methods: ["POST"], pattern: /^\/v1\/organizations\/register$/, requiresAuth: false },
  {
    methods: ["GET", "POST"],
    pattern: /^\/v1\/organizations\/me\/api-clients$/,
    requiresAuth: true,
  },
  {
    methods: ["DELETE"],
    pattern: new RegExp(
      `^\\/v1\\/organizations\\/me\\/api-clients\\/${UUID_PATTERN}$`,
      "i"
    ),
    requiresAuth: true,
  },

  // Consents received (UC-06 / UC-08)
  { methods: ["GET"], pattern: /^\/v1\/consents\/received$/, requiresAuth: true },

  // Doctor Availability Slots & Appointments (M7-1 / UC-13, UC-16, UC-17, UC-18)
  {
    methods: ["GET", "POST"],
    pattern: /^\/v1\/practitioners\/me\/slots$/,
    requiresAuth: true,
  },
  {
    methods: ["DELETE"],
    pattern: new RegExp(`^\\/v1\\/practitioners\\/me\\/slots\\/${UUID_PATTERN}$`, "i"),
    requiresAuth: true,
  },
  {
    methods: ["GET"],
    pattern: /^\/v1\/practitioners\/me\/appointments$/,
    requiresAuth: true,
  },
  {
    methods: ["POST"],
    pattern: new RegExp(
      `^\\/v1\\/appointments\\/${UUID_PATTERN}\\/(?:cancel|complete)$`,
      "i"
    ),
    requiresAuth: true,
  },

  // Shared Patient Clinical Access & Writeback (UC-08, UC-09)
  { methods: ["GET"], pattern: /^\/v1\/shared\/patients$/, requiresAuth: true },
  {
    methods: ["GET"],
    pattern: new RegExp(
      `^\\/v1\\/shared\\/patients\\/${UUID_PATTERN}\\/(?:summary|observations|conditions|allergies|medications|documents)$`,
      "i"
    ),
    requiresAuth: true,
  },
  {
    methods: ["GET"],
    pattern: new RegExp(
      `^\\/v1\\/shared\\/patients\\/${UUID_PATTERN}\\/documents\\/${UUID_PATTERN}\\/download$`,
      "i"
    ),
    requiresAuth: true,
  },
  {
    methods: ["POST"],
    pattern: new RegExp(
      `^\\/v1\\/shared\\/patients\\/${UUID_PATTERN}\\/(?:observations|conditions)$`,
      "i"
    ),
    requiresAuth: true,
  },

  // FHIR R4 Authorized Export (UC-08, UC-11)
  {
    methods: ["GET"],
    pattern: new RegExp(
      `^\\/v1\\/fhir\\/patients\\/${UUID_PATTERN}\\/\\$everything$`,
      "i"
    ),
    requiresAuth: true,
  },
  {
    methods: ["GET"],
    pattern: new RegExp(`^\\/v1\\/fhir\\/${FHIR_RESOURCE_TYPES}\\/${UUID_PATTERN}$`, "i"),
    requiresAuth: true,
  },

  // Appointment Payments (CR-02-07)
  {
    methods: ["GET"],
    pattern: new RegExp(
      `^\\/v1\\/payments\\/appointments\\/${UUID_PATTERN}\\/status$`,
      "i"
    ),
    requiresAuth: true,
  },
  {
    methods: ["POST"],
    pattern: new RegExp(
      `^\\/v1\\/payments\\/appointments\\/${UUID_PATTERN}\\/paid-at-clinic$`,
      "i"
    ),
    requiresAuth: true,
  },

  // Clinician-Authored Encounters, Prescriptions, History & Corrections (CR-02-10, CR-02-12)
  {
    methods: ["POST"],
    pattern: /^\/v1\/phr\/(?:encounters|medication-requests)$/,
    requiresAuth: true,
  },
  {
    methods: ["PATCH"],
    pattern: new RegExp(
      `^\\/v1\\/phr\\/(?:encounters|medication-requests)\\/${UUID_PATTERN}$`,
      "i"
    ),
    requiresAuth: true,
  },
  {
    methods: ["GET"],
    pattern: new RegExp(
      `^\\/v1\\/phr\\/records\\/(?:observation|condition|allergy|medication_statement|document_reference)\\/${UUID_PATTERN}\\/history$`,
      "i"
    ),
    requiresAuth: true,
  },
  {
    methods: ["GET"],
    pattern: /^\/v1\/phr\/record-correction-requests$/,
    requiresAuth: true,
  },
  {
    methods: ["PATCH"],
    pattern: new RegExp(
      `^\\/v1\\/phr\\/record-correction-requests\\/${UUID_PATTERN}$`,
      "i"
    ),
    requiresAuth: true,
  },

  // System Health
  { methods: ["GET"], pattern: /^\/v1\/health(?:\/ready)?$/, requiresAuth: false },
];

export function matchAllowlistedRoute(
  rawSegments: string[],
  method: string
):
  | { allowed: true; normalizedPath: string; requiresAuth: boolean; application?: true }
  | { allowed: false } {
  const upperMethod = method.toUpperCase() as AllowlistRule["methods"][number];

  for (const seg of rawSegments) {
    if (
      !seg ||
      seg === "." ||
      seg === ".." ||
      seg.includes("\\") ||
      seg.includes("..") ||
      seg.includes("://") ||
      seg.includes("\0")
    ) {
      return { allowed: false };
    }
  }

  const joined = `/${rawSegments.join("/")}`;
  const normalizedPath =
    joined.startsWith("/v1/") || joined === "/v1" ? joined : `/v1${joined}`;

  for (const rule of BFF_PROXY_ALLOWLIST) {
    if (rule.methods.includes(upperMethod) && rule.pattern.test(normalizedPath)) {
      return {
        allowed: true,
        normalizedPath,
        requiresAuth: rule.requiresAuth,
        ...(rule.application ? { application: rule.application } : {}),
      };
    }
  }

  return { allowed: false };
}
