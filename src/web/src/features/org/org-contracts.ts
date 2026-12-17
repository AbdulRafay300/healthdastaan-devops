export interface ApiClient {
  id: string;
  organizationId?: string;
  name: string;
  clientId: string;
  clientSecret?: string;
  warning?: string;
  status: "active" | "revoked" | string;
  createdAt?: string;
  revokedAt?: string | null;
  lastUsedAt?: string | null;
  scopes: string[];
}

export interface Organization {
  id: string;
  name: string;
  typeCode?: string;
  status: string;
  contactEmail?: string;
  contactPhone?: string;
  registrationNumber?: string;
  address?: string;
  createdAt?: string;
  _count?: { members?: number; apiClients?: number };
}

export interface OrganizationDetail extends Organization {
  members?: Array<{
    id: string;
    staffRole: string;
    status: string;
    user?: { id: string; email?: string; role?: string };
  }>;
  apiClients?: ApiClient[];
}
