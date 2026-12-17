import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/phr/data/models/medication_statement_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

/// AsyncNotifier managing patient self-reported medications via /v1/phr/medication-statements.
class MedicationsController extends AsyncNotifier<PhrPaginatedList<MedicationStatementModel>> {
  @override
  Future<PhrPaginatedList<MedicationStatementModel>> build() async {
    return _fetch();
  }

  Future<PhrPaginatedList<MedicationStatementModel>> _fetch({int page = 1}) {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    return repository.getMedicationStatements(page: page);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> createMedicationStatement({
    required String code,
    required String codeDisplay,
    String? dosageText,
    String status = 'active',
  }) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.createMedicationStatement(
      code: code,
      codeDisplay: codeDisplay,
      dosageText: dosageText,
      status: status,
    );
    await refresh();
  }
}

/// Provider for [MedicationsController].
final medicationsControllerProvider =
    AsyncNotifierProvider<MedicationsController, PhrPaginatedList<MedicationStatementModel>>(
  MedicationsController.new,
);
