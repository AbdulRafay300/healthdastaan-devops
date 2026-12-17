import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/config/app_environment.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/status/presentation/status_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
  });

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.dev,
            apiBaseUrl: 'https://test.example.test/v1',
            appName: 'HealthDastaan',
          ),
        ),
        dioProvider.overrideWithValue(mockDio),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: StatusScreen(),
      ),
    );
  }

  testWidgets(
    'renders operational status for backend, database and AI when API responds',
    (tester) async {
      when(() => mockDio.get<dynamic>('/health')).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/health'),
          statusCode: 200,
          data: {
            'status': 'ok',
            'info': {
              'database': {'status': 'up'},
              'ai': {'status': 'up'},
            },
          },
        ),
      );

      await tester.pumpWidget(createWidgetUnderTest());

      // Initially loading
      expect(find.byType(ClinicalListShimmer), findsOneWidget);

      // Let async complete
      await tester.pumpAndSettle();

      // Verify system status header and service cards
      expect(find.text('System Status'), findsOneWidget);
      expect(find.text('Backend REST API'), findsOneWidget);
      expect(find.text('PostgreSQL Database'), findsOneWidget);
      expect(find.text('AI Health Service'), findsOneWidget);

      // Operational badge appears for the 3 operational services
      expect(find.text('Operational'), findsNWidgets(3));
    },
  );

  testWidgets('displays error card when backend health check fails', (
    tester,
  ) async {
    when(() => mockDio.get<dynamic>('/health')).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/health'),
        type: DioExceptionType.connectionError,
        message: 'Backend unreachable',
      ),
    );

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('System Status'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
