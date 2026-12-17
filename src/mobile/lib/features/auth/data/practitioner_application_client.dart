import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/core/network/request_id_interceptor.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/core/widgets/clinical_file_picker.dart';

class PractitionerApplicationClient {
  PractitionerApplicationClient(this._dio, this._storage, this._api);
  final Dio _dio;
  final TokenStorage _storage;
  final Uri _api;
  static final _credentialPath = RegExp(
    r'^/v1/practitioners/me/credentials/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static bool allows(String method, String path) => switch ((method, path)) {
    ('GET', '/v1/practitioners/me/application') ||
    ('POST', '/v1/practitioners/me/credentials') ||
    ('POST', '/v1/practitioners/me/application/resubmit') => true,
    ('DELETE', _) => _credentialPath.stringMatch(path) == path,
    _ => false,
  };

  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Object? data,
    ProgressCallback? onProgress,
  }) async {
    if (kIsWeb || !allows(method, path)) {
      throw const ForbiddenException(message: 'Application operation denied.');
    }
    final token = await _storage.getApplicationToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(message: 'Sign in to continue.');
    }
    try {
      final response = await _dio.requestUri<Map<String, dynamic>>(
        _api.replace(path: path),
        data: data,
        options: Options(
          method: method,
          followRedirects: false,
          headers: {'Authorization': 'Bearer $token'},
        ),
        onSendProgress: onProgress,
      );
      final payload = response.data?['data'];
      if (payload is! Map<String, dynamic>) {
        throw const ApiException(message: 'Invalid application response.');
      }
      return payload;
    } on DioException catch (error) {
      final mapped = ErrorMapper.fromDioException(error);
      if (mapped.statusCode == 401 ||
          mapped.errorCode == 'ACCOUNT_SUSPENDED' ||
          mapped.errorCode == 'ACCOUNT_LOCKED') {
        await _storage.clearApplicationToken();
      }
      throw mapped;
    }
  }
}

final practitionerApplicationClientProvider =
    Provider<PractitionerApplicationClient>((ref) {
      final config = ref.watch(appConfigProvider);
      final base = Uri.parse(config.apiBaseUrl);
      final local =
          config.isDev &&
          (base.host == '10.0.2.2' || base.host == 'localhost') &&
          base.port == 3000;
      if (base.host.isEmpty ||
          base.userInfo.isNotEmpty ||
          base.hasQuery ||
          base.hasFragment ||
          (base.scheme != 'https' && !(local && base.scheme == 'http'))) {
        throw StateError('Invalid application API origin.');
      }
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      )..interceptors.add(RequestIdInterceptor());
      ref.onDispose(() => dio.close(force: true));
      return PractitionerApplicationClient(
        dio,
        ref.watch(tokenStorageProvider),
        base,
      );
    });

class PractitionerApplicationRepository {
  PractitionerApplicationRepository(this._client, this._storage);

  final PractitionerApplicationClient _client;
  final TokenStorage _storage;

  static const _statusPath = '/v1/practitioners/me/application';
  static const _credentialsPath = '/v1/practitioners/me/credentials';

  Future<Map<String, dynamic>> status() => _client.request('GET', _statusPath);

  Future<void> upload(
    String type,
    ClinicalFile file, {
    ProgressCallback? onProgress,
  }) async {
    await _client.request(
      'POST',
      _credentialsPath,
      data: FormData.fromMap({'docType': type, 'file': file.toMultipart()}),
      onProgress: onProgress,
    );
  }

  Future<void> delete(String id) async {
    await _client.request('DELETE', '$_credentialsPath/$id');
  }

  Future<void> resubmit() async {
    await _client.request(
      'POST',
      '$_statusPath/resubmit',
      data: <String, Object>{},
    );
  }

  Future<void> leave() => _storage.clearApplicationToken();
}

final practitionerApplicationRepositoryProvider =
    Provider<PractitionerApplicationRepository>(
      (ref) => PractitionerApplicationRepository(
        ref.watch(practitionerApplicationClientProvider),
        ref.watch(tokenStorageProvider),
      ),
    );
