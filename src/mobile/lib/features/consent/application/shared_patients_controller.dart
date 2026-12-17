import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/directory_practitioner_model.dart';
import 'package:healthdastaan/features/consent/data/models/shared_patient_model.dart';

class SharedPatientsController extends AsyncNotifier<List<SharedPatientModel>> {
  @override
  Future<List<SharedPatientModel>> build() {
    return ref.read(consentRepositoryProvider).getSharedPatients();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(consentRepositoryProvider).getSharedPatients(),
    );
  }
}

final sharedPatientsControllerProvider =
    AsyncNotifierProvider<SharedPatientsController, List<SharedPatientModel>>(
  SharedPatientsController.new,
);

final FutureProviderFamily<SharedPatientSummaryModel, String>
    sharedPatientSummaryProvider =
    FutureProvider.family<SharedPatientSummaryModel, String>(
  (ref, patientId) =>
      ref.read(consentRepositoryProvider).getSharedPatientSummary(patientId),
);

final directoryPractitionersProvider = FutureProvider<List<DirectoryPractitionerModel>>(
  (ref) => ref.read(consentRepositoryProvider).getDirectoryPractitioners(),
);
