import 'user.dart';

class AuthResult {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final User user;

  AuthResult({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
      expiresIn: json['expires_in'] as int,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class AuthEnvelope {
  final AuthResult data;
  final String message;

  AuthEnvelope({required this.data, required this.message});

  factory AuthEnvelope.fromJson(Map<String, dynamic> json) {
    return AuthEnvelope(
      data: AuthResult.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }
}
