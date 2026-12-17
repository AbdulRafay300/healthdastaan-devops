import 'package:flutter/widgets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';

String auditActionLabel(BuildContext context, String code) {
  final l10n = context.l10n;
  final action = code.toLowerCase();
  return switch (action) {
    'consent.grant' ||
    'consent_grant' ||
    'consent_granted' => l10n.auditConsentGranted,
    'consent.withdraw' ||
    'consent_withdraw' ||
    'consent_withdrawn' => l10n.auditConsentWithdrawn,
    'consent.check' || 'consent_check' => l10n.auditAccessChecked,
    'consent.expire' || 'consent_expired' => l10n.statusConsentStatusExpired,
    'phr_identifier_upgrade' => l10n.auditRecordUpdated,
    'phr.read' || 'phr_read' => l10n.auditRecordRead,
    'record_created_by_org' ||
    'phr_document_upload' ||
    'phr_identifier_add' => l10n.auditRecordCreated,
    _ when action.startsWith('phr_') && action.endsWith('_create') =>
      l10n.auditRecordCreated,
    _ when action.startsWith('phr_') && action.endsWith('_update') =>
      l10n.auditRecordUpdated,
    _ when action.startsWith('phr_') && action.endsWith('_delete') =>
      l10n.auditRecordDeleted,
    _ => l10n.auditOther,
  };
}

String auditResourceLabel(BuildContext context, String type) {
  final l10n = context.l10n;
  return switch (type.toLowerCase()) {
    'consent' || 'consents' => l10n.mobileConsentPolicyDetail,
    'observation' || 'observations' => l10n.mobileVitalsLabFindings,
    'patient' || 'patients' => l10n.homePatient,
    'patientidentifier' => l10n.auditResourceIdentifier,
    'patientcontact' => l10n.auditResourceContact,
    'condition' => l10n.conditionsTitle,
    'medicationrequest' || 'medicationstatement' => l10n.mobileMedications,
    'allergyintolerance' => l10n.mobileAllergies,
    'documentreference' => l10n.documentsTitle,
    'organization' || 'organizations' => l10n.auditActorOrganization,
    'practitioner' || 'practitioners' => l10n.mobilePractitioner,
    'user' || 'users' => l10n.auditActorUser,
    _ => l10n.auditOtherResource,
  };
}

String auditActorLabel(BuildContext context, AccessLogModel entry) {
  final l10n = context.l10n;
  final user = entry.actorUser;
  final person = (user?['fullName'] ?? user?['email'])?.toString().trim();
  final organization = entry.organization?['name']?.toString().trim();
  final role = switch (user?['role']?.toString().toLowerCase()) {
    'patient' => l10n.homePatient,
    'practitioner' || 'doctor' => l10n.mobilePractitioner,
    'admin' || 'system_admin' => l10n.mobileSystemAdministrator,
    'org' || 'organization' || 'org_staff' => l10n.auditActorOrganization,
    _ => null,
  };
  if (person != null && person.isNotEmpty) {
    return role == null ? person : l10n.auditActorWithRole(person, role);
  }
  if (organization != null && organization.isNotEmpty) return organization;
  if (role != null) return role;
  return switch (entry.actorType?.toLowerCase()) {
    'user' => l10n.auditActorUser,
    'org' || 'organization' => l10n.auditActorOrganization,
    'api_client' => l10n.auditActorApiClient,
    _ => l10n.auditActorService,
  };
}
