import 'package:flutter/foundation.dart';
import 'package:healthdastaan/features/phr/data/models/record_origin.dart';

/// Health Condition / Diagnosis model matching /v1/phr/conditions.
@immutable
class ConditionModel {
  const ConditionModel({
    required this.id,
    required this.code,
    required this.codeDisplay,
    this.origin = const RecordOrigin(),
    this.clinicalStatus = 'active',
    this.verificationStatus = 'confirmed',
    this.onsetDate,
    this.abatementDate,
  });

  factory ConditionModel.fromJson(Map<String, dynamic> json) {
    return ConditionModel(
      origin: RecordOrigin.fromJson(json),
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      codeDisplay: json['codeDisplay']?.toString() ?? 'Condition',
      clinicalStatus: json['clinicalStatus']?.toString() ?? 'active',
      verificationStatus: json['verificationStatus']?.toString() ?? 'confirmed',
      onsetDate: json['onsetDate']?.toString(),
      abatementDate: json['abatementDate']?.toString(),
    );
  }

  final RecordOrigin origin;
  final String id;
  final String code;
  final String codeDisplay;
  final String clinicalStatus;
  final String verificationStatus;
  final String? onsetDate;
  final String? abatementDate;

  bool get isActive => clinicalStatus.toLowerCase() == 'active';
  bool get isResolved =>
      clinicalStatus.toLowerCase() == 'resolved' ||
      clinicalStatus.toLowerCase() == 'remission';

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'codeDisplay': codeDisplay,
    'clinicalStatus': clinicalStatus,
    'verificationStatus': verificationStatus,
    if (onsetDate != null) 'onsetDate': onsetDate,
    if (abatementDate != null) 'abatementDate': abatementDate,
  };
}
