class AuthUser {
  const AuthUser({
    required this.userId,
    required this.email,
    required this.preferredLanguage,
  });

  final String userId;
  final String email;
  final String preferredLanguage;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: json['user_id'] as String,
      email: json['email'] as String,
      preferredLanguage: json['preferred_language'] as String,
    );
  }

  AuthUser copyWith({String? preferredLanguage}) {
    return AuthUser(
      userId: userId,
      email: email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.user,
  });

  final String accessToken;
  final AuthUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  AuthSession copyWith({AuthUser? user}) {
    return AuthSession(
      accessToken: accessToken,
      user: user ?? this.user,
    );
  }
}
