import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockTokenStorage mockTokenStorage;

  setUp(() {
    mockTokenStorage = MockTokenStorage();
    when(
      () => mockTokenStorage.setOnboardingCompleted(),
    ).thenAnswer((_) async {});
  });

  Widget createWidgetUnderTest({
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) {
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/auth/login',
          builder: (context, state) =>
              const Scaffold(body: Text('Login Screen Target')),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(mockTokenStorage),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme(locale: locale),
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  testWidgets('renders OnboardingScreen page 1 and allows page navigation', (
    tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('Your Health Record, Always With You'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Tap Next button to go to Page 2
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Share With Consent'), findsOneWidget);

    // Tap Next button to go to Page 3
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Mental Health Support'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Tap Get Started button
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    verify(() => mockTokenStorage.setOnboardingCompleted()).called(1);
    expect(find.text('Login Screen Target'), findsOneWidget);
  });

  testWidgets('onboarding is RTL and keeps controls visible at 130 percent', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      createWidgetUnderTest(locale: const Locale('ur'), textScale: 1.3),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(OnboardingScreen));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(
      find.text(AppLocalizations.of(context).onboardingNext),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
