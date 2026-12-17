import 'package:flutter/foundation.dart';

/// Domain entity representing an authenticated user in HealthDastaan.
@immutable
class UserEntity {
  const UserEntity({
    required this.id,
    this.email,
    this.phoneNumber,
    this.roles = const ['patient'],
    this.status = 'active',
    this.nationalityCode,
    this.fullNameApi,
    this.givenName,
    this.familyName,
    this.cnic,
    this.dob,
    this.gender,
    this.profileId,
    this.activeRole,
    this.profileStatus,
    this.missingFields = const [],
    this.unverifiedChannels = const [],
  });

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    var parsedRoles = ['patient'];
    if (json['roles'] is List) {
      parsedRoles = (json['roles'] as List)
          .map((e) => e.toString().toLowerCase())
          .toList();
    } else if (json['role'] != null) {
      parsedRoles = [json['role'].toString().toLowerCase()];
    }

    final role = json['activeRole']?.toString() ?? parsedRoles.firstOrNull;
    final map = json['profilesByRole'];
    final selectedProfile = json['profile'] ?? (map is Map ? map[role] : null);
    final profile = selectedProfile is Map<String, Object?>
        ? selectedProfile
        : const <String, Object?>{};

    return UserEntity(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString(),
      phoneNumber: (json['phoneNumber'] ?? json['phone'])?.toString(),
      roles: parsedRoles,
      status: json['status']?.toString() ?? 'active',
      nationalityCode: (json['nationality_code'] ?? json['nationalityCode'])
          ?.toString(),
      fullNameApi: json['fullName']?.toString(),
      givenName: json['givenName']?.toString(),
      familyName: json['familyName']?.toString(),
      cnic: _maskedIdentity(
        json['identityNumberMasked'] ??
            json['maskedCnic'] ??
            json['maskedValue'] ??
            json['cnic'] ??
            json['nationalId'],
      ),
      activeRole: role,
      profileStatus:
          profile['status']?.toString() ?? json['profileStatus']?.toString(),
      missingFields: _strings(
        profile['missingFields'] ?? json['missingFields'],
      ),
      unverifiedChannels: _strings(json['unverifiedChannels']),
      dob: (json['dob'] ?? json['dateOfBirth'])?.toString(),
      gender: json['gender']?.toString(),
      profileId: json['profileId']?.toString(),
    );
  }

  final String id;
  final String? email;
  final String? phoneNumber;
  final List<String> roles;
  final String status;
  final String? nationalityCode;
  final String? fullNameApi;
  final String? givenName;
  final String? familyName;
  final String? cnic;
  final String? dob;
  final String? gender;
  final String? profileId;
  final String? activeRole;
  final String? profileStatus;
  final List<String> missingFields;
  final List<String> unverifiedChannels;

  static List<String> _strings(Object? value) => value is List
      ? List<String>.unmodifiable(value.whereType<String>())
      : const [];

  static String? _maskedIdentity(Object? value) {
    if (value is! String || value.isEmpty) return null;
    if (RegExp(r'^\*{5}-\*{7}-[0-9*]$').hasMatch(value)) return value;
    if (RegExp(r'^(\d{13}|\d{5}-\d{7}-\d)$').hasMatch(value)) {
      return '*****-*******-${value[value.length - 1]}';
    }
    return null;
  }

  /// The masked identity representation.
  String? get formattedCnic => _maskedIdentity(cnic);

  /// Convenience getter for backward compatibility.
  String get role => roles.isNotEmpty ? roles.first : 'patient';

  /// Returns full name or fallback representation.
  String get fullName {
    if (fullNameApi != null && fullNameApi!.trim().isNotEmpty) {
      return fullNameApi!.trim();
    }
    final first = givenName?.trim() ?? '';
    final last = familyName?.trim() ?? '';
    final combined = '$first $last'.trim();
    if (combined.isNotEmpty) return combined;
    if (email != null && email!.isNotEmpty) return email!;
    if (phoneNumber != null && phoneNumber!.isNotEmpty) return phoneNumber!;
    return 'Patient';
  }

  /// Initials for avatars (e.g. "FK" for Fatima Khan).
  String get initials {
    if (fullNameApi != null && fullNameApi!.trim().isNotEmpty) {
      final parts = fullNameApi!
          .trim()
          .split(' ')
          .where((s) => s.isNotEmpty)
          .toList();
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else if (parts.isNotEmpty) {
        return parts[0][0].toUpperCase();
      }
    }
    final first = givenName?.trim() ?? '';
    final last = familyName?.trim() ?? '';
    if (first.isNotEmpty && last.isNotEmpty) {
      return '${first[0]}${last[0]}'.toUpperCase();
    }
    if (first.isNotEmpty) return first[0].toUpperCase();
    if (email != null && email!.isNotEmpty) return email![0].toUpperCase();
    return 'P';
  }

  bool get isPatient => roles.contains('patient');
  bool get isPractitioner =>
      roles.contains('practitioner') || roles.contains('doctor');
  bool get isOrganization =>
      roles.contains('org') ||
      roles.contains('organization') ||
      roles.contains('hospital_admin') ||
      roles.contains('hospital');
  bool get isHospitalAdmin => isOrganization;
  bool get isAdmin => roles.contains('admin') || roles.contains('system_admin');
  bool get isDualRole => isPatient && isPractitioner;
  bool get isMobileAllowed => isPatient || isPractitioner;
  bool get isActive => status.toLowerCase() == 'active';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phoneNumber,
      'phoneNumber': phoneNumber,
      'roles': roles,
      'activeRole': activeRole,
      'role': role,
      'status': status,
      'nationality_code': nationalityCode,
      'fullName': fullName,
      'givenName': givenName,
      'familyName': familyName,
      'cnic': formattedCnic,
      'profile': {'status': profileStatus, 'missingFields': missingFields},
      'unverifiedChannels': unverifiedChannels,
      'dob': dob,
      'gender': gender,
      'profileId': profileId,
    };
  }

  UserEntity copyWith({
    String? id,
    String? email,
    String? phoneNumber,
    List<String>? roles,
    String? status,
    String? nationalityCode,
    String? fullNameApi,
    String? givenName,
    String? familyName,
    String? cnic,
    String? dob,
    String? gender,
    String? profileId,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      roles: roles ?? this.roles,
      status: status ?? this.status,
      nationalityCode: nationalityCode ?? this.nationalityCode,
      fullNameApi: fullNameApi ?? this.fullNameApi,
      givenName: givenName ?? this.givenName,
      familyName: familyName ?? this.familyName,
      cnic: cnic ?? this.cnic,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      profileId: profileId ?? this.profileId,
      activeRole: activeRole,
      profileStatus: profileStatus,
      missingFields: missingFields,
      unverifiedChannels: unverifiedChannels,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email &&
          phoneNumber == other.phoneNumber &&
          listEquals(roles, other.roles) &&
          status == other.status &&
          nationalityCode == other.nationalityCode;

  @override
  int get hashCode => Object.hash(
    id,
    email,
    phoneNumber,
    Object.hashAll(roles),
    status,
    nationalityCode,
  );
}
