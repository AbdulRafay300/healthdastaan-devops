import 'package:flutter/foundation.dart';
import 'package:healthdastaan/features/phr/data/models/record_origin.dart';

/// Self-reported Medication Statement model matching /v1/phr/medication-statements.
@immutable
class MedicationStatementModel {
  const MedicationStatementModel({
    required this.id,
    required this.code,
    required this.codeDisplay,
    this.origin = const RecordOrigin(),
    this.dosageText,
    this.status = 'active',
    this.effectiveStart,
  });

  factory MedicationStatementModel.fromJson(Map<String, dynamic> json) {
    return MedicationStatementModel(
      origin: RecordOrigin.fromJson(json),
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      codeDisplay: json['codeDisplay']?.toString() ?? 'Medication',
      dosageText: json['dosageText']?.toString(),
      status: json['status']?.toString() ?? 'active',
      effectiveStart: json['effectiveStart']?.toString(),
    );
  }

  final RecordOrigin origin;
  final String id;
  final String code;
  final String codeDisplay;
  final String? dosageText;
  final String status;
  final String? effectiveStart;

  bool get isActive => status.toLowerCase() == 'active';

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'codeDisplay': codeDisplay,
    if (dosageText != null) 'dosageText': dosageText,
    'status': status,
    if (effectiveStart != null) 'effectiveStart': effectiveStart,
  };
}
