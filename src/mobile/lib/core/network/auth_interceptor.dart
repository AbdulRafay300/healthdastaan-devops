import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';

/// Interceptor attaching Bearer token & handling silent 401 token refresh automatically.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this.tokenStorage,
    required this.baseUrl,
    this.onSessionExpired,
    this.onProfileIncomplete,
    this.refreshDio,
  });

  final TokenStorage tokenStorage;
  final String baseUrl;
  final VoidCallback? onSessionExpired;
  final void Function(List<String>)? onProfileIncomplete;
  final Dio? refreshDio;
  Dio? _internalRefreshDio;

  Dio get _client {
    if (refreshDio != null) return refreshDio!;
    return _internalRefreshDio ??= Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }

  bool _isApiEndpoint(RequestOptions options) {
    final uri = options.uri;
    final baseUri = Uri.tryParse(baseUrl);

    if (uri.hasAuthority && baseUri != null && baseUri.hasAuthority) {
      if (uri.host.toLowerCase() != baseUri.host.toLowerCase()) {
        return false;
      }
    }

    final host = uri.host.toLowerCase();
    if (host.contains('r2.cloudflarestorage.com') ||
        host.contains('s3.amazonaws.com') ||
        host.contains('storage.googleapis.com') ||
        host.contains('blob.core.windows.net')) {
      return false;
    }

    return true;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    final isAuthPublicPath =
        path.contains('/auth/login') ||
        path.contains('/auth/refresh') ||
        path.contains('/auth/register') ||
        path.contains('/auth/verify-otp') ||
        path.contains('/auth/resend-otp') ||
        path.contains('/auth/forgot-password') ||
        path.contains('/auth/reset-password');

    final isApiCall = _isApiEndpoint(options);

    if (!isAuthPublicPath && isApiCall) {
      final token = await tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } else if (!isApiCall) {
      options.headers.remove('Authorization');
      options.headers.remove('X-Request-Id');
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final path = err.requestOptions.path;
    final isAuthEndpoint =
        path.contains('/auth/login') ||
        path.contains('/auth/refresh') ||
        path.contains('/auth/register') ||
        path.contains('/auth/verify-otp') ||
        path.contains('/auth/resend-otp') ||
        path.contains('/auth/forgot-password') ||
        path.contains('/auth/reset-password');

    final error = err.response?.data;
    if (!isAuthEndpoint && _isApiEndpoint(err.requestOptions) && error is Map) {
      final code = error['errorCode'];
      if (code == 'PROFILE_INCOMPLETE') {
        final details = error['details'];
        final fields =
            error['missingFields'] ??
            (details is Map ? details['missingFields'] : null);
        onProfileIncomplete?.call(
          fields is List ? fields.whereType<String>().toList() : [],
        );
      }
      if (code == 'SESSION_EXPIRED' || code == 'SESSION_IDLE_TIMEOUT') {
        try {
          await tokenStorage.clearTokens();
          await tokenStorage.clearUserSession();
          await tokenStorage.clearApplicationToken();
        } finally {
          onSessionExpired?.call();
          handler.next(err);
        }
        return;
      }
    }
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;

    // Single silent token refresh attempt on 401 Unauthorized, then logout
    if (err.response?.statusCode == 401 && !isAuthEndpoint && !alreadyRetried) {
      final refreshed = await _attemptTokenRefresh();
      if (refreshed) {
        try {
          final newToken = await tokenStorage.getAccessToken();
          err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
          err.requestOptions.extra['_retried'] = true;

          final response = await _client.request<dynamic>(
            err.requestOptions.path,
            data: err.requestOptions.data,
            queryParameters: err.requestOptions.queryParameters,
            options: Options(
              method: err.requestOptions.method,
              headers: err.requestOptions.headers,
              responseType: err.requestOptions.responseType,
              contentType: err.requestOptions.contentType,
              extra: err.requestOptions.extra,
            ),
          );
          return handler.resolve(response);
        } on Object catch (retryError) {
          if (retryError is DioException) {
            if (retryError.response?.statusCode == 401) {
              await tokenStorage.clearTokens();
              await tokenStorage.clearUserSession();
              onSessionExpired?.call();
            }
            return handler.next(retryError);
          }
        }
      }
    }

    handler.next(err);
  }

  Future<bool> _attemptTokenRefresh() async {
    try {
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final response = await _client.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data != null) {
          final newAccessToken = data['accessToken']?.toString();
          final newRefreshToken = data['refreshToken']?.toString();

          if (newAccessToken != null && newRefreshToken != null) {
            await tokenStorage.saveTokens(
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
            );
            return true;
          }
        }
      }
    } on Object catch (_) {
      // Refresh token expired, revoked, or replay attack detected
      await tokenStorage.clearTokens();
      await tokenStorage.clearUserSession();
      onSessionExpired?.call();
    }
    return false;
  }
}
