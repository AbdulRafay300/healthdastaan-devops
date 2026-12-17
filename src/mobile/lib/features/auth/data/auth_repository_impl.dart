import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/auth/data/auth_remote_data_source.dart';
import 'package:healthdastaan/features/auth/data/models/register_patient_request.dart';
import 'package:healthdastaan/features/auth/data/models/register_practitioner_request.dart';
import 'package:healthdastaan/features/auth/domain/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// Concrete implementation of [AuthRepository] coordinating network calls,
/// secure token storage, and persistent user session caching.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
  });

  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  @override
  Future<UserEntity?> getCurrentUser() async {
    final accessToken = await tokenStorage.getAccessToken();
    final refreshToken = await tokenStorage.getRefreshToken();

    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      await tokenStorage.clearUserSession();
      return null;
    }

    // Parse cached user session safely (corrupted or non-active cache is purged)
    UserEntity? cachedUser;
    final cachedSession = await tokenStorage.getUserSession();
    if (cachedSession != null && cachedSession.isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedSession);
        if (decoded is Map<String, dynamic>) {
          final parsed = UserEntity.fromJson(decoded);
          if (parsed.id.trim().isNotEmpty &&
              parsed.status.toLowerCase() == 'active') {
            if (decoded['nationalId'] != null ||
                (decoded['cnic'] != null &&
                    decoded['cnic'] != parsed.formattedCnic)) {
              await tokenStorage.saveUserSession(jsonEncode(parsed.toJson()));
            }
            cachedUser = parsed;
          } else {
            await tokenStorage.clearUserSession();
          }
        } else {
          await tokenStorage.clearUserSession();
        }
      } on Object catch (_) {
        await tokenStorage.clearUserSession();
      }
    }

    // Verify active session and account standing against live backend
    try {
      final freshProfile = await remoteDataSource.getProfile();
      if (freshProfile.id.trim().isEmpty ||
          freshProfile.status.toLowerCase() != 'active') {
        await tokenStorage.clearAuthSession();
        return null;
      }
      await tokenStorage.saveUserSession(jsonEncode(freshProfile.toJson()));
      return freshProfile;
    } on UnauthorizedException catch (_) {
      await tokenStorage.clearAuthSession();
      return null;
    } on ForbiddenException catch (_) {
      await tokenStorage.clearAuthSession();
      return null;
    } on NotFoundException catch (_) {
      await tokenStorage.clearAuthSession();
      return null;
    } on ApiException catch (_) {
      await tokenStorage.clearAuthSession();
      return null;
    } on NetworkException catch (_) {
      // Only allow offline fallback while tokens remain intact in secure storage
      final currentAccess = await tokenStorage.getAccessToken();
      final currentRefresh = await tokenStorage.getRefreshToken();
      if (currentAccess != null &&
          currentAccess.isNotEmpty &&
          currentRefresh != null &&
          currentRefresh.isNotEmpty &&
          cachedUser != null) {
        return cachedUser;
      }
      await tokenStorage.clearAuthSession();
      return null;
    } on Object catch (_) {
      // Do not fall back to cached session on server/unexpected errors
      return null;
    }
  }

  @override
  Future<UserEntity> login({
    required String identifier,
    required String password,
    String? fcmToken,
  }) async {
    final response = await remoteDataSource.login(
      identifier: identifier,
      password: password,
      deviceToken: fcmToken,
    );

    await tokenStorage.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    await tokenStorage.saveUserSession(jsonEncode(response.user.toJson()));

    return response.user;
  }

  @override
  Future<String> registerPatient({
    required String password,
    required String givenName,
    required String familyName,
    String nationalityCode = 'PK',
    String? email,
    String? phone,
    String? cnic,
    String? dob,
    String? gender,
    bool acceptedTerms = true,
  }) async {
    final request = RegisterPatientRequest(
      password: password,
      givenName: givenName,
      familyName: familyName,
      nationalityCode: nationalityCode,
      email: email,
      phone: phone,
      cnic: cnic,
      dob: dob,
      gender: gender,
      acceptedTerms: acceptedTerms,
    );
    return remoteDataSource.registerPatient(request);
  }

  @override
  Future<String> registerPractitioner({
    required String password,
    required String registrationNumber,
    required String category,
    required String givenName,
    required String familyName,
    String nationalityCode = 'PK',
    String registrationCountry = 'PK',
    String registrationAuthority = 'PMDC',
    String? qualification,
    String? categoryReferenceCode,
    List<String> qualificationCodes = const [],
    List<String> specializationCodes = const [],
    String? otherQualificationText,
    int? qualificationYear,
    String? dateOfBirth,
    String? bio,
    String? email,
    String? phone,
    String? cnic,
    String? gender,
    bool acceptedTerms = true,
  }) async {
    final request = RegisterPractitionerRequest(
      password: password,
      registrationNumber: registrationNumber,
      category: category,
      givenName: givenName,
      familyName: familyName,
      nationalityCode: nationalityCode,
      registrationCountry: registrationCountry,
      registrationAuthority: registrationAuthority,
      qualification: qualification,
      bio: bio,
      email: email,
      phone: phone,
      cnic: cnic,
      gender: gender,
      acceptedTerms: acceptedTerms,
    );
    return remoteDataSource.registerPractitioner(request);
  }

  @override
  Future<Set<String>?> verifyOtp({
    required String userId,
    required String code,
    String purpose = 'verify_account',
    String channel = 'phone',
  }) {
    return remoteDataSource.verifyOtp(
      userId: userId,
      code: code,
      purpose: purpose,
      channel: channel,
    );
  }

  @override
  Future<void> resendOtp({
    required String userId,
    String? identifier,
    String channel = 'phone',
  }) {
    return remoteDataSource.resendOtp(
      userId: userId,
      identifier: identifier,
      channel: channel,
    );
  }

  @override
  Future<String> forgotPassword({required String identifier}) {
    return remoteDataSource.forgotPassword(identifier: identifier);
  }

  @override
  Future<void> resetPassword({
    required String userId,
    required String code,
    required String newPassword,
    String? identifier,
  }) {
    return remoteDataSource.resetPassword(
      userId: userId,
      code: code,
      newPassword: newPassword,
      identifier: identifier,
    );
  }

  @override
  Future<UserEntity> getProfile() async {
    final profile = await remoteDataSource.getProfile();
    await tokenStorage.saveUserSession(jsonEncode(profile.toJson()));
    return profile;
  }

  @override
  Future<void> logout() async {
    try {
      final refreshToken = await tokenStorage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await remoteDataSource.logout(refreshToken: refreshToken);
      }
    } on Object catch (_) {
      // Ignore network errors during logout so local session is always wiped
    } finally {
      await tokenStorage.clearTokens();
      await tokenStorage.clearUserSession();
    }
  }
}

/// Provider for [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthRepositoryImpl(
    remoteDataSource: remoteDataSource,
    tokenStorage: tokenStorage,
  );
});
