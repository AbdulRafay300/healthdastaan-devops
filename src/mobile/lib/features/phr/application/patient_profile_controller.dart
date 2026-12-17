import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

/// AsyncNotifier managing active patient demographic profile state.
class PatientProfileController extends AsyncNotifier<PatientProfileModel> {
  @override
  Future<PatientProfileModel> build() async {
    return _fetch();
  }

  Future<PatientProfileModel> _fetch() {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    return repository.getPatientProfile();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> updateDemographics({
    String? givenName,
    String? familyName,
    String? bloodType,
    String? gender,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read<PhrRepository>(phrRepositoryProvider);
      return repository.updatePatientProfile(
        givenName: givenName,
        familyName: familyName,
        bloodType: bloodType,
        gender: gender,
      );
    });
  }

  Future<void> addNationalIdentifier(String rawCnic) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read<PhrRepository>(phrRepositoryProvider);
      await repository.addNationalIdentifier(value: rawCnic);
      return repository.getPatientProfile();
    });
  }
}

/// Provider for [PatientProfileController].
final patientProfileControllerProvider =
    AsyncNotifierProvider<PatientProfileController, PatientProfileModel>(
  PatientProfileController.new,
);
