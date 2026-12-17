import 'package:flutter/foundation.dart';

/// Public practitioner directory item from GET /v1/directory/practitioners.
@immutable
class DirectoryPractitionerModel {
  const DirectoryPractitionerModel({
    required this.id,
    required this.fullName,
    required this.category,
    this.registrationAuthority,
    this.registrationNumber,
    this.qualification,
    this.bio,
    this.languages = const [],
    this.serviceMode,
    this.feeAmount,
    this.feeNightAmount,
    this.feeCurrency,
  });

  factory DirectoryPractitionerModel.fromJson(Map<String, dynamic> json) {
    final given = json['givenName']?.toString() ?? '';
    final family = json['familyName']?.toString() ?? '';
    final combined = '$given $family'.trim();
    return DirectoryPractitionerModel(
      id: json['id']?.toString() ?? '',
      fullName: (json['fullName']?.toString().isNotEmpty == true)
          ? json['fullName'].toString()
          : (combined.isNotEmpty ? combined : 'Doctor'),
      category: json['category']?.toString() ?? 'general_physician',
      registrationAuthority: json['registrationAuthority']?.toString(),
      registrationNumber: json['registrationNumber']?.toString(),
      qualification: json['qualification']?.toString(),
      bio: json['bio']?.toString(),
      languages: (json['languages'] is List)
          ? (json['languages'] as List).map((e) => e.toString()).toList()
          : const [],
      serviceMode: json['serviceMode']?.toString(),
      feeAmount: json['feeAmount'] is num
          ? (json['feeAmount'] as num).toDouble()
          : double.tryParse(json['feeAmount']?.toString() ?? ''),
      feeNightAmount: json['feeNightAmount'] is num
          ? (json['feeNightAmount'] as num).toDouble()
          : double.tryParse(json['feeNightAmount']?.toString() ?? ''),
      feeCurrency: json['feeCurrency']?.toString(),
    );
  }

  final String id;
  final String fullName;
  final String category;
  final String? registrationAuthority;
  final String? registrationNumber;
  final String? qualification;
  final String? bio;
  final List<String> languages;
  final String? serviceMode;
  final double? feeAmount;
  final double? feeNightAmount;
  final String? feeCurrency;
}
