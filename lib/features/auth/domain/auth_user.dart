/// Friendly authentication failure with a user-facing message.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Authenticated user + profile snapshot used across the app.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.username,
    this.avatarUrl,
    this.bio = '',
  });

  final String id;
  final String email;
  final String displayName;
  final String username;
  final String? avatarUrl;
  final String bio;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'username': username,
      'avatarUrl': avatarUrl,
      'bio': bio,
    };
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      displayName: (json['displayName'] as String?) ?? 'Fun Star User',
      username: (json['username'] as String?) ?? 'funmela_user',
      avatarUrl: json['avatarUrl'] as String?,
      bio: (json['bio'] as String?) ?? '',
    );
  }
}

/// Result of an email registration request.
class SignUpResult {
  const SignUpResult({
    required this.user,
    required this.requiresEmailConfirmation,
  });

  final AuthUser? user;
  final bool requiresEmailConfirmation;
}
