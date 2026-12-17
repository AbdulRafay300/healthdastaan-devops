import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstract interface for secure key-value storage so it can be easily mocked in tests.
abstract class SecureStorage {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<void> deleteAll();
  Future<bool> containsKey({required String key});
}

/// Concrete implementation wrapping [FlutterSecureStorage] with in-memory fallback
/// for web and platforms where hardware keystore may be restricted.
class FlutterSecureStorageService implements SecureStorage {
  // Specify ciphers explicitly so a plugin default change cannot change stored data.
  FlutterSecureStorageService({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // Pin the documented cipher policy instead of inheriting plugin defaults.
            // ignore: avoid_redundant_argument_values, use_named_constants
            aOptions: AndroidOptions(
              keyCipherAlgorithm:
                  // Pin the Keystore wrapping algorithm for future upgrades.
                  // ignore: avoid_redundant_argument_values
                  KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
              // Pin the data cipher for future upgrades.
              // ignore: avoid_redundant_argument_values
              storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
            ),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = {};

  @override
  Future<void> write({required String key, required String value}) async {
    if (key == TokenStorage._applicationTokenKey) {
      if (kIsWeb) return;
      await _storage.write(key: key, value: value);
      return;
    }
    try {
      await _storage.write(key: key, value: value);
    } on Object catch (_) {
      _memoryFallback[key] = value;
    }
  }

  @override
  Future<String?> read({required String key}) async {
    if (key == TokenStorage._applicationTokenKey && kIsWeb) return null;
    try {
      final val = await _storage.read(key: key);
      return val ?? _memoryFallback[key];
    } on Object catch (_) {
      return _memoryFallback[key];
    }
  }

  @override
  Future<void> delete({required String key}) async {
    if (key == TokenStorage._applicationTokenKey) {
      if (!kIsWeb) await _storage.delete(key: key);
      return;
    }
    try {
      await _storage.delete(key: key);
    } on Object catch (_) {}
    _memoryFallback.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } on Object catch (_) {}
    _memoryFallback.clear();
  }

  @override
  Future<bool> containsKey({required String key}) async {
    try {
      final exists = await _storage.containsKey(key: key);
      return exists || _memoryFallback.containsKey(key);
    } on Object catch (_) {
      return _memoryFallback.containsKey(key);
    }
  }
}

/// Helper for storing authentication tokens in secure storage.
class TokenStorage {
  const TokenStorage(this._storage);

  final SecureStorage _storage;

  static const _applicationTokenKey = 'hd_application_token';

  Future<void> saveApplicationToken(String token) =>
      _storage.write(key: _applicationTokenKey, value: token);

  Future<String?> getApplicationToken() =>
      _storage.read(key: _applicationTokenKey);

  Future<void> clearApplicationToken() =>
      _storage.delete(key: _applicationTokenKey);

  static const String _accessTokenKey = 'hd_access_token';
  static const String _refreshTokenKey = 'hd_refresh_token';
  static const String _userSessionKey = 'hd_user_session';
  static const String _onboardingCompletedKey = 'hd_onboarding_completed';
  static const String _themeModeKey = 'hd_theme_mode';

  Future<void> saveThemeMode(String mode) =>
      _storage.write(key: _themeModeKey, value: mode);

  Future<String?> getThemeMode() => _storage.read(key: _themeModeKey);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<void> saveUserSession(String userJson) =>
      _storage.write(key: _userSessionKey, value: userJson);

  Future<String?> getUserSession() => _storage.read(key: _userSessionKey);

  Future<void> clearUserSession() => _storage.delete(key: _userSessionKey);

  Future<bool> isOnboardingCompleted() async {
    final val = await _storage.read(key: _onboardingCompletedKey);
    return val == 'true';
  }

  Future<void> setOnboardingCompleted() =>
      _storage.write(key: _onboardingCompletedKey, value: 'true');

  Future<void> clearAuthSession() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await clearUserSession();
  }

  Future<void> clearTokens() async {
    await clearApplicationToken();
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  Future<void> clearAll() async {
    await clearTokens();
    await clearUserSession();
  }
}

/// Provider for the secure storage interface.
final secureStorageProvider = Provider<SecureStorage>((ref) {
  return FlutterSecureStorageService();
});

/// Provider for token storage.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return TokenStorage(storage);
});
