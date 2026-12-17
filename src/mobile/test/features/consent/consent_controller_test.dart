import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/features/consent/application/my_consents_controller.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:healthdastaan/features/consent/domain/consent_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockConsentRepository extends Mock implements ConsentRepository {}

void main() {
  late MockConsentRepository mockConsentRepository;

  setUp(() {
    mockConsentRepository = MockConsentRepository();
  });

  const dummyConsent = ConsentModel(
    id: 'c-100',
    patientId: 'p-1',
    granteeType: 'practitioner',
    granteeId: 'dr-1',
    dataType: 'vitals',
    purpose: 'treatment',
    status: 'active',
    periodStart: '2026-03-15T00:00:00.000Z',
    periodEnd: '2027-03-15T00:00:00.000Z',
  );

  test('MyConsentsController loads patient consents successfully', () async {
    when(() => mockConsentRepository.getMyConsents(
          status: any(named: 'status'),
          granteeType: any(named: 'granteeType'),
          dataType: any(named: 'dataType'),
          purpose: any(named: 'purpose'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        )).thenAnswer(
      (_) async => const ConsentPaginatedList<ConsentModel>(
        items: [dummyConsent],
        meta: ConsentMeta(page: 1, limit: 20, total: 1, totalPages: 1),
      ),
    );

    final container = ProviderContainer(
      overrides: [
        consentRepositoryProvider.overrideWithValue(mockConsentRepository),
      ],
    );
    addTearDown(container.dispose);

    final result = await container.read(myConsentsControllerProvider.future);

    expect(result.items.length, equals(1));
    expect(result.items.first.dataTypeDisplay, equals('Vital Signs & Telemetry'));
  });
}
