import 'package:flutter/foundation.dart';
import 'package:healthdastaan/features/phr/data/models/record_origin.dart';

/// Allergy Intolerance model matching /v1/phr/allergies.
@immutable
class AllergyModel {
  const AllergyModel({
    required this.id,
    required this.substanceCode,
    required this.substanceDisplay,
    this.origin = const RecordOrigin(),
    this.clinicalStatus = 'active',
    this.severity = 'moderate',
    this.category,
    this.type,
    this.criticality,
    this.reaction,
  });

  factory AllergyModel.fromJson(Map<String, dynamic> json) {
    return AllergyModel(
      origin: RecordOrigin.fromJson(json),
      id: json['id']?.toString() ?? '',
      substanceCode: json['substanceCode']?.toString() ?? '',
      substanceDisplay: json['substanceDisplay']?.toString() ?? 'Allergy',
      clinicalStatus: json['clinicalStatus']?.toString() ?? 'active',
      severity: json['severity']?.toString() ?? 'moderate',
      category: json['category']?.toString(),
      type: json['type']?.toString(),
      criticality: json['criticality']?.toString(),
      reaction: json['reaction']?.toString(),
    );
  }

  final RecordOrigin origin;
  final String id;
  final String substanceCode;
  final String substanceDisplay;
  final String clinicalStatus;
  final String severity;
  final String? category;
  final String? type;
  final String? criticality;
  final String? reaction;

  bool get isActive => clinicalStatus.toLowerCase() == 'active';
  bool get isSevere => severity.toLowerCase() == 'severe';

  Map<String, dynamic> toJson() => {
    'id': id,
    'substanceCode': substanceCode,
    'substanceDisplay': substanceDisplay,
    'clinicalStatus': clinicalStatus,
    'severity': severity,
    if (category != null) 'category': category,
    if (type != null) 'type': type,
    if (criticality != null) 'criticality': criticality,
    if (reaction != null) 'reaction': reaction,
  };
}
