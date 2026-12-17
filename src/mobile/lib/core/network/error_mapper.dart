import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:healthdastaan/core/error/app_exception.dart';

/// Maps DioExceptions and generic errors into typed [AppException] instances.
class ErrorMapper {
  const ErrorMapper._();

  /// Converts a [DioException] into a domain-level [AppException].
  static AppException fromDioException(DioException dioException) {
    final response = dioException.response;
    final statusCode = response?.statusCode;

    // Check request ID from response header or request options
    final headerRequestId =
        response?.headers.value('x-request-id') ??
        dioException.requestOptions.headers['X-Request-Id']?.toString();

    // Check if backend returned structured JSON error:
    // { statusCode, errorCode, message, requestId }
    dynamic rawData = response?.data;
    if (rawData is List<int> && rawData.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(rawData));
        if (decoded is Map<String, dynamic>) {
          rawData = decoded;
        }
      } on FormatException catch (_) {
        // Non-JSON binary payload (leave rawData untouched).
      }
    }
    final data = rawData;
    if (data is Map<String, dynamic>) {
      final parsedStatusCode =
          (data['statusCode'] as num?)?.toInt() ?? statusCode;
      final parsedErrorCode = data['errorCode']?.toString() ?? 'API_ERROR';
      final dynamic rawMessage =
          data['message'] ?? data['error'] ?? data['details'] ?? data['reason'];
      final message = switch (rawMessage) {
        final List<dynamic> list => list.map((e) => e.toString()).join(', '),
        final String str => str,
        final Map<String, dynamic> map =>
          map.entries.map((e) => '${e.key}: ${e.value}').join(', '),
        null => response?.statusMessage ?? 'An unexpected error occurred.',
        _ => rawMessage.toString(),
      };
      final requestId = data['requestId']?.toString() ?? headerRequestId;

      switch (parsedStatusCode) {
        case 401:
          return UnauthorizedException(
            message: message,
            statusCode: parsedStatusCode,
            errorCode: parsedErrorCode,
            requestId: requestId,
          );
        case 403:
          return ForbiddenException(
            message: message,
            statusCode: parsedStatusCode,
            errorCode: parsedErrorCode,
            requestId: requestId,
          );
        case 404:
          return NotFoundException(
            message: message,
            statusCode: parsedStatusCode,
            errorCode: parsedErrorCode,
            requestId: requestId,
          );
        case 503:
          return ServiceUnavailableException(
            message: message,
            statusCode: parsedStatusCode,
            errorCode: parsedErrorCode,
            requestId: requestId,
          );
        default:
          if (parsedStatusCode != null && parsedStatusCode >= 500) {
            return ServerException(
              message: message,
              statusCode: parsedStatusCode,
              errorCode: parsedErrorCode,
              requestId: requestId,
            );
          }
          return ApiException(
            message: message,
            statusCode: parsedStatusCode,
            errorCode: parsedErrorCode,
            requestId: requestId,
            details: data['errors'] ?? data['details'],
          );
      }
    }

    // Handle connection/transport level errors
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkException(
          message: 'Connection timed out. Please try again.',
          errorCode: 'REQUEST_TIMEOUT',
          statusCode: statusCode,
          requestId: headerRequestId,
        );
      case DioExceptionType.connectionError:
        return NetworkException(
          message:
              'Cannot connect to backend server. Check your network or server status.',
          errorCode: 'SERVER_UNREACHABLE',
          statusCode: statusCode,
          requestId: headerRequestId,
        );
      case DioExceptionType.cancel:
        return NetworkException(
          message: 'Request was cancelled.',
          statusCode: statusCode,
          requestId: headerRequestId,
        );
      case DioExceptionType.badResponse:
        final status = statusCode ?? 500;
        final msg = response?.statusMessage ?? 'Server returned error $status';
        if (status == 401) {
          return UnauthorizedException(
            message: msg,
            statusCode: status,
            requestId: headerRequestId,
          );
        }
        if (status == 403) {
          return ForbiddenException(
            message: msg,
            statusCode: status,
            requestId: headerRequestId,
          );
        }
        if (status == 404) {
          return NotFoundException(
            message: msg,
            statusCode: status,
            requestId: headerRequestId,
          );
        }
        if (status == 503) {
          return ServiceUnavailableException(
            message: msg,
            statusCode: status,
            requestId: headerRequestId,
          );
        }
        if (status >= 500) {
          return ServerException(
            message: msg,
            statusCode: status,
            requestId: headerRequestId,
          );
        }
        return ApiException(
          message: msg,
          statusCode: status,
          requestId: headerRequestId,
        );
      case DioExceptionType.badCertificate:
        return NetworkException(
          message: 'SSL certificate validation failed.',
          statusCode: statusCode,
          requestId: headerRequestId,
        );
      case DioExceptionType.unknown:
        return UnknownException(
          message:
              dioException.message ?? 'An unexpected network error occurred.',
          statusCode: statusCode,
          requestId: headerRequestId,
          cause: dioException.error,
        );
    }
  }

  /// Converts any object into an [AppException].
  static AppException fromObject(Object error) {
    if (error is AppException) {
      return error;
    }
    if (error is DioException) {
      return fromDioException(error);
    }
    return UnknownException(
      message: error.toString(),
      cause: error,
    );
  }
}
