import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_status_chip.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/domain/consent_repository.dart';
import 'package:healthdastaan/features/consent/presentation/my_consents_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockConsentRepository extends Mock implements ConsentRepository {}

class FakeAuthController extends AuthController {
  @override
  AuthState build() => const Authenticated(
    UserEntity(
      id: 'u-1',
      email: 'patient@example.com',
      givenName: 'Faiza',
      familyName: 'Rehman',
    ),
  );
}

void main() {
  late MockConsentRepository mockConsentRepository;

  setUp(() {
    mockConsentRepository = MockConsentRepository();
    when(
      () => mockConsentRepository.getMyConsents(
        status: any(named: 'status'),
        granteeType: any(named: 'granteeType'),
        dataType: any(named: 'dataType'),
        purpose: any(named: 'purpose'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const ConsentPaginatedList<ConsentModel>(
        items: [
          ConsentModel(
            id: 'c-1',
            patientId: 'p-1',
            granteeType: 'practitioner',
            granteeId: 'dr-1',
            dataType: 'all',
            purpose: 'treatment',
            status: 'active',
            periodStart: '2026-03-15T00:00:00.000Z',
            periodEnd: '2027-03-15T00:00:00.000Z',
          ),
        ],
        meta: ConsentMeta(page: 1, limit: 20, total: 1, totalPages: 1),
      ),
    );
  });

  Widget createWidgetUnderTest() {
    final router = GoRouter(
      initialLocation: '/consent',
      routes: [
        GoRoute(
          path: '/consent',
          builder: (context, state) => const MyConsentsScreen(),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(FakeAuthController.new),
        consentRepositoryProvider.overrideWithValue(mockConsentRepository),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  testWidgets('renders MyConsentsScreen with active consents list and FAB', (
    tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.text('Consent & Privacy Governance'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppStatusChip),
        matching: find.text('Active'),
      ),
      findsOneWidget,
    );
    expect(find.text('Grant New Access'), findsOneWidget);
  });
}
