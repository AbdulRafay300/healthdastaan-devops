import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/status/data/health_repository.dart';
import 'package:healthdastaan/features/status/domain/health_status.dart';

/// AsyncNotifier managing the fetch and refresh lifecycle of [HealthStatus].
class HealthController extends AsyncNotifier<HealthStatus> {
  @override
  Future<HealthStatus> build() async {
    return _fetch();
  }

  Future<HealthStatus> _fetch() {
    final repository = ref.read(healthRepositoryProvider);
    return repository.checkHealth();
  }

  /// Manually triggers a refresh of the health check.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}

/// Provider for [HealthController] exposing the active [AsyncValue<HealthStatus>].
final healthControllerProvider =
    AsyncNotifierProvider<HealthController, HealthStatus>(HealthController.new);
