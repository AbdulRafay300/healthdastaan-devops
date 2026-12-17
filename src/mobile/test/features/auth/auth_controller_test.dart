import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/data/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  const testUser = UserEntity(
    id: 'user_456',
    givenName: 'Ali',
    familyName: 'Raza',
    email: 'ali@example.com',
  );

  setUp(() {
    mockAuthRepository = MockAuthRepository();
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepository),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('AuthController', () {
    test('checkAuthStatus restores Authenticated when stored user exists', () async {
      when(() => mockAuthRepository.getCurrentUser()).thenAnswer((_) async => testUser);

      final container = createContainer();
      final controller = container.read(authControllerProvider.notifier);

      await controller.checkAuthStatus();

      final state = container.read(authControllerProvider);
      expect(state, isA<Authenticated>());
      expect((state as Authenticated).user.id, 'user_456');
    });

    test('login transitions to Authenticated on success', () async {
      when(() => mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
      when(
        () => mockAuthRepository.login(
          identifier: 'ali@example.com',
          password: 'Password123!',
        ),
      ).thenAnswer((_) async => testUser);

      final container = createContainer();
      final controller = container.read(authControllerProvider.notifier);

      final user = await controller.login(
        identifier: 'ali@example.com',
        password: 'Password123!',
      );

      expect(user.id, 'user_456');
      expect(container.read(authControllerProvider), isA<Authenticated>());
    });

    test('login sets AuthError on invalid credentials', () async {
      when(() => mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
      when(
        () => mockAuthRepository.login(
          identifier: 'ali@example.com',
          password: 'wrong_password',
        ),
      ).thenThrow(
        const UnauthorizedException(message: 'Invalid email or password'),
      );

      final container = createContainer();
      final controller = container.read(authControllerProvider.notifier);

      expect(
        () => controller.login(
          identifier: 'ali@example.com',
          password: 'wrong_password',
        ),
        throwsA(isA<UnauthorizedException>()),
      );

      final state = container.read(authControllerProvider);
      expect(state, isA<AuthError>());
      expect((state as AuthError).error.message, 'Invalid email or password');
    });

    test('registerPatient transitions state to AuthOtpRequired', () async {
      when(() => mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
      when(
        () => mockAuthRepository.registerPatient(
          password: 'Password123!',
          givenName: 'Ali',
          familyName: 'Raza',
          email: 'ali@example.com',
        ),
      ).thenAnswer((_) async => 'user_new_789');

      final container = createContainer();
      final controller = container.read(authControllerProvider.notifier);

      final userId = await controller.registerPatient(
        password: 'Password123!',
        givenName: 'Ali',
        familyName: 'Raza',
        email: 'ali@example.com',
      );

      expect(userId, 'user_new_789');
      final state = container.read(authControllerProvider);
      expect(state, isA<AuthOtpRequired>());
      expect((state as AuthOtpRequired).userId, 'user_new_789');
    });

    test('logout clears user and sets Unauthenticated', () async {
      when(() => mockAuthRepository.getCurrentUser()).thenAnswer((_) async => testUser);
      when(() => mockAuthRepository.logout()).thenAnswer((_) async {});

      final container = createContainer();
      final controller = container.read(authControllerProvider.notifier);
      await controller.checkAuthStatus();

      expect(container.read(authControllerProvider), isA<Authenticated>());

      await controller.logout();
      expect(container.read(authControllerProvider), isA<Unauthenticated>());
    });
  });
}
