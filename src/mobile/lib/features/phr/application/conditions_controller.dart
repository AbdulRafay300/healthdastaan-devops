import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/phr/data/models/condition_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

/// AsyncNotifier managing list, pagination, and recording of diagnoses/conditions.
class ConditionsController extends AsyncNotifier<PhrPaginatedList<ConditionModel>> {
  @override
  Future<PhrPaginatedList<ConditionModel>> build() async {
    return _fetch();
  }

  Future<PhrPaginatedList<ConditionModel>> _fetch({int page = 1}) {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    return repository.getConditions(page: page);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> createCondition({
    required String code,
    required String codeDisplay,
    String clinicalStatus = 'active',
    String? onsetDate,
  }) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.createCondition(
      code: code,
      codeDisplay: codeDisplay,
      clinicalStatus: clinicalStatus,
      onsetDate: onsetDate,
    );
    await refresh();
  }

  Future<void> resolveCondition(String id) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.resolveCondition(id);
    await refresh();
  }
}

/// Provider for [ConditionsController].
final conditionsControllerProvider =
    AsyncNotifierProvider<ConditionsController, PhrPaginatedList<ConditionModel>>(
  ConditionsController.new,
);
