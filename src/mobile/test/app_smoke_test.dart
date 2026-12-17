import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/app.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/config/app_environment.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockPhrRepository extends Mock implements PhrRepository {}

class FakeAuthController extends AuthController {
  @override
  AuthState build() => const Authenticated(
    UserEntity(
      id: 'u-test',
      email: 'test@example.com',
      givenName: 'Test',
      familyName: 'Patient',
    ),
  );
}

void main() {
  late MockPhrRepository mockPhrRepository;

  setUp(() {
    mockPhrRepository = MockPhrRepository();
    when(
      () => mockPhrRepository.getTimeline(
        type: any(named: 'type'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 0),
      ),
    );
    when(() => mockPhrRepository.getPatientProfile()).thenAnswer(
      (_) async => const PatientProfileModel(
        id: 'p-1',
        userId: 'u-1',
        givenName: 'Patient',
        familyName: 'Test',
        bloodType: 'O+',
      ),
    );
    when(
      () => mockPhrRepository.getObservations(
        category: any(named: 'category'),
        code: any(named: 'code'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      ),
    );
    when(
      () => mockPhrRepository.getConditions(
        clinicalStatus: any(named: 'clinicalStatus'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      ),
    );
    when(
      () => mockPhrRepository.getDocuments(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      ),
    );
  });

  testWidgets(
    'smoke test: app launches and displays 5 bottom navigation tabs',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appConfigProvider.overrideWithValue(
              const AppConfig(
                environment: AppEnvironment.dev,
                apiBaseUrl: 'https://test.example.test/v1',
                appName: 'HealthDastaan',
              ),
            ),
            authControllerProvider.overrideWith(FakeAuthController.new),
            phrRepositoryProvider.overrideWithValue(mockPhrRepository),
            directoryPractitionersProvider.overrideWith(
              (ref) async => const <DirectoryPractitionerModel>[],
            ),
          ],
          child: const HealthDastaanApp(),
        ),
      );

      // Fast-forward splash screen timer
      await tester.pump(const Duration(milliseconds: 2000));
      await tester.pumpAndSettle();

      // Verify root MaterialApp rendered
      expect(find.byType(MaterialApp), findsOneWidget);

      // Verify all 5 bottom navigation tabs are visible
      expect(find.text('Home'), findsWidgets);
      expect(find.text('Health record'), findsWidgets);
      expect(find.text('Mental Health'), findsWidgets);
      expect(find.text('Doctors'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Tap on the Health record tab and verify navigation succeeds
      await tester.tap(find.text('Health record').last);
      await tester.pumpAndSettle();
      expect(find.text('Patient Test'), findsOneWidget);

      // Tap on Doctors tab
      await tester.tap(find.text('Doctors'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.search_rounded), findsWidgets);
    },
  );

  testWidgets('locale test: renders English locale and LTR directionality', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(
            const AppConfig(
              environment: AppEnvironment.dev,
              apiBaseUrl: 'https://test.example.test/v1',
              appName: 'HealthDastaan',
            ),
          ),
          authControllerProvider.overrideWith(FakeAuthController.new),
          phrRepositoryProvider.overrideWithValue(mockPhrRepository),
          directoryPractitionersProvider.overrideWith(
            (ref) async => const <DirectoryPractitionerModel>[],
          ),
        ],
        child: const HealthDastaanApp(),
      ),
    );

    // Fast-forward splash screen timer
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    // Verify English text rendered for tabs
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Health record'), findsWidgets);
    expect(find.text('Mental Health'), findsWidgets);
    expect(find.text('Doctors'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Verify Directionality is LTR
    final directionality = tester.widget<Directionality>(
      find
          .byWidgetPredicate(
            (widget) =>
                widget is Directionality &&
                widget.textDirection == TextDirection.ltr,
          )
          .first,
    );
    expect(directionality.textDirection, TextDirection.ltr);
  });
}
