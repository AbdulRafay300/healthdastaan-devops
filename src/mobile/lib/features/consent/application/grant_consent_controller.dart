import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/consent/application/my_consents_controller.dart';
import 'package:healthdastaan/features/consent/data/consent_repository_impl.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';

/// Notifier handling creation/granting of new consent policies.
class GrantConsentController extends Notifier<AsyncValue<ConsentModel?>> {
  @override
  AsyncValue<ConsentModel?> build() {
    return const AsyncData(null);
  }

  Future<ConsentModel?> grantConsent({
    required String granteeType,
    required String granteeId,
    required String dataType,
    required String purpose,
    required String periodEnd,
    String accessType = 'read',
    String? periodStart,
    String? notes,
  }) async {
    state = const AsyncLoading();

    final repository = ref.read(consentRepositoryProvider);

    state = await AsyncValue.guard(() async {
      final consent = await repository.grantConsent(
        granteeType: granteeType,
        granteeId: granteeId,
        dataType: dataType,
        accessType: accessType,
        purpose: purpose,
        periodEnd: periodEnd,
        periodStart: periodStart,
        notes: notes,
      );
      // Refresh My Consents list upon successful grant
      await ref.read(myConsentsControllerProvider.notifier).refresh();
      return consent;
    });

    return state.value;
  }
}

/// Provider for [GrantConsentController].
final grantConsentControllerProvider =
    NotifierProvider<GrantConsentController, AsyncValue<ConsentModel?>>(
  GrantConsentController.new,
);
