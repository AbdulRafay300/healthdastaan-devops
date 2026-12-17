import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_status.freezed.dart';
part 'health_status.g.dart';

/// Domain model representing backend, database, and AI service health status.
@freezed
abstract class HealthStatus with _$HealthStatus {
  const factory HealthStatus({
    required String status,
    @Default('ok') String backend,
    @Default('unknown') String database,
    @Default('unknown') String ai,
    String? timestamp,
    Map<String, dynamic>? details,
  }) = _HealthStatus;

  const HealthStatus._();

  /// Flexible parser supporting both flat JSON and NestJS Terminus health check format.
  factory HealthStatus.fromApiResponse(Map<String, dynamic> json) {
    // If standard NestJS Terminus format: { status: "ok", info: { database: { status: "up" }, ai: { status: "up" } } }
    final info = json['info'] as Map<String, dynamic>?;
    final details = json['details'] as Map<String, dynamic>?;

    String extractServiceStatus(String key) {
      if (json[key] is String) {
        return json[key] as String;
      }
      final source = info ?? details;
      if (source != null && source[key] is Map<String, dynamic>) {
        final subMap = source[key] as Map<String, dynamic>;
        return subMap['status']?.toString() ?? 'unknown';
      }
      return 'unknown';
    }

    final globalStatus = json['status']?.toString() ?? 'ok';
    final rawDb = extractServiceStatus('database');
    final dbStatus = rawDb != 'unknown' ? rawDb : extractServiceStatus('db');
    final aiStatus = extractServiceStatus('ai');
    final backendStatus = json['backend']?.toString() ?? globalStatus;

    return HealthStatus(
      status: globalStatus,
      backend: backendStatus,
      database: dbStatus,
      ai: aiStatus,
      timestamp: json['timestamp']?.toString() ?? DateTime.now().toIso8601String(),
      details: json,
    );
  }

  factory HealthStatus.fromJson(Map<String, dynamic> json) => _$HealthStatusFromJson(json);

  bool get isBackendOk => backend.toLowerCase() == 'ok' || status.toLowerCase() == 'ok';

  bool get isDatabaseOk =>
      database.toLowerCase() == 'ok' || database.toLowerCase() == 'up';

  bool get isAiOk =>
      ai.toLowerCase() == 'ok' || ai.toLowerCase() == 'up';

  bool get isAllHealthy => isBackendOk && isDatabaseOk && isAiOk;
}
