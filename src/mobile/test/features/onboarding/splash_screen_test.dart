import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/config/app_environment.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/onboarding/presentation/splash_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockTokenStorage mockTokenStorage;

  setUp(() {
    mockTokenStorage = MockTokenStorage();
    when(
      () => mockTokenStorage.isOnboardingCompleted(),
    ).thenAnswer((_) async => true);
    when(() => mockTokenStorage.getAccessToken()).thenAnswer((_) async => null);
  });

  Widget createWidgetUnderTest() {
    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/auth/login',
          builder: (context, state) =>
              const Scaffold(body: Text('Login Screen Test')),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'https://test.example.test/v1',
            appName: 'HealthDastaan',
          ),
        ),
        tokenStorageProvider.overrideWithValue(mockTokenStorage),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  testWidgets('renders SplashScreen branding with logo and title', (
    tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('HealthDastaan'), findsOneWidget);
    expect(
      find.text('Personal health record and mental health'),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Fast forward splash timer
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.text('Login Screen Test'), findsOneWidget);
  });
}
