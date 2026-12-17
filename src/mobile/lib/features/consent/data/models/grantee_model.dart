import 'package:flutter/foundation.dart';

/// Model representing a grantee entity (Practitioner or Organization) in consent policies.
@immutable
class GranteeModel {
  const GranteeModel({
    this.name,
    this.registrationNumber,
    this.title,
    this.type,
    this.id,
  });

  factory GranteeModel.fromJson(Map<String, dynamic> json) {
    return GranteeModel(
      id: json['id']?.toString(),
      name: (json['name'] ?? json['fullName'] ?? json['givenName'])?.toString(),
      registrationNumber: (json['registrationNumber'] ?? json['regNo'])?.toString(),
      title: json['title']?.toString(),
      type: json['type']?.toString(),
    );
  }

  final String? id;
  final String? name;
  final String? registrationNumber;
  final String? title;
  final String? type;

  /// Human-friendly display title for the grantee.
  String get displayName {
    if (name != null && name!.trim().isNotEmpty) {
      return name!.trim();
    }
    if (title != null && title!.trim().isNotEmpty) {
      return title!.trim();
    }
    if (registrationNumber != null && registrationNumber!.trim().isNotEmpty) {
      return 'License # ${registrationNumber!.trim()}';
    }
    return 'Healthcare Provider';
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (registrationNumber != null) 'registrationNumber': registrationNumber,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GranteeModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          registrationNumber == other.registrationNumber;

  @override
  int get hashCode => Object.hash(id, name, registrationNumber);
}
