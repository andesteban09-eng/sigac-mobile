import 'user.dart';

class AuthSession {
  final String tokenType;
  final String accessToken;
  final DateTime expiresAt;
  final User user;

  const AuthSession({
    required this.tokenType,
    required this.accessToken,
    required this.expiresAt,
    required this.user,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      tokenType: json['token_type'] as String,
      accessToken: json['access_token'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  bool get isExpired {
    return !DateTime.now().isBefore(expiresAt);
  }

  AuthSession withUser(User updatedUser) {
    return AuthSession(
      tokenType: tokenType,
      accessToken: accessToken,
      expiresAt: expiresAt,
      user: updatedUser,
    );
  }
}
