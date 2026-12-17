import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/consent_meta_model.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';

/// AsyncNotifier managing list and filtering of consents received by a practitioner from patients.
class ReceivedConsentsController extends AsyncNotifier<ConsentPaginatedList<ConsentModel>> {
  String? _activeStatus = 'active';

  @override
  Future<ConsentPaginatedList<ConsentModel>> build() async {
    return _fetch();
  }

  Future<ConsentPaginatedList<ConsentModel>> _fetch({
    int page = 1,
    String? status,
  }) {
    final repository = ref.read(consentRepositoryProvider);
    _activeStatus = status ?? _activeStatus;
    return repository.getReceivedConsents(
      status: _activeStatus,
      page: page,
    );
  }

  Future<void> filterByStatus(String? status) async {
    _activeStatus = status;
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
      final res = await repository.getReceivedConsents(
        status: _activeStatus,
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
}

/// Provider for [ReceivedConsentsController].
final receivedConsentsControllerProvider = AsyncNotifierProvider<
    ReceivedConsentsController, ConsentPaginatedList<ConsentModel>>(
  ReceivedConsentsController.new,
);
