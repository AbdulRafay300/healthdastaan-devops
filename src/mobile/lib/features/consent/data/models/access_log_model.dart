import 'package:flutter/foundation.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:intl/intl.dart';

/// Access Audit Log model representing a recorded privacy evaluation or clinical data access event.
@immutable
class AccessLogModel {
  const AccessLogModel({
    required this.id,
    required this.actionCode,
    required this.resourceType,
    required this.outcome,
    required this.recordedAt,
    this.resourceId,
    this.metadata,
    this.actorType,
    this.actorUser,
    this.organization,
  });

  factory AccessLogModel.fromJson(Map<String, dynamic> json) {
    return AccessLogModel(
      id: json['id']?.toString() ?? '',
      actionCode: (json['actionCode'] ?? json['action_code'])?.toString() ?? 'consent.check',
      resourceType: (json['resourceType'] ?? json['resource_type'])?.toString() ?? 'Consent',
      resourceId: (json['resourceId'] ?? json['resource_id'])?.toString(),
      outcome: json['outcome']?.toString() ?? 'granted',
      recordedAt: (json['recordedAt'] ?? json['recorded_at'] ?? json['createdAt'])?.toString() ?? '',
      metadata: json['metadata'] is Map<String, dynamic> ? json['metadata'] as Map<String, dynamic> : null,
      actorType: (json['actorType'] ?? json['actor_type'])?.toString(),
      actorUser: json['actorUser'] is Map<String, dynamic> ? json['actorUser'] as Map<String, dynamic> : null,
      organization: json['organization'] is Map<String, dynamic> ? json['organization'] as Map<String, dynamic> : null,
    );
  }

  final String id;
  final String actionCode;
  final String resourceType;
  final String? resourceId;
  final String outcome;
  final String recordedAt;
  final Map<String, dynamic>? metadata;
  final String? actorType;
  final Map<String, dynamic>? actorUser;
  final Map<String, dynamic>? organization;

  bool get isGranted => outcome.toLowerCase() == 'granted' || outcome.toLowerCase() == 'success';
  bool get isDenied => outcome.toLowerCase() == 'denied' || outcome.toLowerCase() == 'failure';

  String get humanDescription {
    switch (actionCode.toLowerCase()) {
      case 'consent.grant':
        return 'Granted clinical data access permission to $actorName';
      case 'consent.withdraw':
        return 'Revoked clinical data access permission from $actorName';
      case 'consent.check':
        return '$actorName evaluated clinical data access policy';
      case 'phr.read':
        return '$actorName accessed $resourceType clinical record';
      default:
        return '$actorName performed $actionCode on $resourceType';
    }
  }

  String get actionCodeDisplay {
    switch (actionCode.toLowerCase()) {
      case 'consent.grant':
        return 'Consent Granted';
      case 'consent.withdraw':
        return 'Consent Withdrawn';
      case 'consent.check':
        return 'Clinical Access Evaluated';
      case 'phr.read':
        return 'Health Record Accessed';
      default:
        return actionCode;
    }
  }

  String get actorName {
    if (actorUser != null) {
      final role = actorUser!['role']?.toString() ?? '';
      final name = (actorUser!['fullName'] ?? actorUser!['email'])?.toString();
      if (name != null && name.isNotEmpty) {
        return role.isNotEmpty ? '$name ($role)' : name;
      }
      if (role.isNotEmpty) return 'User ($role)';
    }
    if (organization != null && organization!['name'] != null) {
      return organization!['name'].toString();
    }
    return actorType != null && actorType!.isNotEmpty ? actorType! : 'Authorized System Service';
  }

  String get formattedRecordedAt {
    if (recordedAt.isEmpty) return '—';
    final dt = DateTime.tryParse(recordedAt);
    if (dt == null) return recordedAt;
    final pkt = DisplayFormats.toPakistanTime(dt);
    return '${DateFormat('dd MMM yyyy, h:mm:ss a', 'en').format(pkt)} PKT';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'actionCode': actionCode,
      'resourceType': resourceType,
      if (resourceId != null) 'resourceId': resourceId,
      'outcome': outcome,
      'recordedAt': recordedAt,
      if (metadata != null) 'metadata': metadata,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccessLogModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          actionCode == other.actionCode &&
          recordedAt == other.recordedAt;

  @override
  int get hashCode => Object.hash(id, actionCode, recordedAt);
}
