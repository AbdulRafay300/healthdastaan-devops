import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/data/auth_repository.dart';
import 'package:healthdastaan/features/auth/presentation/verify_otp_screen.dart';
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
        home: const VerifyOtpScreen(
          userId: 'test_user_123',
          identifier: '+923001234567',
        ),
      ),
    );
  }

  testWidgets(
    'renders OTP verification without placing contact details on the screen',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Account Verification'), findsOneWidget);
      expect(find.text('Verify phone'), findsOneWidget);
      expect(find.text('+923001234567'), findsNothing);
      expect(find.text('Verify & Activate Account'), findsOneWidget);
      expect(find.text('Back to Login'), findsOneWidget);
    },
  );

  testWidgets('shows error when verifying with fewer than 6 digits', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verify & Activate Account'));
    await tester.pumpAndSettle();

    expect(
      find.text('Please enter all 6 digits of the verification code.'),
      findsOneWidget,
    );
  });
}
