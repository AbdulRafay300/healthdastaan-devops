import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';

void main() {
  group('ErrorMapper', () {
    final requestOptions = RequestOptions(path: '/test');

    test('maps 401 response to UnauthorizedException', () {
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 401,
          data: {
            'statusCode': 401,
            'errorCode': 'UNAUTHORIZED',
            'message': 'Token expired',
            'requestId': 'req-401',
          },
        ),
      );

      final exception = ErrorMapper.fromDioException(dioException);

      expect(exception, isA<UnauthorizedException>());
      expect(exception.statusCode, 401);
      expect(exception.errorCode, 'UNAUTHORIZED');
      expect(exception.message, 'Token expired');
      expect(exception.requestId, 'req-401');
    });

    test('maps 403 response to ForbiddenException', () {
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 403,
          data: {
            'statusCode': 403,
            'errorCode': 'FORBIDDEN',
            'message': 'Insufficient permissions',
            'requestId': 'req-403',
          },
        ),
      );

      final exception = ErrorMapper.fromDioException(dioException);

      expect(exception, isA<ForbiddenException>());
      expect(exception.statusCode, 403);
      expect(exception.errorCode, 'FORBIDDEN');
    });

    test('maps 404 response to NotFoundException', () {
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 404,
          data: {
            'statusCode': 404,
            'errorCode': 'NOT_FOUND',
            'message': 'Resource not found',
            'requestId': 'req-404',
          },
        ),
      );

      final exception = ErrorMapper.fromDioException(dioException);

      expect(exception, isA<NotFoundException>());
      expect(exception.statusCode, 404);
      expect(exception.errorCode, 'NOT_FOUND');
    });

    test('maps 500 response to ServerException', () {
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 500,
          data: {
            'statusCode': 500,
            'errorCode': 'INTERNAL_ERROR',
            'message': 'Database failure',
            'requestId': 'req-500',
          },
        ),
      );

      final exception = ErrorMapper.fromDioException(dioException);

      expect(exception, isA<ServerException>());
      expect(exception.statusCode, 500);
      expect(exception.errorCode, 'INTERNAL_ERROR');
    });

    test('maps validation list message into formatted string', () {
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 400,
          data: {
            'statusCode': 400,
            'errorCode': 'VALIDATION_FAILED',
            'message': ['email is invalid', 'password is too short'],
            'requestId': 'req-400',
          },
        ),
      );

      final exception = ErrorMapper.fromDioException(dioException);

      expect(exception, isA<ApiException>());
      expect(exception.message, 'email is invalid, password is too short');
    });

    test('maps connection timeout to NetworkException', () {
      final dioException = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionTimeout,
      );

      final exception = ErrorMapper.fromDioException(dioException);

      expect(exception, isA<NetworkException>());
      expect(exception.errorCode, 'REQUEST_TIMEOUT');
    });

    test('maps connection error to NetworkException', () {
      final dioException = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionError,
      );

      final exception = ErrorMapper.fromDioException(dioException);

      expect(exception, isA<NetworkException>());
    });

    test('maps generic non-dio exception to UnknownException', () {
      final exception = ErrorMapper.fromObject(
        const FormatException('Corrupt data'),
      );

      expect(exception, isA<UnknownException>());
      expect(exception.message, contains('Corrupt data'));
    });

    test('maps 503 response to ServiceUnavailableException', () {
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 503,
          data: {
            'statusCode': 503,
            'errorCode': 'SERVICE_UNAVAILABLE',
            'message':
                'Feature auth.login is currently disabled for maintenance',
            'requestId': 'req-503',
          },
        ),
      );

      final exception = ErrorMapper.fromDioException(dioException);

      expect(exception, isA<ServiceUnavailableException>());
      expect(exception.statusCode, 503);
      expect(exception.errorCode, 'SERVICE_UNAVAILABLE');
      expect(exception.message, contains('maintenance'));
    });

    test(
      'decodes UTF-8 JSON error payloads returned as raw bytes on binary endpoints',
      () {
        final rawBytes = utf8.encode(
          jsonEncode({
            'statusCode': 403,
            'errorCode': 'FORBIDDEN',
            'message': 'Consent required',
            'requestId': 'req-bytes-403',
          }),
        );
        final dioException = DioException(
          requestOptions: requestOptions,
          response: Response<List<int>>(
            requestOptions: requestOptions,
            statusCode: 403,
            data: rawBytes,
          ),
        );

        final exception = ErrorMapper.fromDioException(dioException);

        expect(exception, isA<ForbiddenException>());
        expect(exception.statusCode, 403);
        expect(exception.errorCode, 'FORBIDDEN');
        expect(exception.message, 'Consent required');
      },
    );

    test(
      'preserves M7-1 appointment error codes from 409 and 400 responses',
      () {
        for (final entry in <String, int>{
          'SLOT_OVERLAP': 409,
          'SLOT_ALREADY_BOOKED': 409,
          'APPOINTMENT_NOT_CANCELLABLE': 400,
          'APPOINTMENT_NOT_COMPLETABLE': 400,
        }.entries) {
          final dioException = DioException(
            requestOptions: requestOptions,
            response: Response(
              requestOptions: requestOptions,
              statusCode: entry.value,
              data: {
                'statusCode': entry.value,
                'errorCode': entry.key,
                'message': 'Backend message',
                'requestId': 'req-${entry.key}',
              },
            ),
          );
          final exception = ErrorMapper.fromDioException(dioException);
          expect(exception, isA<ApiException>());
          expect(exception.statusCode, entry.value);
          expect(exception.errorCode, entry.key);
        }
      },
    );
  });
}
