import 'package:flutter/foundation.dart';

/// Minimal practitioner summary embedded on patient appointment responses.
@immutable
class AppointmentPractitionerSummary {
  const AppointmentPractitionerSummary({
    required this.id,
    required this.givenName,
    required this.familyName,
    required this.category,
    this.qualification,
  });

  factory AppointmentPractitionerSummary.fromJson(Map<String, dynamic> json) {
    return AppointmentPractitionerSummary(
      id: json['id']?.toString() ?? '',
      givenName: json['givenName']?.toString() ?? '',
      familyName: json['familyName']?.toString() ?? '',
      category: json['category']?.toString() ?? 'general_physician',
      qualification: json['qualification']?.toString(),
    );
  }

  final String id;
  final String givenName;
  final String familyName;
  final String category;
  final String? qualification;

  String get displayName {
    final full = '$givenName $familyName'.trim();
    return full.isNotEmpty ? full : 'Doctor';
  }
}

/// Minimal patient summary embedded on doctor appointment responses.
@immutable
class AppointmentPatientSummary {
  const AppointmentPatientSummary({
    required this.id,
    required this.givenName,
    required this.familyName,
    required this.gender,
  });

  factory AppointmentPatientSummary.fromJson(Map<String, dynamic> json) {
    return AppointmentPatientSummary(
      id: json['id']?.toString() ?? '',
      givenName: json['givenName']?.toString() ?? '',
      familyName: json['familyName']?.toString() ?? '',
      gender: json['gender']?.toString() ?? 'unknown',
    );
  }

  final String id;
  final String givenName;
  final String familyName;
  final String gender;

  String get displayName {
    final full = '$givenName $familyName'.trim();
    return full.isNotEmpty ? full : 'Patient';
  }
}

/// Appointment resource model aligned with `POST /v1/appointments`,
/// `GET /v1/appointments/me`, `GET /v1/practitioners/me/appointments`,
/// `POST /v1/appointments/:id/cancel`, and `POST /v1/appointments/:id/complete`.
@immutable
class AppointmentModel {
  const AppointmentModel({
    required this.id,
    required this.organizationId,
    required this.patientId,
    required this.practitionerRoleId,
    required this.status,
    required this.appointmentType,
    required this.startTime,
    required this.endTime,
    this.organizationName,
    this.organizationCity,
    this.patient,
    this.practitioner,
    this.slotId,
    this.reason,
    this.meetingLink,
    this.feeAmount,
    this.feeCurrency = 'PKR',
    this.feeBand,
    this.paymentStatus,
    this.paymentHoldUntil,
    this.cancelledByUserId,
    this.cancelReason,
    this.cancelledAt,
    this.completedAt,
    this.encounterId,
    this.createdAt,
    this.updatedAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    final parsedFee = json['feeAmount'] is num
        ? (json['feeAmount'] as num).toDouble()
        : double.tryParse(json['feeAmount']?.toString() ?? '');
    final encounterObj = json['encounter'];
    final resolvedEncounterId =
        json['encounterId']?.toString() ??
        (encounterObj is Map<String, dynamic>
            ? encounterObj['id']?.toString()
            : null);

    return AppointmentModel(
      id: json['id']?.toString() ?? '',
      organizationId: json['organizationId']?.toString() ?? '',
      organizationName: json['organizationName']?.toString(),
      organizationCity: json['organizationCity']?.toString(),
      patientId: json['patientId']?.toString() ?? '',
      patient: json['patient'] is Map<String, dynamic>
          ? AppointmentPatientSummary.fromJson(
              json['patient'] as Map<String, dynamic>,
            )
          : null,
      practitionerRoleId: json['practitionerRoleId']?.toString() ?? '',
      practitioner: json['practitioner'] is Map<String, dynamic>
          ? AppointmentPractitionerSummary.fromJson(
              json['practitioner'] as Map<String, dynamic>,
            )
          : null,
      slotId: json['slotId']?.toString(),
      status: json['status']?.toString() ?? 'booked',
      appointmentType: json['appointmentType']?.toString() ?? 'in_person',
      reason: json['reason']?.toString(),
      startTime:
          DateTime.tryParse(json['startTime']?.toString() ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      endTime:
          DateTime.tryParse(json['endTime']?.toString() ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      meetingLink: (json['meetingLink'] ?? json['jitsiLink'])?.toString(),
      feeAmount: parsedFee,
      feeCurrency: (json['feeCurrency']?.toString().isNotEmpty == true)
          ? json['feeCurrency'].toString()
          : 'PKR',
      feeBand: json['feeBand']?.toString(),
      paymentStatus: json['paymentStatus']?.toString(),
      paymentHoldUntil: DateTime.tryParse(
        json['paymentHoldUntil']?.toString() ?? '',
      ),
      cancelledByUserId: json['cancelledByUserId']?.toString(),
      cancelReason: json['cancelReason']?.toString(),
      cancelledAt: DateTime.tryParse(
        json['cancelledAt']?.toString() ?? '',
      )?.toUtc(),
      completedAt: DateTime.tryParse(
        json['completedAt']?.toString() ?? '',
      )?.toUtc(),
      encounterId: resolvedEncounterId,
      createdAt: DateTime.tryParse(
        json['createdAt']?.toString() ?? '',
      )?.toUtc(),
      updatedAt: DateTime.tryParse(
        json['updatedAt']?.toString() ?? '',
      )?.toUtc(),
    );
  }

  final String id;
  final String organizationId;
  final String? organizationName;
  final String? organizationCity;
  final String patientId;
  final AppointmentPatientSummary? patient;
  final String practitionerRoleId;
  final AppointmentPractitionerSummary? practitioner;
  final String? slotId;
  final String status;
  final String appointmentType;
  final String? reason;
  final DateTime startTime;
  final DateTime endTime;
  final String? meetingLink;
  final double? feeAmount;
  final String feeCurrency;
  final String? feeBand;
  final String? paymentStatus;
  final DateTime? paymentHoldUntil;
  final String? cancelledByUserId;
  final String? cancelReason;
  final DateTime? cancelledAt;
  final DateTime? completedAt;
  final String? encounterId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static const Set<String> cancellableStatuses = {
    'pending',
    'booked',
    'arrived',
  };

  static const Set<String> completableStatuses = {'booked', 'arrived'};

  static const Set<String> terminalStatuses = {
    'fulfilled',
    'cancelled',
    'noshow',
    'entered_in_error',
  };

  bool get isOnline => appointmentType == 'online';
  bool get isNightBand => feeBand == 'night';

  /// Pure UI display helper; backend remains authoritative on eligibility.
  bool canCancelAt(DateTime now) =>
      cancellableStatuses.contains(status) && now.isBefore(startTime);

  /// Pure UI display helper; backend remains authoritative on eligibility.
  bool canCompleteAt(DateTime now) =>
      completableStatuses.contains(status) && !now.isBefore(startTime);

  /// Active appointments stay in Upcoming until terminal or past endTime.
  bool isUpcomingAt(DateTime now) =>
      !terminalStatuses.contains(status) && endTime.isAfter(now);
}
