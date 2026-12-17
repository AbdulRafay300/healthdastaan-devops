import { apiClient } from "@/lib/api-client";
import type { ApiClient } from "./org-contracts";

export const orgService = {
  listApiClients: (organizationId?: string) =>
    apiClient<ApiClient[]>("/v1/organizations/me/api-clients", {
      params: organizationId ? { organizationId } : undefined,
    }),

  createApiClient: (data: { name: string; scopes: string[]; organizationId?: string }) =>
    apiClient<ApiClient>("/v1/organizations/me/api-clients", {
      method: "POST",
      body: data,
    }),

  revokeApiClient: (id: string) =>
    apiClient<{ id: string; status: string; message?: string }>(
      `/v1/organizations/me/api-clients/${encodeURIComponent(id)}`,
      {
        method: "DELETE",
      }
    ),
};
