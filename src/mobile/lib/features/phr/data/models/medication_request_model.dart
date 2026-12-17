import 'package:flutter/foundation.dart';

/// Prescribed Medication Order model matching /v1/phr/medication-requests.
@immutable
class MedicationRequestModel {
  const MedicationRequestModel({
    required this.id,
    required this.code,
    required this.codeDisplay,
    this.dosageText,
    this.status = 'active',
    this.authoredOn,
    this.requesterName,
  });

  factory MedicationRequestModel.fromJson(Map<String, dynamic> json) {
    return MedicationRequestModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      codeDisplay: json['codeDisplay']?.toString() ?? 'Medication',
      dosageText: json['dosageText']?.toString(),
      status: json['status']?.toString() ?? 'active',
      authoredOn: json['authoredOn']?.toString(),
      requesterName: (json['requesterName'] ?? json['doctorName'])?.toString(),
    );
  }

  final String id;
  final String code;
  final String codeDisplay;
  final String? dosageText;
  final String status;
  final String? authoredOn;
  final String? requesterName;

  bool get isActive => status.toLowerCase() == 'active';

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'codeDisplay': codeDisplay,
        if (dosageText != null) 'dosageText': dosageText,
        'status': status,
        if (authoredOn != null) 'authoredOn': authoredOn,
        if (requesterName != null) 'requesterName': requesterName,
      };
}
