import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      DesignTokens.latinFont,
    )..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  for (final brightness in Brightness.values) {
    testWidgets('shared design components in ${brightness.name}', (
      tester,
    ) async {
      final theme = brightness == Brightness.light
          ? AppTheme.lightTheme()
          : AppTheme.darkTheme();
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: RepaintBoundary(
                key: boundary,
                child: ColoredBox(
                  color: theme.scaffoldBackgroundColor,
                  child: SizedBox(
                    width: 360,
                    child: Padding(
                      padding: const EdgeInsets.all(DesignTokens.space16),
                      child: Column(
                        children: [
                          AppButton(onPressed: () {}, label: 'Continue'),
                          const SizedBox(height: DesignTokens.space12),
                          const AppTextField(
                            decoration: InputDecoration(
                              labelText: 'Email',
                              errorText: 'Enter your email',
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          const AppStatusChip(
                            domain: StatusDomain.consentStatus,
                            value: 'active',
                          ),
                          const AppEmptyState(
                            title: 'No results',
                            description: 'Try a different search',
                          ),
                          AppErrorState(
                            errorMessage: 'Could not load results',
                            onRetry: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final goldenPath = Platform.isLinux
          ? 'goldens/linux/design_system_${brightness.name}.png'
          : 'goldens/design_system_${brightness.name}.png';
      await expectLater(
        find.byKey(boundary),
        matchesGoldenFile(goldenPath),
      );
    });
  }
  testWidgets('shared controls stay readable and tappable in Urdu at 130%', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme(locale: const Locale('ur')),
        locale: const Locale('ur'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(
            children: [
              Builder(
                builder: (context) => AppButton(
                  onPressed: () {},
                  label: context.l10n.mentalContinue,
                ),
              ),
              Builder(
                builder: (context) => AppErrorState(
                  errorMessage: context.l10n.errorFallback,
                  onRetry: () => retried = true,
                ),
              ),
              const AppStatusChip(
                domain: StatusDomain.consentStatus,
                value: 'expired',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(AppButton));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(DesignTokens.touchTarget),
    );
    await tester.tap(find.text(context.l10n.retry));
    expect(retried, isTrue);
    expect(tester.takeException(), isNull);
  });
  testWidgets('failed confirmation preserves its required reason for retry', (
    tester,
  ) async {
    var count = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppConfirmDialog(
                context,
                title: 'Withdraw sharing?',
                consequence: 'Access ends immediately.',
                action: 'Withdraw',
                requiresReason: true,
                onConfirmed: (reason) async {
                  expect(reason, 'Care complete');
                  if (count++ == 0) throw StateError('Private failure detail');
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(count, 0);
    await tester.enterText(find.byType(TextFormField), 'Care complete');
    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(find.text('Care complete'), findsOneWidget);
    expect(find.textContaining('Private failure detail'), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(count, 2);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
