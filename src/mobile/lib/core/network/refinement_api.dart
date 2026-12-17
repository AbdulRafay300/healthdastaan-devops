import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';

final refinementApiProvider = Provider<RefinementApi>(
  (ref) => RefinementApi(ref.watch(dioProvider)),
);

final publicFeaturesProvider = FutureProvider<Map<String, bool>>((ref) async {
  final data = await ref.watch(refinementApiProvider).request('/features');
  return {
    if (data is List)
      for (final flag in data.whereType<Map<String, dynamic>>())
        if (flag['key'] is String && flag['enabled'] is bool)
          (flag['key'] as String): flag['enabled'] as bool,
  };
}, retry: (_, _) => null);

/// Uses the same authenticated gateway and error mapping as the existing repositories.
class RefinementApi {
  const RefinementApi(this._dio);

  final Dio _dio;

  Future<Object?> request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(method: method),
      );
      final data = response.data;
      if (data is Map<String, dynamic> && data['success'] == true) {
        return data['data'];
      }
      return data;
    } on DioException catch (error) {
      // The identity response never enters shared error or application state.
      if (path == '/me/identity/reveal') {
        final mapped = ErrorMapper.fromDioException(error);
        throw ApiException(
          message: 'Identity re-confirmation failed.',
          errorCode: mapped.errorCode,
          statusCode: mapped.statusCode,
          requestId: mapped.requestId,
        );
      }
      throw ErrorMapper.fromDioException(error);
    }
  }

  Future<String?> revealCnic(String password) async {
    final result = await request(
      '/me/identity/reveal',
      method: 'POST',
      body: {
        'currentPassword': password,
      },
    );
    if (result is! Map<String, dynamic> || result['identityType'] != 'cnic') {
      return null;
    }
    final value = result['value'];
    return value is String &&
            RegExp(r'^(\d{13}|\d{5}-\d{7}-\d)$').hasMatch(value)
        ? value
        : null;
  }
}
