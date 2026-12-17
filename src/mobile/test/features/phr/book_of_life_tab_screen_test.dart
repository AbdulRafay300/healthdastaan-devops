import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/home/presentation/book_of_life_tab_screen.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/models/timeline_item_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockPhrRepository extends Mock implements PhrRepository {}

void main() {
  late MockPhrRepository mockRepository;

  setUp(() {
    mockRepository = MockPhrRepository();
    when(
      () => mockRepository.getTimeline(
        type: any(named: 'type'),
        page: any(named: 'page'),
      ),
    ).thenAnswer(
      (_) async => PhrPaginatedList(
        items: [
          TimelineItemModel(
            recordId: 'doc-1',
            recordType: 'observation',
            timestamp: DateTime.utc(2026, 12),
            isSelfReported: true,
            title: 'Recorded temperature',
          ),
        ],
        meta: const PhrMeta(page: 1, limit: 20, total: 1, totalPages: 1),
      ),
    );
    when(() => mockRepository.getPatientProfile()).thenAnswer(
      (_) async => const PatientProfileModel(
        id: 'p-1',
        userId: 'u-1',
        givenName: 'Test',
        familyName: 'Patient',
      ),
    );
    when(
      () => mockRepository.getObservations(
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
      () => mockRepository.getConditions(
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
      () => mockRepository.getDocuments(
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

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        phrRepositoryProvider.overrideWithValue(mockRepository),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const BookOfLifeTabScreen(),
      ),
    );
  }

  testWidgets(
    'renders Book of Life PHR Hub screen with patient card and action buttons',
    (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Health record'), findsWidgets);
      expect(find.text('Test Patient'), findsOneWidget);
      expect(find.textContaining('Not recorded'), findsOneWidget);
      expect(find.textContaining('O+'), findsNothing);
      expect(find.text('Clinical timeline'), findsOneWidget);
      expect(find.text('Recorded temperature'), findsOneWidget);
      expect(find.textContaining('Self-reported'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
    },
  );
}
