import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// Domain contract for clinical authentication operations.
abstract class AuthRepository {
  /// Retrieves currently active user session from local storage or fresh /auth/me call.
  Future<UserEntity?> getCurrentUser();

  /// Authenticates using identifier (Email or Phone number) and password.
  Future<UserEntity> login({
    required String identifier,
    required String password,
    String? fcmToken,
  });

  /// Registers a new patient account and returns the generated userId for OTP verification.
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
  });

  /// Registers a new healthcare practitioner account or links practitioner role to an existing account.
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
  });

  /// Verifies a 6-digit OTP code sent for account activation or password reset.
  Future<Set<String>?> verifyOtp({
    required String userId,
    required String code,
    String purpose = 'verify_account',
    String channel = 'phone',
  });

  /// Resends a 6-digit OTP code.
  Future<void> resendOtp({
    required String userId,
    String? identifier,
    String channel = 'phone',
  });

  /// Requests a 6-digit password reset OTP code.
  Future<String> forgotPassword({
    required String identifier,
  });

  /// Verifies the reset OTP and sets a new password.
  Future<void> resetPassword({
    required String userId,
    required String code,
    required String newPassword,
    String? identifier,
  });

  /// Fetches the fresh user profile from GET /v1/auth/me.
  Future<UserEntity> getProfile();

  /// Revokes refresh token on backend and clears local secure storage.
  Future<void> logout();
}
