import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';

/// AsyncNotifier managing list, status filtering, pagination, and withdrawal of patient consents.
class MyConsentsController extends AsyncNotifier<ConsentPaginatedList<ConsentModel>> {
  String? _activeStatusFilter;

  @override
  Future<ConsentPaginatedList<ConsentModel>> build() async {
    return _fetch();
  }

  Future<ConsentPaginatedList<ConsentModel>> _fetch({
    int page = 1,
    String? status,
  }) {
    final repository = ref.read(consentRepositoryProvider);
    _activeStatusFilter = status ?? _activeStatusFilter;
    return repository.getMyConsents(
      status: _activeStatusFilter,
      page: page,
    );
  }

  Future<void> filterByStatus(String? status) async {
    _activeStatusFilter = status;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(status: status));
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
      final res = await repository.getMyConsents(
        status: _activeStatusFilter,
        page: nextPage,
      );
      state = AsyncData(
        ConsentPaginatedList<ConsentModel>(
          items: <ConsentModel>[...currentList.items, ...res.items],
          meta: res.meta,
        ),
      );
    } on Object catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<ConsentModel> withdrawConsent(
    String id, {
    String? withdrawnReason,
  }) async {
    final repository = ref.read(consentRepositoryProvider);
    final updated = await repository.withdrawConsent(
      id,
      withdrawnReason: withdrawnReason,
    );
    await refresh();
    return updated;
  }
}

/// Provider for [MyConsentsController].
final myConsentsControllerProvider =
    AsyncNotifierProvider<MyConsentsController, ConsentPaginatedList<ConsentModel>>(
  MyConsentsController.new,
);
