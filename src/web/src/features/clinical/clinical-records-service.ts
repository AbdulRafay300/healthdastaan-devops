import { apiClient, unwrapEnvelope, unwrapPaginatedEnvelope } from "@/lib/api-client";

export type SupportedRecordType =
  "observation" | "condition" | "allergy" | "medication_statement" | "document_reference";

export interface RecordVersionHistoryItem {
  id: string;
  patientId?: string;
  recordType: SupportedRecordType | string;
  recordId: string;
  version: number;
  changeStatus: "edited" | "amended" | "entered-in-error" | string;
  reason?: string | null;
  snapshot?: Record<string, unknown> | null;
  actorUserId?: string | null;
  correctionRequestId?: string | null;
  createdAt: string;
}

export interface CorrectionRequestItem {
  id: string;
  patientId: string;
  recordType: SupportedRecordType;
  recordId: string;
  authorUserId?: string | null;
  requestedByUserId?: string;
  reason: string;
  status: "pending" | "approved" | "rejected";
  reviewNote?: string | null;
  reviewedByUserId?: string | null;
  reviewedAt?: string | null;
  createdAt: string;
  updatedAt?: string;
}

export interface CreateEncounterPayload {
  organizationId?: string;
  status:
    | "planned"
    | "arrived"
    | "triaged"
    | "in_progress"
    | "onleave"
    | "finished"
    | "cancelled";
  encounterClass?: "ambulatory" | "emergency" | "inpatient" | "virtual";
  reason?: string;
  periodStart: string;
  periodEnd?: string;
}

export interface AmendEncounterPayload {
  status?: string;
  encounterClass?: string;
  reason?: string;
  periodStart?: string;
  periodEnd?: string;
}

export interface CreateMedicationRequestPayload {
  organizationId?: string;
  code: string;
  codeDisplay: string;
  dosageText?: string;
  status: "active" | "on_hold" | "cancelled" | "completed" | "stopped" | "draft";
  authoredOn?: string;
}

export interface AmendMedicationRequestPayload {
  status?: "active" | "on_hold" | "cancelled" | "completed" | "stopped" | "draft";
  dosageText?: string;
}

export const clinicalRecordsService = {
  async getRecordHistory(
    recordType: SupportedRecordType,
    recordId: string
  ): Promise<RecordVersionHistoryItem[]> {
    const raw = await apiClient(
      `/v1/phr/records/${encodeURIComponent(recordType)}/${encodeURIComponent(recordId)}/history`
    );
    return unwrapPaginatedEnvelope<RecordVersionHistoryItem>(raw).items;
  },

  async listCorrectionRequests(): Promise<CorrectionRequestItem[]> {
    const raw = await apiClient("/v1/phr/record-correction-requests");
    const unwrapped = unwrapEnvelope<CorrectionRequestItem[]>(raw);
    return Array.isArray(unwrapped) ? unwrapped : [];
  },

  async reviewCorrectionRequest(
    id: string,
    payload: {
      decision: "amend" | "decline";
      note: string;
      changes?: Record<string, unknown>;
    }
  ): Promise<{ id: string; status: string; reviewedAt?: string }> {
    const raw = await apiClient.patch(
      `/v1/phr/record-correction-requests/${encodeURIComponent(id)}`,
      payload
    );
    return unwrapEnvelope<{ id: string; status: string; reviewedAt?: string }>(raw);
  },

  async createEncounter(payload: CreateEncounterPayload): Promise<{ id: string }> {
    const raw = await apiClient.post("/v1/phr/encounters", payload);
    return unwrapEnvelope<{ id: string }>(raw);
  },

  async amendEncounter(
    id: string,
    payload: AmendEncounterPayload
  ): Promise<{ id: string; status?: string }> {
    const raw = await apiClient.patch(
      `/v1/phr/encounters/${encodeURIComponent(id)}`,
      payload
    );
    return unwrapEnvelope<{ id: string; status?: string }>(raw);
  },

  async createMedicationRequest(
    payload: CreateMedicationRequestPayload
  ): Promise<{ id: string }> {
    const raw = await apiClient.post("/v1/phr/medication-requests", payload);
    return unwrapEnvelope<{ id: string }>(raw);
  },

  async amendMedicationRequest(
    id: string,
    payload: AmendMedicationRequestPayload
  ): Promise<{ id: string; status?: string }> {
    const raw = await apiClient.patch(
      `/v1/phr/medication-requests/${encodeURIComponent(id)}`,
      payload
    );
    return unwrapEnvelope<{ id: string; status?: string }>(raw);
  },
};
