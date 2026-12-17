import 'package:healthdastaan/features/auth/domain/user_entity.dart';

/// DTO representing the authentication payload returned by POST /v1/auth/login.
class AuthResponseDto {
  const AuthResponseDto({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    final userMap = rawUser is Map<String, dynamic>
        ? rawUser
        : <String, dynamic>{};

    return AuthResponseDto(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      user: UserEntity.fromJson(userMap),
    );
  }

  final String accessToken;
  final String refreshToken;
  final UserEntity user;
}
