/**
 * HealthDastaan Authentication & Governance API Contracts
 * Strictly aligned with Backend Architecture, OpenAPI Specs, and ADR-021 / temp.md
 */

export type PractitionerCategory =
  | "general_physician"
  | "psychiatrist"
  | "clinical_psychologist"
  | "counselling_psychologist"
  | "psychotherapist"
  | "counselor"
  | "psychiatric_nurse"
  | "psychiatric_social_worker"
  | "school_counselor"
  | "child_adolescent_specialist"
  | "couples_family_therapist"
  | "addiction_counselor"
  | "occupational_therapist"
  | "peer_support_worker";

export type FacilityType = "hospital" | "clinic" | "laboratory" | "other";

export type UserStatus = "active" | "pending_verification" | "suspended" | "blocked";

export type OrganizationStatus = "pending" | "verified" | "suspended" | "rejected";

export type OrganizationMemberRole = "owner" | "admin" | "staff";

export interface UserOrganizationMembership {
  id: string;
  name: string;
  typeCode?: FacilityType | string;
  role: OrganizationMemberRole | string;
  status: OrganizationStatus | string;
}

export interface PractitionerSummaryDto {
  id: string;
  verified: boolean;
  verificationStatus: "pending" | "approved" | "rejected" | string;
  registrationNumber?: string;
  registrationAuthority?: string | null;
  category?: string;
}

export interface ProfileStatusDto {
  status: "complete" | "incomplete" | "pending_review";
  missingFields: string[];
}

export type OtpChannel = "phone" | "email";

export interface AuthUserDto {
  id: string;
  roles: string[];
  role?: string;
  nationality_code?: string;
  email?: string;
  phone?: string;
  fullName?: string;
  givenName?: string;
  familyName?: string;
  identityNumberMasked?: string;
  status: UserStatus | string;
  practitioner?: PractitionerSummaryDto | null;
  organizations?: UserOrganizationMembership[];
  profile?: ProfileStatusDto;
  profilesByRole?: Record<string, ProfileStatusDto>;
  unverifiedChannels?: OtpChannel[];
}

export interface LoginRequestDto {
  identifier: string;
  password: string;
  portal?: "doctor" | "org";
  platform?: "web" | "android" | "ios";
  deviceToken?: string;
}

export interface LoginResponseDto {
  accessToken: string;
  refreshToken: string;
  user: AuthUserDto;
}

export interface PractitionerRegisterRequestDto {
  nationality_code: string;
  registrationCountry?: string;
  fullName?: string;
  givenName?: string;
  familyName?: string;
  email?: string;
  phone?: string;
  password: string;
  dateOfBirth?: string;
  nationalId?: string;
  nationalIdType?: "cnic" | "passport" | "foreign_national_id";
  gender?: "male" | "female" | "other" | "unknown";
  registrationNumber: string;
  registrationAuthority?: string;
  category: PractitionerCategory;
  categoryReferenceCode?: string;
  qualification?: string;
  qualificationCodes?: string[];
  specializationCodes?: string[];
  qualificationYear?: number;
  otherQualificationText?: string;
  bio?: string;
  acceptedTerms: boolean;
}

export interface PractitionerRegisterResponseDto {
  challengeId: string;
  retryAfterSeconds: number;
  userId: string;
  roles: string[];
  message: string;
  email?: string;
  phone?: string;
  unverifiedChannels?: OtpChannel[];
}

export interface OrganizationRegisterRequestDto {
  name: string;
  type_code: FacilityType;
  official_email: string;
  phone: string;
  address?: string;
  registration_number?: string;
  admin_full_name: string;
  admin_email: string;
  admin_phone?: string;
  admin_password: string;
  nationality_code: string;
}

export interface OrganizationRegisterResponseDto {
  challengeId: string;
  retryAfterSeconds: number;
  unverifiedChannels?: OtpChannel[];
}

export interface VerifyOtpRequestDto {
  challengeId: string;
  code: string;
  purpose: "verify_account" | "reset_password";
  channel?: OtpChannel;
}

export interface VerifyOtpResponseDto {
  application: boolean;
  organization: boolean;
  verified?: boolean;
  unverifiedChannels?: OtpChannel[];
  userId?: string;
}

export interface StartContactVerificationDto {
  channel: OtpChannel;
  newValue?: string;
}

export interface ConfirmContactVerificationDto {
  channel: OtpChannel;
  code: string;
}

export interface ContactVerificationResponseDto {
  message: string;
  unverifiedChannels: OtpChannel[];
}

export interface SessionStatusDto {
  remainingSeconds: number;
  idleRemainingSeconds: number | null;
  maxAgeRemainingSeconds: number | null;
}

export interface ActiveSessionInfoDto {
  id: string;
  device: string | null;
  createdAt: string;
  lastActiveAt: string;
  current: boolean;
}

export interface SessionRevocationDto {
  revokedCount: number;
}

export interface ForgotPasswordRequestDto {
  identifier: string;
}

export interface ForgotPasswordResponseDto {
  message: string;
  userId?: string;
}

export interface ResetPasswordRequestDto {
  userId?: string;
  identifier?: string;
  code: string;
  newPassword: string;
}

export interface ResetPasswordResponseDto {
  message: string;
}

export interface RefreshTokenRequestDto {
  refreshToken: string;
}

export interface RefreshTokenResponseDto {
  accessToken: string;
  refreshToken: string;
}

export interface LogoutRequestDto {
  refreshToken: string;
}

export interface LogoutResponseDto {
  message: string;
}
