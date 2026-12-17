import { apiClient, unwrapEnvelope } from "@/lib/api-client";

export interface RevealIdentityResponse {
  identityType: "cnic" | "passport" | "foreign_national_id";
  issuingCountry: string | null;
  value: string;
}

export interface ProfileChangeRequestItem {
  id: string;
  role: string;
  field: string;
  status: "pending" | "approved" | "rejected" | "cancelled";
  reason: string;
  supportingDocumentId?: string | null;
  supportingCredentialId?: string | null;
  reviewedAt?: string | null;
  note?: string | null;
  createdAt: string;
}

export interface CreateProfileChangeRequestPayload {
  field: string;
  newValue: unknown;
  reason: string;
  supportingDocumentId?: string;
}

export type AppointmentPaymentStatusValue =
  "pending" | "paid" | "failed" | "cancelled" | "refund_pending" | "refunded" | null;

export const profileService = {
  async revealIdentity(currentPassword: string): Promise<RevealIdentityResponse> {
    return apiClient<RevealIdentityResponse>("/v1/me/identity/reveal", {
      method: "POST",
      body: { currentPassword },
    });
  },

  async listChangeRequests(): Promise<ProfileChangeRequestItem[]> {
    const raw = await apiClient("/v1/me/profile-change-requests");
    const unwrapped = unwrapEnvelope<ProfileChangeRequestItem[]>(raw);
    return Array.isArray(unwrapped) ? unwrapped : [];
  },

  async createChangeRequest(
    payload: CreateProfileChangeRequestPayload
  ): Promise<ProfileChangeRequestItem> {
    const raw = await apiClient.post("/v1/me/profile-change-requests", payload);
    return unwrapEnvelope<ProfileChangeRequestItem>(raw);
  },

  async cancelChangeRequest(id: string): Promise<{ id: string; status: string }> {
    const raw = await apiClient.patch(
      `/v1/me/profile-change-requests/${encodeURIComponent(id)}/cancel`
    );
    return unwrapEnvelope<{ id: string; status: string }>(raw);
  },

  async uploadPractitionerCredential(
    file: File,
    docType = "pmdc_license"
  ): Promise<{ id: string }> {
    const formData = new FormData();
    formData.append("file", file);
    formData.append("docType", docType);
    const raw = await apiClient.post("/v1/practitioners/me/credentials", formData);
    return unwrapEnvelope<{ id: string }>(raw);
  },

  async getAppointmentPaymentStatus(
    appointmentId: string
  ): Promise<{ status: AppointmentPaymentStatusValue }> {
    const raw = await apiClient(
      `/v1/payments/appointments/${encodeURIComponent(appointmentId)}/status`
    );
    return unwrapEnvelope<{ status: AppointmentPaymentStatusValue }>(raw);
  },

  async markAppointmentPaidAtClinic(
    appointmentId: string
  ): Promise<{ status: AppointmentPaymentStatusValue }> {
    const raw = await apiClient.post(
      `/v1/payments/appointments/${encodeURIComponent(appointmentId)}/paid-at-clinic`
    );
    return unwrapEnvelope<{ status: AppointmentPaymentStatusValue }>(raw);
  },
};
