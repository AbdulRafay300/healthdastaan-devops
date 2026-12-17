/**
 * Doctor feature module stub
 * Real clinician queries will connect to NestJS /v1/doctor endpoints
 */
export interface DoctorPatientSummary {
  patientId: string;
  name: string;
  consentGranted: boolean;
  lastAssessmentDate?: string;
}
export { doctorService } from "./doctor-service";
export type { ClinicalRecord, PractitionerProfile } from "./doctor-service";
