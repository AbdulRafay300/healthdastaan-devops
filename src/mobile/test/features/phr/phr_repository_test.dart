import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_remote_data_source.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockPhrRemoteDataSource extends Mock implements PhrRemoteDataSource {}

void main() {
  late MockPhrRemoteDataSource mockRemoteDataSource;
  late PhrRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockPhrRemoteDataSource();
    repository = PhrRepositoryImpl(remoteDataSource: mockRemoteDataSource);
  });

  group('PhrRepository', () {
    test('getPatientProfile parses and returns PatientProfileModel', () async {
      const expectedProfile = PatientProfileModel(
        id: 'patient-123',
        userId: 'user-123',
        givenName: 'Ayesha',
        familyName: 'Khan',
        bloodType: 'O+',
        gender: 'female',
      );

      when(
        () => mockRemoteDataSource.getPatientProfile(),
      ).thenAnswer((_) async => expectedProfile);

      final result = await repository.getPatientProfile();

      expect(result.id, equals('patient-123'));
      expect(result.fullName, equals('Ayesha Khan'));
      expect(result.bloodType, equals('O+'));
      verify(() => mockRemoteDataSource.getPatientProfile()).called(1);
    });

    test('getObservations returns paginated observations list', () async {
      const obs = ObservationModel(
        id: 'obs-1',
        category: 'vital_signs',
        code: '8867-4',
        codeDisplay: 'Heart rate',
        valueNumeric: 72,
        unit: 'bpm',
      );
      const expectedPaginated = PhrPaginatedList(
        items: [obs],
        meta: PhrMeta(page: 1, limit: 20, total: 1, totalPages: 1),
      );

      when(
        () => mockRemoteDataSource.getObservations(
          category: any(named: 'category'),
          code: any(named: 'code'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => expectedPaginated);

      final result = await repository.getObservations(category: 'vital_signs');

      expect(result.items.length, equals(1));
      expect(result.items.first.codeDisplay, equals('Heart rate'));
      expect(result.items.first.formattedValue, equals('72'));
      expect(result.items.first.formattedUnit, equals('bpm'));
    });

    test('createObservation posts vital observation payload', () async {
      const createdObs = ObservationModel(
        id: 'obs-new',
        category: 'vital_signs',
        code: '59408-5',
        codeDisplay: 'Oxygen saturation (SpO2)',
        valueNumeric: 99,
        unit: '%',
      );

      when(
        () => mockRemoteDataSource.createObservation(any()),
      ).thenAnswer((_) async => createdObs);

      final result = await repository.createObservation(
        category: 'vital_signs',
        code: '59408-5',
        codeDisplay: 'Oxygen saturation (SpO2)',
        valueNumeric: 99,
        unit: '%',
        codeSystem: 'http://loinc.org',
        unitCode: '%',
      );

      final payload =
          verify(
                () => mockRemoteDataSource.createObservation(captureAny()),
              ).captured.single
              as Map<String, dynamic>;
      expect(payload, containsPair('code', '59408-5'));
      expect(payload, containsPair('codeSystem', 'http://loinc.org'));
      expect(payload, containsPair('unitCode', '%'));
      expect(payload.containsKey('organizationId'), isFalse);
      expect(result.id, equals('obs-new'));
      expect(result.formattedValue, equals('99'));
    });
  });
}
