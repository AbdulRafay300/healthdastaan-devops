import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockPhrRepository extends Mock implements PhrRepository {}

void main() {
  late MockPhrRepository mockRepository;

  setUp(() {
    mockRepository = MockPhrRepository();
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [
        phrRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('PatientProfileController', () {
    test('build loads patient profile successfully', () async {
      const expectedProfile = PatientProfileModel(
        id: 'patient-456',
        userId: 'user-456',
        givenName: 'Fatima',
        familyName: 'Zahra',
        bloodType: 'B+',
      );

      when(() => mockRepository.getPatientProfile())
          .thenAnswer((_) async => expectedProfile);

      final container = makeContainer();

      final profile = await container.read(patientProfileControllerProvider.future);

      expect(profile.fullName, equals('Fatima Zahra'));
      expect(profile.bloodType, equals('B+'));
    });
  });
}
