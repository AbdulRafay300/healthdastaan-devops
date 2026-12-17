import 'package:flutter/foundation.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';

/// Represents an availability slot returned by
/// `GET /v1/practitioners/me/slots` or `GET /v1/directory/practitioners/:id/slots`.
@immutable
class AvailabilitySlotModel {
  const AvailabilitySlotModel({
    required this.id,
    required this.organizationId,
    required this.practitionerRoleId,
    required this.startTime,
    required this.endTime,
    required this.slotType,
    required this.isBooked,
    this.organizationName,
    this.organizationCity,
    this.meetingLink,
    this.feeAmount,
    this.feeCurrency = 'PKR',
    this.feeBand,
    this.createdAt,
  });

  factory AvailabilitySlotModel.fromJson(Map<String, dynamic> json) {
    final parsedFee = json['feeAmount'] is num
        ? (json['feeAmount'] as num).toDouble()
        : double.tryParse(json['feeAmount']?.toString() ?? '');

    return AvailabilitySlotModel(
      id: json['id']?.toString() ?? '',
      organizationId: json['organizationId']?.toString() ?? '',
      organizationName: json['organizationName']?.toString(),
      organizationCity: json['organizationCity']?.toString(),
      practitionerRoleId: json['practitionerRoleId']?.toString() ?? '',
      startTime:
          DateTime.tryParse(json['startTime']?.toString() ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      endTime:
          DateTime.tryParse(json['endTime']?.toString() ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      slotType: json['slotType']?.toString() ?? 'in_person',
      meetingLink: json['meetingLink']?.toString(),
      isBooked: json['isBooked'] == true,
      feeAmount: parsedFee,
      feeCurrency: (json['feeCurrency']?.toString().isNotEmpty == true)
          ? json['feeCurrency'].toString()
          : 'PKR',
      feeBand: json['feeBand']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toUtc(),
    );
  }

  final String id;
  final String organizationId;
  final String? organizationName;
  final String? organizationCity;
  final String practitionerRoleId;
  final DateTime startTime;
  final DateTime endTime;
  final String slotType;
  final String? meetingLink;
  final bool isBooked;
  final double? feeAmount;
  final String feeCurrency;
  final String? feeBand;
  final DateTime? createdAt;

  bool get isOnline => slotType == 'online';
  bool get isNightBand => feeBand == 'night';
}

/// Request payload item for `POST /v1/practitioners/me/slots`.
@immutable
class CreateSlotInput {
  const CreateSlotInput({
    required this.startTime,
    required this.endTime,
    this.slotType = 'in_person',
    this.meetingLink,
    this.organizationId,
  });

  final DateTime startTime;
  final DateTime endTime;
  final String slotType;
  final String? meetingLink;
  final String? organizationId;

  Map<String, dynamic> toJson() {
    final trimmedLink = meetingLink?.trim();
    return {
      'startTime': startTime.toUtc().toIso8601String(),
      'endTime': endTime.toUtc().toIso8601String(),
      'slotType': slotType,
      if (slotType == 'online' && trimmedLink != null && trimmedLink.isNotEmpty)
        'meetingLink': trimmedLink,
      if (organizationId != null && organizationId!.isNotEmpty)
        'organizationId': organizationId,
    };
  }

  /// Generates contiguous bulk slot inputs in `Asia/Karachi` for a single PKT date.
  static List<CreateSlotInput> generateBulkPkt({
    required int year,
    required int month,
    required int day,
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
    required int intervalMinutes,
    String slotType = 'in_person',
    String? meetingLink,
    String? organizationId,
  }) {
    if (intervalMinutes <= 0) return const [];
    final windowStartUtc = DisplayFormats.pakistanWallClockToUtc(
      year,
      month,
      day,
      startHour,
      startMinute,
    );
    final windowEndUtc = DisplayFormats.pakistanWallClockToUtc(
      year,
      month,
      day,
      endHour,
      endMinute,
    );
    if (!windowEndUtc.isAfter(windowStartUtc)) return const [];

    final step = Duration(minutes: intervalMinutes);
    final result = <CreateSlotInput>[];
    var cursor = windowStartUtc;
    while (!cursor.add(step).isAfter(windowEndUtc)) {
      final next = cursor.add(step);
      result.add(
        CreateSlotInput(
          startTime: cursor,
          endTime: next,
          slotType: slotType,
          meetingLink: meetingLink,
          organizationId: organizationId,
        ),
      );
      cursor = next;
    }
    return result;
  }
}
