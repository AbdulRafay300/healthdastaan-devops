import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';

/// AsyncNotifier managing access audit log list, outcome filtering, and pagination.
class AccessLogController extends AsyncNotifier<ConsentPaginatedList<AccessLogModel>> {
  String? _activeOutcomeFilter;

  @override
  Future<ConsentPaginatedList<AccessLogModel>> build() async {
    return _fetch();
  }

  Future<ConsentPaginatedList<AccessLogModel>> _fetch({
    int page = 1,
    String? outcome,
  }) {
    final repository = ref.read(consentRepositoryProvider);
    _activeOutcomeFilter = outcome ?? _activeOutcomeFilter;
    return repository.getAccessLog(
      outcome: _activeOutcomeFilter,
      page: page,
    );
  }

  Future<void> filterByOutcome(String? outcome) async {
    _activeOutcomeFilter = outcome;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(outcome: outcome));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> loadNextPage() async {
    final currentList = state.value;
    if (currentList == null || !currentList.meta.hasNextPage) return;

    final nextPage = currentList.meta.page + 1;
    final repository = ref.read(consentRepositoryProvider);

    try {
      final res = await repository.getAccessLog(
        outcome: _activeOutcomeFilter,
        page: nextPage,
      );
      state = AsyncData(
        ConsentPaginatedList<AccessLogModel>(
          items: <AccessLogModel>[...currentList.items, ...res.items],
          meta: res.meta,
        ),
      );
    } on Object catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}

/// Provider for [AccessLogController].
final accessLogControllerProvider =
    AsyncNotifierProvider<AccessLogController, ConsentPaginatedList<AccessLogModel>>(
  AccessLogController.new,
);
