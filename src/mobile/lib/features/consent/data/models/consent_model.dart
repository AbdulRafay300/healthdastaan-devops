import 'package:flutter/foundation.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/features/consent/data/models/grantee_model.dart';

/// Clinical Data Access Consent model representing a patient's authorization policy.
@immutable
class ConsentModel {
  const ConsentModel({
    required this.id,
    required this.patientId,
    required this.granteeType,
    required this.granteeId,
    required this.dataType,
    required this.purpose,
    required this.status,
    required this.periodStart,
    required this.periodEnd,
    this.accessType = 'read',
    this.grantedAt,
    this.withdrawnAt,
    this.withdrawnReason,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.grantee,
    this.patient,
  });

  factory ConsentModel.fromJson(Map<String, dynamic> json) {
    GranteeModel? granteeObj;
    if (json['grantee'] is Map<String, dynamic>) {
      granteeObj = GranteeModel.fromJson(json['grantee'] as Map<String, dynamic>);
    }

    return ConsentModel(
      id: json['id']?.toString() ?? '',
      patientId: (json['patientId'] ?? json['patient_id'])?.toString() ?? '',
      granteeType: (json['granteeType'] ?? json['grantee_type'])?.toString() ?? 'practitioner',
      granteeId: (json['granteeId'] ?? json['grantee_id'])?.toString() ?? '',
      dataType: (json['dataType'] ?? json['data_type'])?.toString() ?? 'all',
      accessType: (json['accessType'] ?? json['access_type'])?.toString() ?? 'read',
      purpose: json['purpose']?.toString() ?? 'treatment',
      status: json['status']?.toString() ?? 'active',
      periodStart: (json['periodStart'] ?? json['period_start'])?.toString() ?? '',
      periodEnd: (json['periodEnd'] ?? json['period_end'])?.toString() ?? '',
      grantedAt: (json['grantedAt'] ?? json['granted_at'])?.toString(),
      withdrawnAt: (json['withdrawnAt'] ?? json['withdrawn_at'])?.toString(),
      withdrawnReason: (json['withdrawnReason'] ?? json['withdrawn_reason'])?.toString(),
      notes: json['notes']?.toString(),
      createdAt: (json['createdAt'] ?? json['created_at'])?.toString(),
      updatedAt: (json['updatedAt'] ?? json['updated_at'])?.toString(),
      grantee: granteeObj,
      patient: json['patient'] is Map<String, dynamic> ? json['patient'] as Map<String, dynamic> : null,
    );
  }

  final String id;
  final String patientId;
  final String granteeType;
  final String granteeId;
  final String dataType;
  final String accessType;
  final String purpose;
  final String status;
  final String periodStart;
  final String periodEnd;
  final String? grantedAt;
  final String? withdrawnAt;
  final String? withdrawnReason;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;
  final GranteeModel? grantee;
  final Map<String, dynamic>? patient;

  bool get isActive => status.toLowerCase() == 'active';
  bool get isWithdrawn => status.toLowerCase() == 'withdrawn';
  bool get isExpired => status.toLowerCase() == 'expired';

  String get granteeTypeDisplay {
    switch (granteeType.toLowerCase()) {
      case 'organization':
        return 'Healthcare Institution';
      case 'practitioner':
      default:
        return 'Practitioner';
    }
  }

  String get dataTypeDisplay {
    switch (dataType.toLowerCase()) {
      case 'all':
        return 'All Clinical Records';
      case 'demographics':
        return 'Demographics & Identity';
      case 'vitals':
        return 'Vital Signs & Telemetry';
      case 'labs':
        return 'Laboratory Diagnostic Reports';
      case 'conditions':
        return 'Diagnoses & Active Conditions';
      case 'medications':
        return 'Prescribed Medications';
      case 'allergies':
        return 'Allergy Intolerances';
      case 'documents':
        return 'Clinical Attachments';
      case 'mental_health':
        return 'Mental Health Screening';
      case 'ai_signals':
        return 'AI Physiological Insights';
      default:
        return dataType;
    }
  }

  String get purposeDisplay {
    switch (purpose.toLowerCase()) {
      case 'treatment':
        return 'Medical Treatment';
      case 'care_coordination':
        return 'Care Team Coordination';
      case 'ai_recommendation':
        return 'AI Diagnostic Recommendation';
      case 'emergency_access':
        return 'Emergency Medical Access';
      default:
        return purpose;
    }
  }

  String get formattedPeriodStart {
    if (periodStart.isEmpty) return '—';
    return DisplayFormats.date(periodStart, 'en');
  }

  String get formattedPeriodEnd {
    if (periodEnd.isEmpty) return '—';
    return DisplayFormats.date(periodEnd, 'en');
  }

  String get formattedGrantedAt {
    if (grantedAt == null || grantedAt!.isEmpty) return '—';
    final dt = DateTime.tryParse(grantedAt!);
    if (dt == null) return grantedAt!;
    return DisplayFormats.pakistanDateTime(dt, 'en', includeTimezone: true);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'granteeType': granteeType,
      'granteeId': granteeId,
      'dataType': dataType,
      'purpose': purpose,
      'status': status,
      'periodStart': periodStart,
      'periodEnd': periodEnd,
      if (grantedAt != null) 'grantedAt': grantedAt,
      if (withdrawnAt != null) 'withdrawnAt': withdrawnAt,
      if (withdrawnReason != null) 'withdrawnReason': withdrawnReason,
      if (notes != null) 'notes': notes,
      if (grantee != null) 'grantee': grantee!.toJson(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConsentModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          status == other.status &&
          periodEnd == other.periodEnd;

  @override
  int get hashCode => Object.hash(id, status, periodEnd);
}
