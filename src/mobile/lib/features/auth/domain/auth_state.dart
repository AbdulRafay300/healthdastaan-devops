import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// Sealed class representing the lifecycle states of authentication.
sealed class AuthState {
  const AuthState();
}

/// App is reading storage or checking initial authentication state.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Active asynchronous operation (logging in, registering, verifying OTP).
class AuthLoading extends AuthState {
  const AuthLoading({this.message});
  final String? message;
}

/// User is successfully authenticated with valid session tokens.
class Authenticated extends AuthState {
  const Authenticated(this.user);
  final UserEntity user;
}

/// User is not logged in.
class Unauthenticated extends AuthState {
  const Unauthenticated({this.message});
  final String? message;
}

/// User has registered and is pending 6-digit OTP verification.
class AuthOtpRequired extends AuthState {
  const AuthOtpRequired({
    required this.userId,
    required this.identifier,
    this.email,
    this.phone,
    this.purpose = 'verify_account',
  });

  final String userId;
  final String identifier;
  final String? email;
  final String? phone;
  final String purpose;
}

/// User requested password reset OTP.
class AuthPasswordResetOtpRequired extends AuthState {
  const AuthPasswordResetOtpRequired({
    required this.identifier,
    this.message,
  });

  final String identifier;
  final String? message;
}

/// Authentication operation encountered an error.
class AuthError extends AuthState {
  const AuthError({
    required this.error,
    this.previousState,
  });

  final AppException error;
  final AuthState? previousState;
}
