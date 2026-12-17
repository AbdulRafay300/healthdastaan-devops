import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/network/auth_interceptor.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:mocktail/mocktail.dart';

class MockTokenStorage extends Mock implements TokenStorage {}
class MockDio extends Mock implements Dio {}

class TestErrorHandler extends ErrorInterceptorHandler {
  DioException? forwardedError;
  Response<dynamic>? resolvedResponse;

  @override
  void next(DioException err) {
    forwardedError = err;
  }

  @override
  void resolve(Response<dynamic> response) {
    resolvedResponse = response;
  }
}

void main() {
  late MockTokenStorage mockTokenStorage;
  late MockDio mockRefreshDio;
  late AuthInterceptor interceptor;

  setUp(() {
    mockTokenStorage = MockTokenStorage();
    mockRefreshDio = MockDio();
    interceptor = AuthInterceptor(
      tokenStorage: mockTokenStorage,
      baseUrl: 'http://10.0.2.2:3000/v1',
      refreshDio: mockRefreshDio,
    );
  });

  group('AuthInterceptor.onRequest', () {
    test('attaches Authorization header when accessToken exists for non-auth paths', () async {
      when(() => mockTokenStorage.getAccessToken())
          .thenAnswer((_) async => 'valid_access_token_123');

      final options = RequestOptions(path: '/phr/records');
      await interceptor.onRequest(options, RequestInterceptorHandler());

      expect(options.headers['Authorization'], 'Bearer valid_access_token_123');
    });

    test('does not attach Authorization header for public auth routes', () async {
      when(() => mockTokenStorage.getAccessToken())
          .thenAnswer((_) async => 'valid_access_token_123');

      final options = RequestOptions(path: '/auth/login');
      await interceptor.onRequest(options, RequestInterceptorHandler());

      expect(options.headers['Authorization'], isNull);
      verifyNever(() => mockTokenStorage.getAccessToken());
    });
  });

  group('AuthInterceptor.onError (Silent Refresh)', () {
    test('attempts token refresh on 401 and retries original request', () async {
      when(() => mockTokenStorage.getRefreshToken())
          .thenAnswer((_) async => 'valid_refresh_token_7d');
      when(() => mockTokenStorage.getAccessToken())
          .thenAnswer((_) async => 'new_access_token_456');
      when(
        () => mockTokenStorage.saveTokens(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => mockRefreshDio.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: {'refreshToken': 'valid_refresh_token_7d'},
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          statusCode: 200,
          data: {
            'accessToken': 'new_access_token_456',
            'refreshToken': 'new_refresh_token_rotated',
          },
        ),
      );

      when(
        () => mockRefreshDio.request<dynamic>(
          any(),
          data: any(named: 'data'),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/phr/records'),
          statusCode: 200,
          data: {'records': <dynamic>[]},
        ),
      );

      final reqOptions = RequestOptions(path: '/phr/records');
      final dioException = DioException(
        requestOptions: reqOptions,
        response: Response(
          requestOptions: reqOptions,
          statusCode: 401,
        ),
      );

      final handler = TestErrorHandler();
      await interceptor.onError(dioException, handler);

      verify(
        () => mockTokenStorage.saveTokens(
          accessToken: 'new_access_token_456',
          refreshToken: 'new_refresh_token_rotated',
        ),
      ).called(1);
      expect(handler.resolvedResponse?.statusCode, 200);
    });

    test('clears storage and triggers onSessionExpired when refresh token fails', () async {
      var sessionExpiredCalled = false;
      final interceptorWithCallback = AuthInterceptor(
        tokenStorage: mockTokenStorage,
        baseUrl: 'http://10.0.2.2:3000/v1',
        refreshDio: mockRefreshDio,
        onSessionExpired: () => sessionExpiredCalled = true,
      );

      when(() => mockTokenStorage.getRefreshToken())
          .thenAnswer((_) async => 'expired_refresh_token');
      when(() => mockTokenStorage.clearTokens()).thenAnswer((_) async {});
      when(() => mockTokenStorage.clearUserSession()).thenAnswer((_) async {});

      when(
        () => mockRefreshDio.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/refresh'),
            statusCode: 401,
          ),
        ),
      );

      final reqOptions = RequestOptions(path: '/phr/records');
      final dioException = DioException(
        requestOptions: reqOptions,
        response: Response(
          requestOptions: reqOptions,
          statusCode: 401,
        ),
      );

      final handler = TestErrorHandler();
      await interceptorWithCallback.onError(dioException, handler);

      verify(() => mockTokenStorage.clearTokens()).called(1);
      verify(() => mockTokenStorage.clearUserSession()).called(1);
      expect(sessionExpiredCalled, isTrue);
      expect(handler.forwardedError, dioException);
    });
  });
}
