import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/auth/data/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/consent/application/access_log_controller.dart';
import 'package:healthdastaan/features/consent/application/my_consents_controller.dart';
import 'package:healthdastaan/features/consent/application/received_consents_controller.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';
import 'package:healthdastaan/features/phr/application/allergies_controller.dart';
import 'package:healthdastaan/features/phr/application/conditions_controller.dart';
import 'package:healthdastaan/features/phr/application/contacts_controller.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';
import 'package:healthdastaan/features/phr/application/medications_controller.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';

/// Application controller managing user authentication lifecycle and states.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Listen for session revocation / replay attack events from interceptor
    ref.listen(sessionExpiryProvider, (prev, next) {
      if (next > 0) {
        onSessionExpired();
      }
    });

    // Check existing stored tokens and initialize session
    unawaited(checkAuthStatus());
    return const AuthInitial();
  }

  /// Checks if stored tokens exist and restores active session.
  Future<void> checkAuthStatus() async {
    try {
      final repository = ref.read(authRepositoryProvider);
      final user = await repository.getCurrentUser();
      if (user != null) {
        state = Authenticated(user);
      } else {
        state = const Unauthenticated();
      }
    } on Object catch (_) {
      state = const Unauthenticated();
    }
  }

  /// Authenticates using identifier (Email or Phone number) and password.
  Future<UserEntity> login({
    required String identifier,
    required String password,
    String? fcmToken,
  }) async {
    state = const AuthLoading(message: 'Authenticating user...');
    try {
      final repository = ref.read(authRepositoryProvider);
      final user = await repository.login(
        identifier: identifier,
        password: password,
        fcmToken: fcmToken,
      );
      _invalidateUserScopedProviders();
      state = Authenticated(user);
      return user;
    } on AppException catch (e) {
      state = AuthError(error: e, previousState: const Unauthenticated());
      rethrow;
    } on Object catch (e) {
      final appEx = ErrorMapper.fromObject(e);
      state = AuthError(error: appEx, previousState: const Unauthenticated());
      rethrow;
    }
  }

  /// Registers a patient and transitions state to [AuthOtpRequired].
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
    state = const AuthLoading(message: 'Creating patient account...');
    try {
      final repository = ref.read(authRepositoryProvider);
      final userId = await repository.registerPatient(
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
      final identifier = (phone != null && phone.trim().isNotEmpty)
          ? phone.trim()
          : (email?.trim() ?? userId);

      state = AuthOtpRequired(
        userId: userId,
        identifier: identifier,
        email: email,
        phone: phone,
      );
      return userId;
    } on AppException catch (e) {
      state = AuthError(error: e, previousState: const Unauthenticated());
      rethrow;
    } on Object catch (e) {
      final appEx = ErrorMapper.fromObject(e);
      state = AuthError(error: appEx, previousState: const Unauthenticated());
      rethrow;
    }
  }

  /// Registers a healthcare practitioner or links practitioner profile to an existing account.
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
    state = const AuthLoading(
      message: 'Registering practitioner credentials...',
    );
    try {
      final repository = ref.read(authRepositoryProvider);
      final userId = await repository.registerPractitioner(
        password: password,
        registrationNumber: registrationNumber,
        category: category,
        givenName: givenName,
        familyName: familyName,
        nationalityCode: nationalityCode,
        registrationCountry: registrationCountry,
        registrationAuthority: registrationAuthority,
        qualification: qualification,
        categoryReferenceCode: categoryReferenceCode,
        qualificationCodes: qualificationCodes,
        specializationCodes: specializationCodes,
        otherQualificationText: otherQualificationText,
        qualificationYear: qualificationYear,
        dateOfBirth: dateOfBirth,
        bio: bio,
        email: email,
        phone: phone,
        cnic: cnic,
        gender: gender,
        acceptedTerms: acceptedTerms,
      );
      final identifier = (phone != null && phone.trim().isNotEmpty)
          ? phone.trim()
          : (email?.trim() ?? userId);

      state = AuthOtpRequired(
        userId: userId,
        identifier: identifier,
        email: email,
        phone: phone,
      );
      return userId;
    } on AppException catch (e) {
      state = AuthError(error: e, previousState: const Unauthenticated());
      rethrow;
    } on Object catch (e) {
      final appEx = ErrorMapper.fromObject(e);
      state = AuthError(error: appEx, previousState: const Unauthenticated());
      rethrow;
    }
  }

  /// Verifies a 6-digit OTP code sent to email or SMS.
  Future<bool> hasApplicationSession() async =>
      await ref.read(tokenStorageProvider).getApplicationToken() != null;

  Future<Set<String>?> verifyOtp({
    required String userId,
    required String code,
    String purpose = 'verify_account',
    String channel = 'phone',
  }) async {
    final remaining = await ref
        .read(authRepositoryProvider)
        .verifyOtp(
          userId: userId,
          code: code,
          purpose: purpose,
          channel: channel,
        );
    if (remaining == null || remaining.isEmpty) state = const Unauthenticated();
    return remaining;
  }

  /// Requests password reset OTP code for given email or phone identifier.
  Future<String> forgotPassword({required String identifier}) async {
    state = const AuthLoading(message: 'Sending password reset code...');
    try {
      final repository = ref.read(authRepositoryProvider);
      final msg = await repository.forgotPassword(identifier: identifier);
      state = AuthPasswordResetOtpRequired(
        identifier: identifier,
        message: msg,
      );
      return msg;
    } on AppException catch (e) {
      state = AuthError(error: e, previousState: const Unauthenticated());
      rethrow;
    } on Object catch (e) {
      final appEx = ErrorMapper.fromObject(e);
      state = AuthError(error: appEx, previousState: const Unauthenticated());
      rethrow;
    }
  }

  /// Verifies reset code and updates password.
  Future<void> resetPassword({
    required String userId,
    required String code,
    required String newPassword,
    String? identifier,
  }) async {
    state = const AuthLoading(message: 'Resetting password...');
    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.resetPassword(
        userId: userId,
        code: code,
        newPassword: newPassword,
        identifier: identifier,
      );
      state = const Unauthenticated(
        message:
            'Password reset successful. Please log in with your new password.',
      );
    } on AppException catch (e) {
      state = AuthError(error: e, previousState: state);
      rethrow;
    } on Object catch (e) {
      final appEx = ErrorMapper.fromObject(e);
      state = AuthError(error: appEx, previousState: state);
      rethrow;
    }
  }

  /// Resends verification code.
  Future<void> resendOtp({
    required String userId,
    String? identifier,
    String channel = 'phone',
  }) => ref
      .read(authRepositoryProvider)
      .resendOtp(
        userId: userId,
        identifier: identifier,
        channel: channel,
      );

  /// Refreshes user profile data from backend.
  Future<void> refreshProfile() async {
    final original = state;
    if (original is! Authenticated) return;
    try {
      final repository = ref.read(authRepositoryProvider);
      final user = await repository.getProfile();
      final current = state;
      if (current is Authenticated &&
          current.user.id == original.user.id &&
          user.id == original.user.id) {
        state = Authenticated(user);
      }
    } on Object catch (_) {}
  }

  /// Logs out user and destroys tokens locally and remotely.
  Future<void> logout() async {
    state = const AuthLoading(message: 'Signing out...');
    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.logout();
    } finally {
      _invalidateUserScopedProviders();
      state = const Unauthenticated();
    }
  }

  /// Callback when silent refresh detects expired/revoked session.
  void onSessionExpired() {
    _invalidateUserScopedProviders();
    state = const Unauthenticated(
      message: 'Your session has expired. Please log in again to continue.',
    );
  }

  void _invalidateUserScopedProviders() {
    ref
      ..invalidate(myPatientAppointmentsControllerProvider)
      ..invalidate(doctorAppointmentsControllerProvider)
      ..invalidate(doctorScheduleControllerProvider)
      ..invalidate(practitionerFeesControllerProvider)
      ..invalidate(patientProfileControllerProvider)
      ..invalidate(observationsControllerProvider)
      ..invalidate(conditionsControllerProvider)
      ..invalidate(allergiesControllerProvider)
      ..invalidate(medicationsControllerProvider)
      ..invalidate(documentsControllerProvider)
      ..invalidate(contactsControllerProvider)
      ..invalidate(myConsentsControllerProvider)
      ..invalidate(receivedConsentsControllerProvider)
      ..invalidate(accessLogControllerProvider)
      ..invalidate(sharedPatientsControllerProvider);
  }

  /// Dismisses any active error state.
  void clearError() {
    if (state is AuthError) {
      final prev = (state as AuthError).previousState;
      state = prev ?? const Unauthenticated();
    }
  }
}

/// Provider for [AuthController].
final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
