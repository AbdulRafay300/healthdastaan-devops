import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:healthdastaan/features/consent/data/models/shared_patient_model.dart';

/// Abstract remote data source for Consent Management and Access Audit Log API endpoints.
abstract class ConsentRemoteDataSource {
  Future<ConsentModel> grantConsent(Map<String, dynamic> body);
  Future<ConsentPaginatedList<ConsentModel>> getMyConsents({
    String? status,
    String? granteeType,
    String? dataType,
    String? purpose,
    int page = 1,
    int limit = 20,
  });
  Future<ConsentModel> withdrawConsent(String id, Map<String, dynamic> body);
  Future<ConsentPaginatedList<ConsentModel>> getReceivedConsents({
    String? status,
    int page = 1,
    int limit = 20,
  });
  Future<ConsentPaginatedList<AccessLogModel>> getAccessLog({
    String? actionCode,
    String? outcome,
    int page = 1,
    int limit = 20,
  });
  Future<List<DirectoryPractitionerModel>> getDirectoryPractitioners({
    String? search,
    String? category,
  });
  Future<List<SharedPatientModel>> getSharedPatients();
  Future<SharedPatientSummaryModel> getSharedPatientSummary(String patientId);
}

/// Concrete implementation connecting to NestJS `/v1/consents` and `/v1/access-log` endpoints.
class ConsentRemoteDataSourceImpl implements ConsentRemoteDataSource {
  ConsentRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ConsentModel> grantConsent(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/consents',
        data: body,
      );
      final rawData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return ConsentModel.fromJson(rawData);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<ConsentPaginatedList<ConsentModel>> getMyConsents({
    String? status,
    String? granteeType,
    String? dataType,
    String? purpose,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (status?.isNotEmpty ?? false) 'status': status,
        if (granteeType?.isNotEmpty ?? false) 'granteeType': granteeType,
        if (dataType?.isNotEmpty ?? false) 'dataType': dataType,
        if (purpose?.isNotEmpty ?? false) 'purpose': purpose,
      };

      final response = await _dio.get<Map<String, dynamic>>(
        '/consents/me',
        queryParameters: queryParameters,
      );

      final rawList = response.data?['data'] as List<dynamic>? ?? [];
      final metaJson = response.data?['meta'] as Map<String, dynamic>? ?? {};

      final items = rawList
          .map((e) => ConsentModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final meta = ConsentMeta.fromJson(metaJson);

      return ConsentPaginatedList<ConsentModel>(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<ConsentModel> withdrawConsent(String id, Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/consents/$id/withdraw',
        data: body,
      );
      final rawData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return ConsentModel.fromJson(rawData);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<ConsentPaginatedList<ConsentModel>> getReceivedConsents({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (status?.isNotEmpty ?? false) 'status': status,
      };

      final response = await _dio.get<Map<String, dynamic>>(
        '/consents/received',
        queryParameters: queryParameters,
      );

      final rawList = response.data?['data'] as List<dynamic>? ?? [];
      final metaJson = response.data?['meta'] as Map<String, dynamic>? ?? {};

      final items = rawList
          .map((e) => ConsentModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final meta = ConsentMeta.fromJson(metaJson);

      return ConsentPaginatedList<ConsentModel>(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<ConsentPaginatedList<AccessLogModel>> getAccessLog({
    String? actionCode,
    String? outcome,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (actionCode?.isNotEmpty ?? false) 'actionCode': actionCode,
        if (outcome?.isNotEmpty ?? false) 'outcome': outcome,
      };

      final response = await _dio.get<Map<String, dynamic>>(
        '/access-log/me',
        queryParameters: queryParameters,
      );

      final rawList = response.data?['data'] as List<dynamic>? ?? [];
      final metaJson = response.data?['meta'] as Map<String, dynamic>? ?? {};

      final items = rawList
          .map((e) => AccessLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final meta = ConsentMeta.fromJson(metaJson);

      return ConsentPaginatedList<AccessLogModel>(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<List<DirectoryPractitionerModel>> getDirectoryPractitioners({
    String? search,
    String? category,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/directory/practitioners',
        queryParameters: {
          if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
          if (category?.trim().isNotEmpty ?? false) 'category': category!.trim(),
        },
      );
      final rawList = response.data?['data'] as List<dynamic>? ?? [];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(DirectoryPractitionerModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<List<SharedPatientModel>> getSharedPatients() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/shared/patients');
      final rawList = response.data?['data'] as List<dynamic>? ?? [];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(SharedPatientModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  @override
  Future<SharedPatientSummaryModel> getSharedPatientSummary(String patientId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/shared/patients/$patientId/summary',
      );
      final rawData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return SharedPatientSummaryModel.fromJson(rawData);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }
}

/// Provider for [ConsentRemoteDataSource].
final consentRemoteDataSourceProvider = Provider<ConsentRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return ConsentRemoteDataSourceImpl(dio);
});
