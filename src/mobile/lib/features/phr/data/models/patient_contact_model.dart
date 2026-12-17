import 'package:flutter/foundation.dart';

/// Emergency Contact model matching /v1/phr/me/contacts.
@immutable
class PatientContactModel {
  const PatientContactModel({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phone,
  });

  factory PatientContactModel.fromJson(Map<String, dynamic> json) {
    return PatientContactModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      relationship: json['relationship']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }

  final String id;
  final String name;
  final String relationship;
  final String phone;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relationship': relationship,
        'phone': phone,
      };
}
