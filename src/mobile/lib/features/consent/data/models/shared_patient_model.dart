import 'package:flutter/foundation.dart';

@immutable
class SharedConsentScopeModel {
  const SharedConsentScopeModel({
    required this.dataType,
    required this.accessType,
    required this.purpose,
    required this.periodEnd,
  });

  factory SharedConsentScopeModel.fromJson(Map<String, dynamic> json) {
    return SharedConsentScopeModel(
      dataType: json['dataType']?.toString() ?? 'all',
      accessType: json['accessType']?.toString() ?? 'read',
      purpose: json['purpose']?.toString() ?? 'treatment',
      periodEnd: json['periodEnd']?.toString() ?? '',
    );
  }

  final String dataType;
  final String accessType;
  final String purpose;
  final String periodEnd;
}

@immutable
class SharedPatientModel {
  const SharedPatientModel({
    required this.patientId,
    required this.displayName,
    this.gender,
    this.age,
    this.consents = const [],
  });

  factory SharedPatientModel.fromJson(Map<String, dynamic> json) {
    final demo = json['minimalDemographics'] is Map<String, dynamic>
        ? json['minimalDemographics'] as Map<String, dynamic>
        : json;
    final rawConsents = json['consents'] is List ? json['consents'] as List<dynamic> : const <dynamic>[];
    return SharedPatientModel(
      patientId: (json['patientId'] ?? demo['patientId'] ?? json['id'])?.toString() ?? '',
      displayName: (demo['fullName'] ?? demo['name'] ?? json['fullName'] ?? 'Patient').toString(),
      gender: demo['gender']?.toString(),
      age: demo['age'] is num ? (demo['age'] as num).toInt() : null,
      consents: rawConsents
          .whereType<Map<String, dynamic>>()
          .map(SharedConsentScopeModel.fromJson)
          .toList(),
    );
  }

  final String patientId;
  final String displayName;
  final String? gender;
  final int? age;
  final List<SharedConsentScopeModel> consents;
}

@immutable
class SharedPatientSummaryModel {
  const SharedPatientSummaryModel({
    required this.patientId,
    this.allergies = const [],
    this.activeConditions = const [],
    this.latestVitals = const [],
    this.medicationStatements = const [],
    this.medicationRequests = const [],
  });

  factory SharedPatientSummaryModel.fromJson(Map<String, dynamic> json) {
    final meds = json['currentMedications'] is Map<String, dynamic>
        ? json['currentMedications'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return SharedPatientSummaryModel(
      patientId: json['patientId']?.toString() ?? '',
      allergies: (json['allergies'] is List)
          ? (json['allergies'] as List).whereType<Map<String, dynamic>>().toList()
          : const [],
      activeConditions: (json['activeConditions'] is List)
          ? (json['activeConditions'] as List).whereType<Map<String, dynamic>>().toList()
          : const [],
      latestVitals: (json['latestVitals'] is List)
          ? (json['latestVitals'] as List).whereType<Map<String, dynamic>>().toList()
          : const [],
      medicationStatements: (meds['statements'] is List)
          ? (meds['statements'] as List).whereType<Map<String, dynamic>>().toList()
          : const [],
      medicationRequests: (meds['prescriptions'] is List)
          ? (meds['prescriptions'] as List).whereType<Map<String, dynamic>>().toList()
          : const [],
    );
  }

  final String patientId;
  final List<Map<String, dynamic>> allergies;
  final List<Map<String, dynamic>> activeConditions;
  final List<Map<String, dynamic>> latestVitals;
  final List<Map<String, dynamic>> medicationStatements;
  final List<Map<String, dynamic>> medicationRequests;
}
