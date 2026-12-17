import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/features/status/domain/health_status.dart';

/// Abstract contract for fetching system health status.
abstract class HealthRepository {
  Future<HealthStatus> checkHealth();
}

/// Concrete implementation of [HealthRepository] calling GET /v1/health.
class HealthRepositoryImpl implements HealthRepository {
  HealthRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<HealthStatus> checkHealth() async {
    try {
      final response = await _dio.get<dynamic>('/health');
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return HealthStatus.fromApiResponse(data);
      }
      return HealthStatus.fromApiResponse({
        'status': 'ok',
        'backend': 'ok',
        'database': 'unknown',
        'ai': 'unknown',
      });
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }
}

/// Riverpod provider for [HealthRepository].
final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return HealthRepositoryImpl(dio);
});
