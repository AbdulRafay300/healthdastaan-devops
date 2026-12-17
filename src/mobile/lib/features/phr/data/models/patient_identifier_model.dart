import 'package:flutter/foundation.dart';

/// Model representing a national identity credential or system identifier.
/// Exposes only masked identifiers, including when restoring older profile data.
@immutable
class PatientIdentifierModel {
  const PatientIdentifierModel({
    required this.id,
    required this.idType,
    this.system,
    this.value,
    this.maskedValue,
    this.verifiedStatus,
  });

  factory PatientIdentifierModel.fromJson(Map<String, dynamic> json) {
    final rawValue =
        json['value']?.toString() ??
        json['cnic']?.toString() ??
        json['nationalId']?.toString();
    final rawMasked = json['maskedValue']?.toString();
    final type = json['idType']?.toString() ?? 'cnic';

    return PatientIdentifierModel(
      id: json['id']?.toString() ?? '',
      idType: type,
      system: json['system']?.toString(),
      maskedValue: _mask(rawMasked ?? rawValue, type),
      verifiedStatus: json['verifiedStatus']?.toString(),
    );
  }

  final String id;
  final String idType;
  final String? system;
  final String? value;
  final String? maskedValue;

  bool get isCnic => idType == 'cnic' || idType == 'cnic_hash';

  final String? verifiedStatus;

  static String? _mask(String? value, String type) {
    if (value == null || value.isEmpty) return null;
    if (type == 'cnic' || type == 'cnic_hash') {
      if (RegExp(r'^\*{5}-\*{7}-[0-9*]$').hasMatch(value)) return value;
      if (RegExp(r'^(\d{13}|\d{5}-\d{7}-\d)$').hasMatch(value)) {
        return '*****-*******-${value[value.length - 1]}';
      }
      return null;
    }
    return RegExp(r'^\*{3,12}[a-zA-Z0-9]{0,4}$').hasMatch(value) ? value : null;
  }

  String get displayValue => _mask(maskedValue ?? value, idType) ?? '';

  Map<String, dynamic> toJson() => {
    'id': id,
    'idType': idType,
    if (system != null) 'system': system,
    if (displayValue.isNotEmpty) 'maskedValue': displayValue,
    if (verifiedStatus != null) 'verifiedStatus': verifiedStatus,
  };
}
