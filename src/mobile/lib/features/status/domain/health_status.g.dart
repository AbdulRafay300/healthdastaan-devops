// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HealthStatus _$HealthStatusFromJson(Map<String, dynamic> json) =>
    _HealthStatus(
      status: json['status'] as String,
      backend: json['backend'] as String? ?? 'ok',
      database: json['database'] as String? ?? 'unknown',
      ai: json['ai'] as String? ?? 'unknown',
      timestamp: json['timestamp'] as String?,
      details: json['details'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$HealthStatusToJson(_HealthStatus instance) =>
    <String, dynamic>{
      'status': instance.status,
      'backend': instance.backend,
      'database': instance.database,
      'ai': instance.ai,
      'timestamp': instance.timestamp,
      'details': instance.details,
    };
