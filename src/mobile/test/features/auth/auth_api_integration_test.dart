import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/auth/data/auth_remote_data_source.dart';
import 'package:healthdastaan/features/auth/data/auth_repository_impl.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockDio mockDio;
  late MockTokenStorage mockTokenStorage;
  late AuthRemoteDataSource remoteDataSource;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockDio = MockDio();
    mockTokenStorage = MockTokenStorage();
    remoteDataSource = AuthRemoteDataSourceImpl(dio: mockDio);
    repository = AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      tokenStorage: mockTokenStorage,
    );
  });

  const testUser = UserEntity(
    id: 'user_pat_101',
    givenName: 'Fatima',
    familyName: 'Khan',
    email: 'fatima.khan@example.com',
    phoneNumber: '+923001234567',
    cnic: '42101-1234567-1',
  );

  group('API Flow 1: Patient Registration (POST /auth/register/patient)', () {
    test(
      'sends registration payload and parses generated userId on success',
      () async {
        when(
          () => mockDio.post<Map<String, dynamic>>(
            '/auth/register/patient',
            data: any(named: 'data'),
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/auth/register/patient'),
            statusCode: 201,
            data: {
              'userId': 'user_pat_101',
              'message':
                  'Account created successfully. Please verify your identity.',
            },
          ),
        );

        final userId = await repository.registerPatient(
          password: 'ClinicalPass123!',
          givenName: 'Fatima',
          familyName: 'Khan',
          email: 'fatima.khan@example.com',
          phone: '+923001234567',
          cnic: '42101-1234567-1',
          dob: '1998-05-15',
          gender: 'female',
        );

        expect(userId, 'user_pat_101');
        verify(
          () => mockDio.post<Map<String, dynamic>>(
            '/auth/register/patient',
            data: any(named: 'data'),
          ),
        ).called(1);
      },
    );

    test('throws ApiException on 409 Conflict (Duplicate Account)', () async {
      final reqOptions = RequestOptions(path: '/auth/register/patient');
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/register/patient',
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: reqOptions,
          response: Response(
            requestOptions: reqOptions,
            statusCode: 409,
            data: {
              'statusCode': 409,
              'errorCode': 'ACCOUNT_ALREADY_EXISTS',
              'message':
                  'A patient with this mobile number or email already exists.',
            },
          ),
        ),
      );

      expect(
        () => repository.registerPatient(
          password: 'ClinicalPass123!',
          givenName: 'Fatima',
          familyName: 'Khan',
          email: 'fatima.khan@example.com',
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'A patient with this mobile number or email already exists.',
          ),
        ),
      );
    });
  });

  group('API Flow 2: Verify OTP (POST /auth/verify-otp)', () {
    test('verifies 6-digit OTP code successfully', () async {
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/verify-otp',
          data: {
            'identifier': 'user_pat_101',
            'code': '123456',
            'purpose': 'verify_account',
            'channel': 'phone',
          },
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/auth/verify-otp'),
          statusCode: 200,
          data: {'message': 'Account verified successfully'},
        ),
      );

      await expectLater(
        repository.verifyOtp(userId: 'user_pat_101', code: '123456'),
        completes,
      );
    });

    test('throws ApiException when OTP is invalid or expired', () async {
      final reqOptions = RequestOptions(path: '/auth/verify-otp');
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/verify-otp',
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: reqOptions,
          response: Response(
            requestOptions: reqOptions,
            statusCode: 400,
            data: {
              'statusCode': 400,
              'errorCode': 'INVALID_OTP',
              'message':
                  'The verification code entered is invalid or has expired.',
            },
          ),
        ),
      );

      expect(
        () => repository.verifyOtp(userId: 'user_pat_101', code: '999999'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'The verification code entered is invalid or has expired.',
          ),
        ),
      );
    });
  });

  group('API Flow 3: Resend OTP (POST /auth/resend-otp)', () {
    test('resends 6-digit verification code successfully', () async {
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/resend-otp',
          data: {
            'identifier': 'user_pat_101',
            'purpose': 'verify_account',
            'channel': 'phone',
          },
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/auth/resend-otp'),
          statusCode: 200,
          data: {'message': 'Verification code resent successfully.'},
        ),
      );

      await expectLater(
        repository.resendOtp(userId: 'user_pat_101'),
        completes,
      );
    });
  });

  group('API Flow 4: Login (POST /auth/login)', () {
    test(
      'authenticates with identifier and password, saves token pair to secure storage',
      () async {
        when(
          () => mockDio.post<Map<String, dynamic>>(
            '/auth/login',
            data: {
              'identifier': 'fatima.khan@example.com',
              'password': 'ClinicalPass123!',
              'portal': 'mobile',
              'platform': 'android',
            },
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/auth/login'),
            statusCode: 200,
            data: {
              'accessToken': 'jwt_access_token_15m',
              'refreshToken': 'uuid_refresh_token_7d',
              'user': testUser.toJson(),
            },
          ),
        );

        when(
          () => mockTokenStorage.saveTokens(
            accessToken: 'jwt_access_token_15m',
            refreshToken: 'uuid_refresh_token_7d',
          ),
        ).thenAnswer((_) async {});

        when(
          () => mockTokenStorage.saveUserSession(any()),
        ).thenAnswer((_) async {});

        final user = await repository.login(
          identifier: 'fatima.khan@example.com',
          password: 'ClinicalPass123!',
        );

        expect(user.id, 'user_pat_101');
        expect(user.fullName, 'Fatima Khan');
        verify(
          () => mockTokenStorage.saveTokens(
            accessToken: 'jwt_access_token_15m',
            refreshToken: 'uuid_refresh_token_7d',
          ),
        ).called(1);
        verify(() => mockTokenStorage.saveUserSession(any())).called(1);
      },
    );

    test('throws UnauthorizedException when credentials are wrong', () async {
      final reqOptions = RequestOptions(path: '/auth/login');
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/login',
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: reqOptions,
          response: Response(
            requestOptions: reqOptions,
            statusCode: 401,
            data: {
              'statusCode': 401,
              'errorCode': 'INVALID_CREDENTIALS',
              'message': 'Invalid identifier or password.',
            },
          ),
        ),
      );

      expect(
        () => repository.login(
          identifier: 'fatima.khan@example.com',
          password: 'wrong_password',
        ),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('throws ApiException on Account Lockout (5 bad attempts)', () async {
      final reqOptions = RequestOptions(path: '/auth/login');
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/login',
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: reqOptions,
          response: Response(
            requestOptions: reqOptions,
            statusCode: 423,
            data: {
              'statusCode': 423,
              'errorCode': 'ACCOUNT_LOCKED',
              'message':
                  'Account is temporarily locked due to 5 failed attempts. Please wait 15 minutes.',
            },
          ),
        ),
      );

      expect(
        () => repository.login(
          identifier: 'fatima.khan@example.com',
          password: 'wrong_password',
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('temporarily locked'),
          ),
        ),
      );
    });
  });

  group('API Flow 5: Get Profile (GET /auth/me)', () {
    test('fetches user profile data from /auth/me', () async {
      when(() => mockDio.get<Map<String, dynamic>>('/auth/me')).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/auth/me'),
          statusCode: 200,
          data: testUser.toJson(),
        ),
      );

      when(
        () => mockTokenStorage.saveUserSession(any()),
      ).thenAnswer((_) async {});

      final profile = await repository.getProfile();
      expect(profile.id, 'user_pat_101');
      expect(profile.givenName, 'Fatima');
      verify(() => mockTokenStorage.saveUserSession(any())).called(1);
    });
  });

  group('API Flow 6: Logout (POST /auth/logout)', () {
    test(
      'revokes refresh token and clears all tokens and session from storage',
      () async {
        when(
          () => mockTokenStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'uuid_refresh_token_7d');

        when(
          () => mockDio.post<Map<String, dynamic>>(
            '/auth/logout',
            data: {'refreshToken': 'uuid_refresh_token_7d'},
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/auth/logout'),
            statusCode: 200,
            data: {'message': 'Logged out successfully.'},
          ),
        );

        when(() => mockTokenStorage.clearTokens()).thenAnswer((_) async {});
        when(
          () => mockTokenStorage.clearUserSession(),
        ).thenAnswer((_) async {});

        await repository.logout();

        verify(
          () => mockDio.post<Map<String, dynamic>>(
            '/auth/logout',
            data: {'refreshToken': 'uuid_refresh_token_7d'},
          ),
        ).called(1);
        verify(() => mockTokenStorage.clearTokens()).called(1);
        verify(() => mockTokenStorage.clearUserSession()).called(1);
      },
    );
  });

  group('API Flow 7: Forgot & Reset Password', () {
    test('sends forgot password request successfully', () async {
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/forgot-password',
          data: {'identifier': 'fatima.khan@example.com'},
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/auth/forgot-password'),
          statusCode: 200,
          data: {
            'message': 'If an account exists, a reset code has been sent.',
          },
        ),
      );

      final msg = await repository.forgotPassword(
        identifier: 'fatima.khan@example.com',
      );

      expect(msg, isEmpty);
      verify(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/forgot-password',
          data: {'identifier': 'fatima.khan@example.com'},
        ),
      ).called(1);
    });

    test('resets password with 6-digit OTP successfully', () async {
      const uid = '11111111-1111-4111-8111-111111111111';
      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/auth/reset-password',
          data: {
            'userId': uid,
            'code': '123456',
            'newPassword': 'NewClinicalPassword123!',
          },
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/auth/reset-password'),
          statusCode: 200,
          data: {'message': 'Password reset successful.'},
        ),
      );

      await expectLater(
        repository.resetPassword(
          userId: uid,
          code: '123456',
          newPassword: 'NewClinicalPassword123!',
        ),
        completes,
      );
    });
  });
}
