import 'package:flutter/widgets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

String consentScopeLabel(BuildContext context, String value) {
  final l10n = context.l10n;
  return switch (value.toLowerCase()) {
    'all' => l10n.mobileAllClinicalRecords,
    'demographics' => l10n.patientProfileTitle,
    'vitals' => l10n.mobileVitalSignsTelemetry,
    'labs' => l10n.mobileLaboratoryDiagnosticReports,
    'conditions' => l10n.mobileDiagnosesActiveConditions,
    'medications' => l10n.mobileMedications,
    'allergies' => l10n.mobileAllergiesIntolerances,
    'documents' => l10n.mobileClinicalAttachments,
    'mental_health' => l10n.mobileMentalHealthScreening,
    'ai_signals' => l10n.aiService,
    _ => l10n.unknownStatus,
  };
}

String consentPurposeLabel(BuildContext context, String value) {
  final l10n = context.l10n;
  return switch (value.toLowerCase()) {
    'treatment' => l10n.mobileMedicalTreatment,
    'care_coordination' => l10n.mobileCareTeamCoordination,
    'ai_recommendation' => l10n.mobileAiDiagnosticRecommendation,
    'emergency_access' => l10n.mobileEmergencyAccess,
    _ => l10n.unknownStatus,
  };
}

String consentGranteeLabel(BuildContext context, String value) {
  final l10n = context.l10n;
  return switch (value.toLowerCase()) {
    'organization' => l10n.mobileInstitutionFacility,
    'practitioner' => l10n.mobilePractitioner,
    _ => l10n.unknownStatus,
  };
}
