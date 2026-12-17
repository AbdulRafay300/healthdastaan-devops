import 'package:flutter/foundation.dart';
import 'package:healthdastaan/features/phr/data/models/patient_identifier_model.dart';

/// Patient demographic profile model matching GET/PATCH /v1/phr/me.
@immutable
class PatientProfileModel {
  const PatientProfileModel({
    required this.id,
    required this.userId,
    this.givenName,
    this.familyName,
    this.dob,
    this.gender,
    this.bloodType,
    this.identifiers = const [],
  });

  factory PatientProfileModel.fromJson(Map<String, dynamic> json) {
    var parsedIdentifiers = <PatientIdentifierModel>[];
    if (json['identifiers'] is List) {
      parsedIdentifiers = (json['identifiers'] as List)
          .whereType<Map<String, dynamic>>()
          .map(PatientIdentifierModel.fromJson)
          .toList();
    }

    return PatientProfileModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      givenName: json['givenName']?.toString(),
      familyName: json['familyName']?.toString(),
      dob: json['dob']?.toString(),
      gender: json['gender']?.toString(),
      bloodType: json['bloodType']?.toString(),
      identifiers: parsedIdentifiers,
    );
  }

  final String id;
  final String userId;
  final String? givenName;
  final String? familyName;
  final String? dob;
  final String? gender;
  final String? bloodType;
  final List<PatientIdentifierModel> identifiers;

  String get fullName {
    final first = givenName?.trim() ?? '';
    final last = familyName?.trim() ?? '';
    final combined = '$first $last'.trim();
    if (combined.isNotEmpty) return combined;
    return 'Patient Profile';
  }

  String get initials {
    final first = givenName?.trim() ?? '';
    final last = familyName?.trim() ?? '';
    if (first.isNotEmpty && last.isNotEmpty) {
      return '${first[0]}${last[0]}'.toUpperCase();
    }
    if (first.isNotEmpty) return first[0].toUpperCase();
    return 'P';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        if (givenName != null) 'givenName': givenName,
        if (familyName != null) 'familyName': familyName,
        if (dob != null) 'dob': dob,
        if (gender != null) 'gender': gender,
        if (bloodType != null) 'bloodType': bloodType,
        'identifiers': identifiers.map((e) => e.toJson()).toList(),
      };

  PatientProfileModel copyWith({
    String? id,
    String? userId,
    String? givenName,
    String? familyName,
    String? dob,
    String? gender,
    String? bloodType,
    List<PatientIdentifierModel>? identifiers,
  }) {
    return PatientProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      givenName: givenName ?? this.givenName,
      familyName: familyName ?? this.familyName,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      bloodType: bloodType ?? this.bloodType,
      identifiers: identifiers ?? this.identifiers,
    );
  }
}
