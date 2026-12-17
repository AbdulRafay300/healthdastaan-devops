import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

/// AsyncNotifier managing list, pagination, and creation of observations (vitals/labs).
class ObservationsController
    extends AsyncNotifier<PhrPaginatedList<ObservationModel>> {
  String? _activeCategory;

  @override
  Future<PhrPaginatedList<ObservationModel>> build() async {
    return _fetch();
  }

  Future<PhrPaginatedList<ObservationModel>> _fetch({
    int page = 1,
    String? category,
  }) {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    _activeCategory = category ?? _activeCategory;
    return repository.getObservations(
      category: _activeCategory,
      page: page,
    );
  }

  Future<void> filterByCategory(String? category) async {
    _activeCategory = category;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(category: category));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> loadNextPage() async {
    final currentList = state.value;
    if (currentList == null || !currentList.meta.hasNextPage) return;

    final nextPage = currentList.meta.page + 1;
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);

    try {
      final res = await repository.getObservations(
        category: _activeCategory,
        page: nextPage,
      );
      state = AsyncData(
        PhrPaginatedList<ObservationModel>(
          items: <ObservationModel>[...currentList.items, ...res.items],
          meta: res.meta,
        ),
      );
    } on Object catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> createObservation({
    required String category,
    required String code,
    required String codeDisplay,
    double? valueNumeric,
    String? valueString,
    String? unit,
    String? unitCode,
    String? codeSystem,
    List<Map<String, dynamic>>? components,
  }) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.createObservation(
      category: category,
      code: code,
      codeDisplay: codeDisplay,
      valueNumeric: valueNumeric,
      valueString: valueString,
      unit: unit,
      unitCode: unitCode,
      codeSystem: codeSystem,
      components: components,
    );
    await refresh();
  }
}

/// Provider for [ObservationsController].
final observationsControllerProvider =
    AsyncNotifierProvider<
      ObservationsController,
      PhrPaginatedList<ObservationModel>
    >(
      ObservationsController.new,
    );
