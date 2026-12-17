import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/data/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/auth/presentation/login_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    when(
      () => mockAuthRepository.getCurrentUser(),
    ).thenAnswer((_) async => null);
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepository),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LoginScreen(),
      ),
    );
  }

  testWidgets(
    'renders clinical authentication title, fields, and action buttons',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Clinical Authentication'), findsOneWidget);
      expect(find.text('Email, phone or CNIC'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Register as Patient'), findsOneWidget);
      expect(find.text('Register as Doctor'), findsOneWidget);
    },
  );

  testWidgets(
    'validates required fields when Authenticate is clicked with empty inputs',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(
        find.text('Please enter your email or phone number'),
        findsOneWidget,
      );
      expect(find.text('Please enter your password'), findsOneWidget);
    },
  );

  testWidgets('submits login when valid inputs are entered', (tester) async {
    const testUser = UserEntity(
      id: 'patient_99',
      givenName: 'Fatima',
      familyName: 'Khan',
      email: 'fatima@example.com',
    );

    when(
      () => mockAuthRepository.login(
        identifier: 'fatima@example.com',
        password: 'Password123!',
      ),
    ).thenAnswer((_) async => testUser);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email, phone or CNIC'),
      'fatima@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Password123!',
    );

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    verify(
      () => mockAuthRepository.login(
        identifier: 'fatima@example.com',
        password: 'Password123!',
      ),
    ).called(1);
  });
}
