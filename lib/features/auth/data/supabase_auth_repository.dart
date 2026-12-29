import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

/// Production authentication repository backed by Supabase Auth & PostgreSQL profiles.
///
/// Uses only the public anon/publishable key initialized in `main.dart`.
/// Never requires or exposes `service_role`.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Stream<AuthUser?> authStateChanges() {
    return _client.auth.onAuthStateChange.asyncMap((event) async {
      final session = event.session;
      if (session == null) return null;
      return _loadOrBuildUser(session.user);
    });
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final session = _client.auth.currentSession;
    if (session == null) return null;
    return _loadOrBuildUser(session.user);
  }

  @override
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = displayName.trim();
    final cleanUsername = username.trim().toLowerCase();

    try {
      final response = await _client.auth.signUp(
        email: cleanEmail,
        password: password,
        data: {
          'display_name': cleanName,
          'username': cleanUsername,
        },
      );

      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Could not create your account. Please try again.');
      }

      // If email confirmation is disabled, Supabase returns an active session immediately.
      // Ensure the profile row reflects the chosen display name and username.
      if (response.session != null) {
        await _ensureProfileRow(
          userId: user.id,
          displayName: cleanName,
          username: cleanUsername,
        );
        final authUser = await _loadOrBuildUser(user);
        return SignUpResult(
          user: authUser,
          requiresEmailConfirmation: false,
        );
      }

      return const SignUpResult(
        user: null,
        requiresEmailConfirmation: true,
      );
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthError(e));
    } on PostgrestException catch (e) {
      throw AuthFailure(_mapPostgrestError(e));
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Something went wrong while creating your account.');
    }
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Invalid email or password.');
      }
      return await _loadOrBuildUser(user);
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthError(e));
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Unable to sign in right now. Please check your connection.');
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim().toLowerCase());
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthError(e));
    } catch (_) {
      throw const AuthFailure('Could not send password reset email. Try again later.');
    }
  }

  @override
  Future<void> signInWithSocial(SocialProvider provider) async {
    final oauth = switch (provider) {
      SocialProvider.google => OAuthProvider.google,
      SocialProvider.facebook => OAuthProvider.facebook,
      SocialProvider.twitter => OAuthProvider.twitter,
    };
    try {
      await _client.auth.signInWithOAuth(
        oauth,
        redirectTo: _redirectUrl(),
      );
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthError(e));
    } catch (_) {
      throw const AuthFailure('Social sign-in failed. Please try again.');
    }
  }

  /// Web returns to the current page; mobile returns through the app deep link.
  String? _redirectUrl() {
    if (!kIsWeb) return 'io.supabase.myvoice://login-callback/';
    final base = Uri.base;
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: base.path,
    ).toString();
  }

  @override
  Future<void> sendPhoneOtp({required String phone}) async {
    try {
      await _client.auth.signInWithOtp(phone: phone);
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthError(e));
    } catch (_) {
      throw const AuthFailure('Could not send the SMS code. Please try again.');
    }
  }

  @override
  Future<AuthUser> verifyPhoneOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: phone,
        token: code.trim(),
        type: OtpType.sms,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('The code is invalid or expired.');
      }
      return await _loadOrBuildUser(user);
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthError(e));
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Could not verify the code. Please try again.');
    }
  }

  @override
  Future<AuthUser> signInAnonymously({required String displayName}) async {
    try {
      final response = await _client.auth.signInAnonymously(
        data: {'display_name': displayName.trim()},
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Could not create a quick account.');
      }
      try {
        await _client
            .from('profiles')
            .update({'display_name': displayName.trim()}).eq('id', user.id);
      } catch (_) {
        // Profile row is created by a DB trigger; name sync is best-effort.
      }
      return await _loadOrBuildUser(user);
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthError(e));
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Quick registration is not available right now.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthError(e));
    } catch (_) {
      throw const AuthFailure('Failed to sign out. Please try again.');
    }
  }

  Future<void> _ensureProfileRow({
    required String userId,
    required String displayName,
    required String username,
  }) async {
    // The SQL trigger `on_auth_user_created` creates the profile automatically,
    // and this update ensures display_name / username are synced under RLS.
    await _client.from('profiles').update({
      'display_name': displayName,
      'username': username,
    }).eq('id', userId);
  }

  Future<AuthUser> _loadOrBuildUser(User supabaseUser) async {
    try {
      final account = await _client
          .from('users')
          .select('account_status')
          .eq('id', supabaseUser.id)
          .maybeSingle();

      final status = account?['account_status'] as String?;
      if (status != null && status != 'active') {
        await _client.auth.signOut();
        throw const AuthFailure(
          'Your account has been suspended or banned. Contact support.',
        );
      }

      final data = await _client
          .from('profiles')
          .select('display_name, username, avatar_url, bio')
          .eq('id', supabaseUser.id)
          .maybeSingle();

      if (data != null) {
        return AuthUser(
          id: supabaseUser.id,
          email: supabaseUser.email ?? '',
          displayName: (data['display_name'] as String?) ?? 'Fun Star User',
          username: (data['username'] as String?) ?? 'user',
          avatarUrl: data['avatar_url'] as String?,
          bio: (data['bio'] as String?) ?? '',
        );
      }
    } on AuthFailure {
      rethrow;
    } catch (_) {
      // Fall back to user metadata if profile query is temporarily unavailable.
    }

    final meta = supabaseUser.userMetadata ?? const <String, dynamic>{};
    return AuthUser(
      id: supabaseUser.id,
      email: supabaseUser.email ?? '',
      displayName: (meta['display_name'] as String?) ?? 'Fun Star User',
      username: (meta['username'] as String?) ?? 'user',
    );
  }

  String _mapAuthError(AuthException error) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (msg.contains('user already registered') || msg.contains('already exists')) {
      return 'An account with this email already exists.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Please verify your email address before signing in.';
    }
    if (msg.contains('rate limit') || msg.contains('too many requests')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    return error.message;
  }

  String _mapPostgrestError(PostgrestException error) {
    if (error.code == '23505') {
      return 'That username is already taken. Please choose another one.';
    }
    return 'Profile setup failed. Please try again.';
  }
}
