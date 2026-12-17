import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/network/auth_interceptor.dart';
import 'package:healthdastaan/core/network/request_id_interceptor.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';

/// Event notifier triggered when silent token refresh fails and session is permanently revoked.
class SessionExpiryNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void trigger() => state = state + 1;
}

final sessionExpiryProvider = NotifierProvider<SessionExpiryNotifier, int>(
  SessionExpiryNotifier.new,
);

class ProfileActionNotifier extends Notifier<List<String>?> {
  @override
  List<String>? build() => null;

  List<String>? get missingFields => state;
  set missingFields(List<String> fields) => state = fields;
  void clear() => state = null;
}

final profileActionProvider =
    NotifierProvider<ProfileActionNotifier, List<String>?>(
      ProfileActionNotifier.new,
    );

/// Provider for configured [Dio] instance communicating with the NestJS API.
final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);

  final baseOptions = BaseOptions(
    baseUrl: config.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 15),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  final dio = Dio(baseOptions);

  dio.interceptors.addAll([
    RequestIdInterceptor(),
    AuthInterceptor(
      tokenStorage: tokenStorage,
      baseUrl: config.apiBaseUrl,
      onProfileIncomplete: (fields) {
        ref.read(profileActionProvider.notifier).missingFields = fields;
      },
      onSessionExpired: () {
        ref.read(sessionExpiryProvider.notifier).trigger();
      },
    ),
  ]);

  return dio;
});
