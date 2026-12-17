/**
 * HealthDastaan Type Definitions
 */

export type UserRole = "doctor" | "org";

export interface UserSession {
  id: string;
  email: string;
  name: string;
  role: UserRole;
  organizationId?: string;
  roles?: string[];
  availableRoles?: UserRole[];
}

/**
 * Standard error shape returned by HealthDastaan NestJS Backend
 */
export interface BackendErrorPayload {
  statusCode: number;
  errorCode: string;
  message: string | string[];
  requestId?: string;
  timestamp?: string;
  path?: string;
}

export type SupportedLocale = "en" | "ur";

export interface NavItem {
  titleKey: string;
  href: string;
  icon?: string;
  badge?: string;
}
