import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/auth/data/auth_remote_data_source.dart';
import 'package:healthdastaan/features/auth/data/auth_repository_impl.dart';
import 'package:healthdastaan/features/auth/data/models/auth_response_dto.dart';
import 'package:healthdastaan/features/auth/data/models/register_patient_request.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockTokenStorage mockTokenStorage;
  late AuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const RegisterPatientRequest(
        password: 'Password123!',
        givenName: 'Fatima',
        familyName: 'Khan',
      ),
    );
  });

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockTokenStorage = MockTokenStorage();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      tokenStorage: mockTokenStorage,
    );
  });

  const testUser = UserEntity(
    id: 'user_123',
    givenName: 'Fatima',
    familyName: 'Khan',
    email: 'fatima@example.com',
    phoneNumber: '+923001234567',
  );

  group('AuthRepository.login', () {
    test(
      'authenticates, stores tokens and user session, returns user',
      () async {
        when(
          () => mockRemoteDataSource.login(
            identifier: 'fatima@example.com',
            password: 'Password123!',
            deviceToken: any(named: 'deviceToken'),
          ),
        ).thenAnswer(
          (_) async => const AuthResponseDto(
            accessToken: 'access_jwt_123',
            refreshToken: 'refresh_uuid_7d',
            user: testUser,
          ),
        );

        when(
          () => mockTokenStorage.saveTokens(
            accessToken: 'access_jwt_123',
            refreshToken: 'refresh_uuid_7d',
          ),
        ).thenAnswer((_) async {});

        when(
          () => mockTokenStorage.saveUserSession(any()),
        ).thenAnswer((_) async {});

        final user = await repository.login(
          identifier: 'fatima@example.com',
          password: 'Password123!',
        );

        expect(user.id, 'user_123');
        expect(user.fullName, 'Fatima Khan');
        verify(
          () => mockTokenStorage.saveTokens(
            accessToken: 'access_jwt_123',
            refreshToken: 'refresh_uuid_7d',
          ),
        ).called(1);
        verify(() => mockTokenStorage.saveUserSession(any())).called(1);
      },
    );
  });

  group('AuthRepository.registerPatient', () {
    test('sends registration payload and returns userId', () async {
      when(
        () => mockRemoteDataSource.registerPatient(any()),
      ).thenAnswer((_) async => 'generated_user_id_888');

      final userId = await repository.registerPatient(
        password: 'Password123!',
        givenName: 'Fatima',
        familyName: 'Khan',
        email: 'fatima@example.com',
      );

      expect(userId, 'generated_user_id_888');
      verify(() => mockRemoteDataSource.registerPatient(any())).called(1);
    });
  });

  group('AuthRepository.verifyOtp', () {
    test('delegates OTP verification to remote data source', () async {
      when(
        () => mockRemoteDataSource.verifyOtp(
          userId: 'user_123',
          code: '123456',
        ),
      ).thenAnswer((_) async => <String>{});

      await repository.verifyOtp(userId: 'user_123', code: '123456');

      verify(
        () => mockRemoteDataSource.verifyOtp(
          userId: 'user_123',
          code: '123456',
        ),
      ).called(1);
    });
  });

  group('AuthRepository.logout', () {
    test('calls backend logout and clears local secure storage', () async {
      when(
        () => mockTokenStorage.getRefreshToken(),
      ).thenAnswer((_) async => 'refresh_token_to_revoke');
      when(
        () => mockRemoteDataSource.logout(
          refreshToken: 'refresh_token_to_revoke',
        ),
      ).thenAnswer((_) async {});
      when(() => mockTokenStorage.clearTokens()).thenAnswer((_) async {});
      when(() => mockTokenStorage.clearUserSession()).thenAnswer((_) async {});

      await repository.logout();

      verify(
        () => mockRemoteDataSource.logout(
          refreshToken: 'refresh_token_to_revoke',
        ),
      ).called(1);
      verify(() => mockTokenStorage.clearTokens()).called(1);
      verify(() => mockTokenStorage.clearUserSession()).called(1);
    });
  });

  group('AuthRepository.getCurrentUser (DEF-HIGH-05)', () {
    final validCachedJson = jsonEncode(testUser.toJson());

    void stubValidStorage({String? session}) {
      when(
        () => mockTokenStorage.getAccessToken(),
      ).thenAnswer((_) async => 'access_jwt_123');
      when(
        () => mockTokenStorage.getRefreshToken(),
      ).thenAnswer((_) async => 'refresh_uuid_7d');
      when(
        () => mockTokenStorage.getUserSession(),
      ).thenAnswer((_) async => session ?? validCachedJson);
      when(() => mockTokenStorage.clearAuthSession()).thenAnswer((_) async {});
      when(() => mockTokenStorage.clearUserSession()).thenAnswer((_) async {});
      when(
        () => mockTokenStorage.saveUserSession(any()),
      ).thenAnswer((_) async {});
    }

    test(
      'returns null and clears user cache when tokens are missing or empty',
      () async {
        when(
          () => mockTokenStorage.getAccessToken(),
        ).thenAnswer((_) async => '');
        when(
          () => mockTokenStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'refresh_uuid_7d');
        when(
          () => mockTokenStorage.clearUserSession(),
        ).thenAnswer((_) async {});

        final result = await repository.getCurrentUser();

        expect(result, isNull);
        verify(() => mockTokenStorage.clearUserSession()).called(1);
        verifyNever(() => mockRemoteDataSource.getProfile());
      },
    );

    test(
      'clears session without touching applicationToken on 401 Unauthorized',
      () async {
        stubValidStorage();
        when(() => mockRemoteDataSource.getProfile()).thenThrow(
          const UnauthorizedException(message: 'Session revoked'),
        );

        final result = await repository.getCurrentUser();

        expect(result, isNull);
        verify(() => mockTokenStorage.clearAuthSession()).called(1);
        verifyNever(() => mockTokenStorage.clearApplicationToken());
      },
    );

    for (final code in [
      'ACCOUNT_SUSPENDED',
      'PRACTITIONER_NOT_APPROVED',
      'PRACTITIONER_REJECTED',
      'ORGANIZATION_PENDING',
    ]) {
      test('denies cached fallback and clears session on 403 $code', () async {
        stubValidStorage();
        when(() => mockRemoteDataSource.getProfile()).thenThrow(
          ForbiddenException(message: 'Denied', errorCode: code),
        );

        final result = await repository.getCurrentUser();

        expect(result, isNull);
        verify(() => mockTokenStorage.clearAuthSession()).called(1);
        verifyNever(() => mockTokenStorage.clearApplicationToken());
      });
    }

    test(
      'returns null and clears session on 500 ServerException without falling back',
      () async {
        stubValidStorage();
        when(() => mockRemoteDataSource.getProfile()).thenThrow(
          const ServerException(message: 'Server error'),
        );

        final result = await repository.getCurrentUser();

        expect(result, isNull);
      },
    );

    test(
      'falls back to cachedUser ONLY on offline NetworkException with intact tokens',
      () async {
        stubValidStorage();
        when(() => mockRemoteDataSource.getProfile()).thenThrow(
          const NetworkException(message: 'Offline'),
        );

        final result = await repository.getCurrentUser();

        expect(result, isNotNull);
        expect(result!.id, 'user_123');
        verifyNever(() => mockTokenStorage.clearAuthSession());
      },
    );

    test(
      'denies offline fallback if tokens were cleared during failed refresh',
      () async {
        var calls = 0;
        when(() => mockTokenStorage.getAccessToken()).thenAnswer((_) async {
          calls++;
          return calls == 1 ? 'access_jwt_123' : null;
        });
        when(
          () => mockTokenStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'refresh_uuid_7d');
        when(
          () => mockTokenStorage.getUserSession(),
        ).thenAnswer((_) async => validCachedJson);
        when(
          () => mockTokenStorage.clearAuthSession(),
        ).thenAnswer((_) async {});
        when(() => mockRemoteDataSource.getProfile()).thenThrow(
          const NetworkException(message: 'Refresh interceptor cleared tokens'),
        );

        final result = await repository.getCurrentUser();

        expect(result, isNull);
        verify(() => mockTokenStorage.clearAuthSession()).called(1);
      },
    );

    test('purges corrupted or empty-id cached session JSON safely', () async {
      stubValidStorage(session: '{"broken": true');
      when(() => mockRemoteDataSource.getProfile()).thenThrow(
        const NetworkException(message: 'Offline'),
      );

      final result = await repository.getCurrentUser();

      expect(result, isNull);
      verify(() => mockTokenStorage.clearUserSession()).called(1);
      verify(() => mockTokenStorage.clearAuthSession()).called(1);
    });

    test('refreshes live profile and updates cache when online', () async {
      stubValidStorage(session: '{corrupt-json');
      when(
        () => mockRemoteDataSource.getProfile(),
      ).thenAnswer((_) async => testUser);

      final result = await repository.getCurrentUser();

      expect(result?.id, 'user_123');
      verify(() => mockTokenStorage.clearUserSession()).called(1);
      verify(() => mockTokenStorage.saveUserSession(any())).called(1);
    });
  });
}
