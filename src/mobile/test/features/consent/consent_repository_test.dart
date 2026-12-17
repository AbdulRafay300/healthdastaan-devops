import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/features/consent/data/consent_remote_data_source.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';
import 'package:mocktail/mocktail.dart';

class MockConsentRemoteDataSource extends Mock implements ConsentRemoteDataSource {}

void main() {
  late MockConsentRemoteDataSource mockRemoteDataSource;
  late ConsentRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockConsentRemoteDataSource();
    repository = ConsentRepositoryImpl(mockRemoteDataSource);
  });

  const dummyConsent = ConsentModel(
    id: 'c-1',
    patientId: 'p-1',
    granteeType: 'practitioner',
    granteeId: 'dr-1',
    dataType: 'all',
    purpose: 'treatment',
    status: 'active',
    periodStart: '2026-03-15T00:00:00.000Z',
    periodEnd: '2027-03-15T00:00:00.000Z',
  );

  const dummyAccessLog = AccessLogModel(
    id: 'log-1',
    actionCode: 'consent.grant',
    resourceType: 'Consent',
    outcome: 'granted',
    recordedAt: '2026-03-15T08:30:00.000Z',
  );

  test('getMyConsents returns paginated consent list', () async {
    when(() => mockRemoteDataSource.getMyConsents(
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

    final res = await repository.getMyConsents();

    expect(res.items.length, equals(1));
    expect(res.items.first.id, equals('c-1'));
    expect(res.items.first.isActive, isTrue);
  });

  test('grantConsent posts payload and returns created consent', () async {
    when(() => mockRemoteDataSource.grantConsent(any())).thenAnswer(
      (_) async => dummyConsent,
    );

    final res = await repository.grantConsent(
      granteeType: 'practitioner',
      granteeId: 'dr-1',
      dataType: 'all',
      purpose: 'treatment',
      periodEnd: '2027-03-15T00:00:00.000Z',
    );

    expect(res.id, equals('c-1'));
    expect(res.granteeId, equals('dr-1'));
  });

  test('withdrawConsent revokes active consent', () async {
    const withdrawnConsent = ConsentModel(
      id: 'c-1',
      patientId: 'p-1',
      granteeType: 'practitioner',
      granteeId: 'dr-1',
      dataType: 'all',
      purpose: 'treatment',
      status: 'withdrawn',
      periodStart: '2026-03-15T00:00:00.000Z',
      periodEnd: '2027-03-15T00:00:00.000Z',
      withdrawnReason: 'Consultation finished',
    );

    when(() => mockRemoteDataSource.withdrawConsent(any(), any())).thenAnswer(
      (_) async => withdrawnConsent,
    );

    final res = await repository.withdrawConsent('c-1', withdrawnReason: 'Consultation finished');

    expect(res.isWithdrawn, isTrue);
    expect(res.withdrawnReason, equals('Consultation finished'));
  });

  test('getAccessLog returns audit trail list', () async {
    when(() => mockRemoteDataSource.getAccessLog(
          actionCode: any(named: 'actionCode'),
          outcome: any(named: 'outcome'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        )).thenAnswer(
      (_) async => const ConsentPaginatedList<AccessLogModel>(
        items: [dummyAccessLog],
        meta: ConsentMeta(page: 1, limit: 20, total: 1, totalPages: 1),
      ),
    );

    final res = await repository.getAccessLog();

    expect(res.items.length, equals(1));
    expect(res.items.first.actionCodeDisplay, equals('Consent Granted'));
  });
}
