import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/data/auth_repository_impl.dart';
import 'package:healthdastaan/features/auth/domain/auth_repository.dart';
import 'package:healthdastaan/features/auth/presentation/register_practitioner_screen.dart';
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

  Widget buildTestWidget({
    Locale locale = const Locale('en'),
    double textScale = 1,
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepository),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme(locale: locale),
        darkTheme: AppTheme.darkTheme(locale: locale),
        themeMode: themeMode,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const RegisterPractitionerScreen(),
      ),
    );
  }

  testWidgets(
    'renders practitioner registration fields and specialty dropdown',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Doctor registration'), findsOneWidget);
      expect(find.text('Medical License & Specialty'), findsOneWidget);
      expect(find.text('Council Registration Number *'), findsOneWidget);
      expect(find.text('Continue to Doctor profile'), findsOneWidget);
    },
  );

  testWidgets(
    'validates required fields on register submit with empty inputs',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final nextButton = find.text('Continue to Doctor profile');
      await tester.ensureVisible(nextButton);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Enter the PMDC number in the expected format, such as 12345-P.',
        ),
        findsOneWidget,
      );
    },
  );

  for (final (locale, themeMode) in [
    (const Locale('en'), ThemeMode.light),
    (const Locale('ur'), ThemeMode.dark),
  ]) {
    testWidgets(
      'registration country fits at 410 px and 130% text in ${locale.languageCode}',
      (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(410, 950);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(
          buildTestWidget(locale: locale, textScale: 1.3, themeMode: themeMode),
        );
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(RegisterPractitionerScreen));
        final l10n = context.l10n;
        Finder field(String label) => find.byWidgetPredicate(
          (widget) =>
              widget is InputDecorator && widget.decoration.labelText == label,
        );
        final country = field(l10n.mobileCountry);
        final authority = field(l10n.mobileAuthority);
        await tester.ensureVisible(country);
        final fieldBounds = tester.getRect(country);
        expect(fieldBounds.top, greaterThan(tester.getRect(authority).bottom));
        expect(fieldBounds.width, greaterThan(300));
        expect(fieldBounds.height, greaterThanOrEqualTo(48));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
