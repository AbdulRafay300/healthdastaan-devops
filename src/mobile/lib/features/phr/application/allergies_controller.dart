import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/phr/data/models/allergy_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

/// AsyncNotifier managing allergy intolerances list.
class AllergiesController extends AsyncNotifier<PhrPaginatedList<AllergyModel>> {
  @override
  Future<PhrPaginatedList<AllergyModel>> build() async {
    return _fetch();
  }

  Future<PhrPaginatedList<AllergyModel>> _fetch({int page = 1}) {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    return repository.getAllergies(page: page);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> createAllergy({
    required String substanceCode,
    required String substanceDisplay,
    String clinicalStatus = 'active',
    String severity = 'moderate',
    String? category,
    String? type,
    String? criticality,
    String? reaction,
  }) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.createAllergy(
      substanceCode: substanceCode,
      substanceDisplay: substanceDisplay,
      clinicalStatus: clinicalStatus,
      severity: severity,
      category: category,
      type: type,
      criticality: criticality,
      reaction: reaction,
    );
    await refresh();
  }
}

/// Provider for [AllergiesController].
final allergiesControllerProvider =
    AsyncNotifierProvider<AllergiesController, PhrPaginatedList<AllergyModel>>(
  AllergiesController.new,
);
