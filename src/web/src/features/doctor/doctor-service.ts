import {
  apiClient,
  unwrapEnvelope,
  unwrapPaginatedEnvelope,
  type PaginatedResult,
} from "@/lib/api-client";
import type { AuthUserDto } from "@/features/auth/auth-contracts";

export type PractitionerProfile = AuthUserDto;

export interface ClinicalRecord {
  id: string;
  resourceType?: string;
  status?: string;
  createdAt?: string;
  patientId?: string;
  [key: string]: unknown;
}

export interface PractitionerDetails {
  id: string;
  userId?: string;
  givenName?: string | null;
  familyName?: string | null;
  registrationNumber?: string | null;
  registrationAuthority?: string | null;
  category?: string | null;
  verificationStatus?: string;
  bio?: string | null;
  qualification?: string | null;
  practiceAddress?: string | null;
  languages?: string[];
  serviceMode?: "online" | "in_person" | "both" | string | null;
  feeAmount?: number | string | null;
  feeNightAmount?: number | string | null;
  feeCurrency?: string | null;
  roles?: Array<{
    id?: string;
    isActive?: boolean;
    serviceMode?: string | null;
    feeAmount?: number | string | null;
    feeNightAmount?: number | string | null;
    feeCurrency?: string | null;
    organization?: {
      id?: string;
      name?: string;
      address?: string | null;
      status?: string;
    } | null;
  }>;
}

export interface UpdatePractitionerPayload {
  bio?: string;
  qualification?: string;
  practiceAddress?: string;
  languages?: string[];
  serviceMode?: "online" | "in_person" | "both";
  feeAmount?: number;
  feeNightAmount?: number;
  feeCurrency?: string;
}

export interface DoctorSlotItem {
  id: string;
  organizationId: string;
  organizationName?: string | null;
  organizationCity?: string | null;
  practitionerRoleId: string;
  startTime: string;
  endTime: string;
  slotType: "online" | "in_person" | string;
  meetingLink?: string | null;
  isBooked: boolean;
  feeAmount?: number | null;
  feeCurrency?: string | null;
  feeBand?: "day" | "night" | string | null;
  createdAt?: string;
}

export interface CreateDoctorSlotItem {
  startTime: string;
  endTime: string;
  slotType?: "online" | "in_person";
  meetingLink?: string;
  organizationId?: string;
}

export interface DoctorAppointmentItem {
  id: string;
  organizationId: string;
  organizationName?: string | null;
  organizationCity?: string | null;
  patientId: string;
  patient?: {
    id: string;
    givenName?: string | null;
    familyName?: string | null;
    gender?: string | null;
  } | null;
  practitionerRoleId: string;
  slotId?: string | null;
  status: string;
  appointmentType: "online" | "in_person" | string;
  reason?: string | null;
  startTime: string;
  endTime: string;
  meetingLink?: string | null;
  feeAmount?: number | null;
  feeCurrency?: string | null;
  feeBand?: "day" | "night" | string | null;
  paymentMethod?: "online_test" | "pay_at_clinic" | string | null;
  paymentStatus?:
    | "pending"
    | "paid"
    | "failed"
    | "cancelled"
    | "refund_pending"
    | "refunded"
    | string
    | null;
  paymentHoldUntil?: string | null;
  cancelledByUserId?: string | null;
  cancelReason?: string | null;
  cancelledAt?: string | null;
  completedAt?: string | null;
  encounterId?: string | null;
  createdAt?: string;
  updatedAt?: string;
}

export interface SharedPatientItem {
  patientId: string;
  patientReference: string;
  givenName?: string | null;
  familyName?: string | null;
  age?: number | null;
  gender?: string | null;
  dataTypes: string[];
  accessTypes: Array<"read" | "write" | string>;
  purposes: string[];
  expiresAt: string;
}

export interface SharedPatientSummary {
  patientId: string;
  allergies: Array<{
    id: string;
    substanceCode?: string;
    substanceDisplay?: string;
    category?: string;
    type?: string;
    criticality?: string;
    severity?: string;
    reaction?: string;
    clinicalStatus?: string;
  }>;
  activeConditions: Array<{
    id: string;
    code?: string;
    codeDisplay?: string;
    clinicalStatus?: string;
    onsetDate?: string;
  }>;
  currentMedications: {
    statements: Array<{
      id: string;
      code?: string;
      codeDisplay?: string;
      dosageText?: string;
      status?: string;
    }>;
    prescriptions: Array<{
      id: string;
      code?: string;
      codeDisplay?: string;
      dosageInstruction?: string;
      status?: string;
    }>;
  };
  latestVitals: Array<{
    id: string;
    category?: string;
    code?: string;
    codeDisplay?: string;
    valueNumeric?: number | null;
    valueString?: string | null;
    unit?: string | null;
    effectiveTime?: string;
    components?: Array<{
      code?: string;
      codeDisplay?: string;
      valueNumeric?: number | null;
      valueString?: string | null;
      unit?: string | null;
    }>;
  }>;
}

export interface SharedObservationPayload {
  category: string;
  code: string;
  codeSystem?: string;
  codeDisplay?: string;
  valueNumeric?: number;
  valueString?: string;
  unit?: string;
  unitCode?: string;
  status?: string;
  effectiveTime?: string;
}

export interface SharedConditionPayload {
  code: string;
  codeSystem?: string;
  codeDisplay?: string;
  clinicalStatus?: string;
  onsetDate?: string;
}

export interface ReceivedConsentPatient {
  id: string;
  givenName?: string | null;
  familyName?: string | null;
  gender?: string | null;
  dob?: string | null;
}

export interface ReceivedConsentItem {
  id: string;
  patientId: string;
  granteeType: string;
  granteeId: string;
  dataType: string;
  accessType?: string;
  purpose: string;
  status: string;
  periodStart: string;
  periodEnd: string;
  grantedAt?: string;
  patient?: ReceivedConsentPatient | null;
}

export interface SharedDocumentItem {
  id: string;
  patientId?: string;
  docType: string;
  status: string;
  fileName: string;
  contentType: string;
  sizeBytes?: number | null;
  description?: string | null;
  checksumSha256?: string | null;
  uploadedAt?: string | null;
  downloadUrl?: string;
}

export interface FhirBundleEntry {
  fullUrl?: string;
  resource?: {
    resourceType?: string;
    id?: string;
    status?: string;
    code?: {
      text?: string;
      coding?: Array<{ code?: string; display?: string; system?: string }>;
    };
    category?: Array<{
      text?: string;
      coding?: Array<{ code?: string; display?: string }>;
    }>;
    effectiveDateTime?: string;
    recordedDate?: string;
    period?: { start?: string; end?: string };
    valueQuantity?: { value?: number; unit?: string };
    valueString?: string;
    description?: string;
    type?: { text?: string; coding?: Array<{ code?: string; display?: string }> };
    [key: string]: unknown;
  };
}

export interface FhirBundleResponse {
  resourceType: "Bundle";
  type?: string;
  total?: number;
  entry?: FhirBundleEntry[];
}

export const doctorService = {
  getProfile: () => apiClient<AuthUserDto>("/api/auth/me"),

  getPractitionerProfile: async (): Promise<PractitionerDetails> => {
    const raw = await apiClient("/v1/practitioners/me");
    return unwrapEnvelope<PractitionerDetails>(raw);
  },

  updatePractitionerProfile: async (
    payload: UpdatePractitionerPayload
  ): Promise<PractitionerDetails> => {
    const raw = await apiClient.patch("/v1/practitioners/me", payload);
    return unwrapEnvelope<PractitionerDetails>(raw);
  },

  getSharedPatients: async (): Promise<SharedPatientItem[]> => {
    const raw = await apiClient("/v1/shared/patients");
    const unwrapped = unwrapEnvelope<SharedPatientItem[]>(raw);
    return Array.isArray(unwrapped) ? unwrapped : [];
  },

  getSharedPatientSummary: async (patientId: string): Promise<SharedPatientSummary> => {
    const raw = await apiClient(
      `/v1/shared/patients/${encodeURIComponent(patientId)}/summary`
    );
    return unwrapEnvelope<SharedPatientSummary>(raw);
  },

  getSharedPatientDocuments: async (patientId: string): Promise<SharedDocumentItem[]> => {
    const raw = await apiClient(
      `/v1/shared/patients/${encodeURIComponent(patientId)}/documents`
    );
    const unwrapped = unwrapEnvelope<SharedDocumentItem[]>(raw);
    return Array.isArray(unwrapped) ? unwrapped : [];
  },

  getSharedDocumentProxyUrl: (
    patientId: string,
    documentId: string,
    disposition: "inline" | "attachment" = "inline"
  ) =>
    `/api/proxy/v1/shared/patients/${encodeURIComponent(patientId)}/documents/${encodeURIComponent(documentId)}/download?disposition=${disposition}`,

  createSharedObservation: async (
    patientId: string,
    payload: SharedObservationPayload
  ) => {
    const raw = await apiClient.post(
      `/v1/shared/patients/${encodeURIComponent(patientId)}/observations`,
      payload
    );
    return unwrapEnvelope<{ id: string; status: string }>(raw);
  },

  createSharedCondition: async (patientId: string, payload: SharedConditionPayload) => {
    const raw = await apiClient.post(
      `/v1/shared/patients/${encodeURIComponent(patientId)}/conditions`,
      payload
    );
    return unwrapEnvelope<{ id: string; status: string }>(raw);
  },

  getReceivedConsents: async (params?: {
    status?: string;
    dataType?: string;
    organizationId?: string;
    page?: number;
    limit?: number;
  }): Promise<PaginatedResult<ReceivedConsentItem>> => {
    const raw = await apiClient("/v1/consents/received", { params });
    return unwrapPaginatedEnvelope<ReceivedConsentItem>(raw);
  },

  getPatientFhirBundle: (patientId: string) =>
    apiClient<FhirBundleResponse>(
      `/v1/fhir/patients/${encodeURIComponent(patientId)}/$everything`
    ),

  getMySlots: async (params?: {
    from?: string;
    to?: string;
    page?: number;
    limit?: number;
  }): Promise<PaginatedResult<DoctorSlotItem>> => {
    const raw = await apiClient("/v1/practitioners/me/slots", { params });
    return unwrapPaginatedEnvelope<DoctorSlotItem>(raw);
  },

  createMySlots: async (slots: CreateDoctorSlotItem[]): Promise<DoctorSlotItem[]> => {
    const payload = slots.length === 1 ? slots[0] : { slots };
    const raw = await apiClient.post("/v1/practitioners/me/slots", payload);
    const unwrapped = unwrapEnvelope<DoctorSlotItem[] | { items?: DoctorSlotItem[] }>(
      raw
    );
    if (Array.isArray(unwrapped)) return unwrapped;
    return Array.isArray(unwrapped?.items) ? unwrapped.items : [];
  },

  deleteMySlot: async (slotId: string): Promise<{ deleted: boolean; id: string }> => {
    const raw = await apiClient.delete(
      `/v1/practitioners/me/slots/${encodeURIComponent(slotId)}`
    );
    return unwrapEnvelope<{ deleted: boolean; id: string }>(raw);
  },

  getMyAppointments: async (params?: {
    from?: string;
    to?: string;
    status?: string;
    page?: number;
    limit?: number;
  }): Promise<PaginatedResult<DoctorAppointmentItem>> => {
    const raw = await apiClient("/v1/practitioners/me/appointments", { params });
    return unwrapPaginatedEnvelope<DoctorAppointmentItem>(raw);
  },

  cancelAppointment: async (
    appointmentId: string,
    reason: string
  ): Promise<DoctorAppointmentItem> => {
    const raw = await apiClient.post(
      `/v1/appointments/${encodeURIComponent(appointmentId)}/cancel`,
      { reason: reason.trim() }
    );
    return unwrapEnvelope<DoctorAppointmentItem>(raw);
  },

  completeAppointment: async (
    appointmentId: string,
    notes?: string
  ): Promise<DoctorAppointmentItem> => {
    const trimmed = notes?.trim();
    const raw = await apiClient.post(
      `/v1/appointments/${encodeURIComponent(appointmentId)}/complete`,
      trimmed ? { notes: trimmed } : {}
    );
    return unwrapEnvelope<DoctorAppointmentItem>(raw);
  },
};
