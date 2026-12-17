import 'package:flutter/foundation.dart';

/// Authenticated practitioner profile & role fee configuration
/// returned by `GET /v1/practitioners/me` and `PATCH /v1/practitioners/me`.
@immutable
class PractitionerMeModel {
  const PractitionerMeModel({
    required this.id,
    required this.givenName,
    required this.familyName,
    required this.category,
    required this.verificationStatus,
    this.qualification,
    this.bio,
    this.serviceMode,
    this.feeAmount,
    this.feeNightAmount,
    this.feeCurrency = 'PKR',
    this.roles = const [],
  });

  factory PractitionerMeModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = (json['roles'] is List)
        ? (json['roles'] as List).whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];

    final activeRole = rawRoles.cast<Map<String, dynamic>?>().firstWhere(
          (r) => r?['isActive'] == true,
          orElse: () => rawRoles.isNotEmpty ? rawRoles.first : null,
        );

    double? parseDecimal(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

    return PractitionerMeModel(
      id: json['id']?.toString() ?? '',
      givenName: json['givenName']?.toString() ?? '',
      familyName: json['familyName']?.toString() ?? '',
      category: json['category']?.toString() ?? 'general_physician',
      verificationStatus: json['verificationStatus']?.toString() ?? 'pending',
      qualification: json['qualification']?.toString(),
      bio: json['bio']?.toString(),
      serviceMode:
          (json['serviceMode'] ?? activeRole?['serviceMode'])?.toString(),
      feeAmount: parseDecimal(json['feeAmount'] ?? activeRole?['feeAmount']),
      feeNightAmount: parseDecimal(
        json['feeNightAmount'] ?? activeRole?['feeNightAmount'],
      ),
      feeCurrency:
          ((json['feeCurrency'] ?? activeRole?['feeCurrency'])
                  ?.toString()
                  .isNotEmpty ==
              true)
          ? (json['feeCurrency'] ?? activeRole?['feeCurrency']).toString()
          : 'PKR',
      roles: rawRoles.map(PractitionerRoleSummary.fromJson).toList(),
    );
  }

  final String id;
  final String givenName;
  final String familyName;
  final String category;
  final String verificationStatus;
  final String? qualification;
  final String? bio;
  final String? serviceMode;
  final double? feeAmount;
  final double? feeNightAmount;
  final String feeCurrency;
  final List<PractitionerRoleSummary> roles;

  String get displayName {
    final full = '$givenName $familyName'.trim();
    return full.isNotEmpty ? full : 'Doctor';
  }
}

@immutable
class PractitionerRoleSummary {
  const PractitionerRoleSummary({
    required this.id,
    required this.organizationId,
    required this.isActive,
    this.organizationName,
    this.organizationStatus,
    this.serviceMode,
    this.feeAmount,
    this.feeNightAmount,
    this.feeCurrency = 'PKR',
  });

  factory PractitionerRoleSummary.fromJson(Map<String, dynamic> json) {
    double? parseDecimal(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');
    final org = json['organization'] as Map<String, dynamic>?;
    return PractitionerRoleSummary(
      id: json['id']?.toString() ?? '',
      organizationId: json['organizationId']?.toString() ?? '',
      isActive: json['isActive'] != false,
      organizationName: org?['name']?.toString(),
      organizationStatus: org?['status']?.toString(),
      serviceMode: json['serviceMode']?.toString(),
      feeAmount: parseDecimal(json['feeAmount']),
      feeNightAmount: parseDecimal(json['feeNightAmount']),
      feeCurrency: (json['feeCurrency']?.toString().isNotEmpty == true)
          ? json['feeCurrency'].toString()
          : 'PKR',
    );
  }

  final String id;
  final String organizationId;
  final bool isActive;
  final String? organizationName;
  final String? organizationStatus;
  final String? serviceMode;
  final double? feeAmount;
  final double? feeNightAmount;
  final String feeCurrency;
}
