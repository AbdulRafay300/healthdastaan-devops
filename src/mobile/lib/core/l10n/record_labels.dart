import 'package:flutter/widgets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

String observationLabel(BuildContext context, String? code, String? display) {
  final l10n = context.l10n;
  return switch (code) {
    '8867-4' => l10n.recordHeartRate,
    '85354-9' => l10n.recordBloodPressure,
    '59408-5' => l10n.recordOxygenSaturation,
    '8310-5' => l10n.recordTemperature,
    '29463-7' => l10n.recordWeight,
    '8302-2' => l10n.recordHeight,
    '2339-0' => l10n.recordBloodGlucose,
    _ => recordDescriptor(context, display, code),
  };
}

String recordDescriptor(BuildContext context, String? display, String? code) {
  if (display != null && display.trim().isNotEmpty) return display;
  if (code != null && code.trim().isNotEmpty) return code;
  return context.l10n.recordUnknownDescriptor;
}

String documentLabel(BuildContext context, String type) {
  final l10n = context.l10n;
  return switch (type.toLowerCase()) {
    'lab_report' => l10n.mobileLabReport,
    'prescription' => l10n.mobilePrescriptionOrder,
    'imaging_report' => l10n.mobileImagingRadiology,
    'discharge_summary' => l10n.mobileDischargeSummary,
    'referral_letter' => l10n.mobileReferralLetter,
    'clinical_note' => l10n.mobileClinicalNote,
    'vaccination_card' => l10n.mobileVaccinationRecord,
    'insurance_card' => l10n.recordInsuranceCard,
    _ => l10n.mobileOtherClinicalRecord,
  };
}

String? genderLabel(BuildContext context, String? gender) {
  final l10n = context.l10n;
  return switch (gender?.toLowerCase()) {
    'male' => l10n.mobileMale,
    'female' => l10n.mobileFemale,
    'other' => l10n.mobileOther,
    'unknown' => l10n.statusUnknown,
    _ => null,
  };
}

String allergySeverityLabel(BuildContext context, String severity) {
  final l10n = context.l10n;
  return switch (severity.toLowerCase()) {
    'mild' => l10n.mobileMild,
    'moderate' => l10n.mobileModerate,
    'severe' => l10n.mobileSevere,
    _ => l10n.statusUnknown,
  };
}
