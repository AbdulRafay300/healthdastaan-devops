/**
 * Organization feature module stub
 * Real clinic queries will connect to NestJS /v1/org endpoints
 */
export interface ClinicDepartmentSummary {
  departmentId: string;
  name: string;
  staffCount: number;
  fhirNodeActive: boolean;
}
export { orgService } from "./org-service";
export type { ApiClient, Organization, OrganizationDetail } from "./org-contracts";
