import 'auth_user.dart';

/// Contract for authentication operations so UI and state can be unit-tested cleanly.
abstract class AuthRepository {
  /// Emits the authenticated user whenever the session changes, or `null` when signed out.
  Stream<AuthUser?> authStateChanges();

  /// Returns the persisted signed-in user if a valid session exists.
  Future<AuthUser?> restoreSession();

  /// Registers a new user by email and password and ensures their profile exists.
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String username,
  });

  /// Signs in an existing user with email and password.
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Sends a password reset email via Supabase Auth.
  Future<void> sendPasswordResetEmail({required String email});

  /// Signs out the current user and clears the persisted session.
  Future<void> signOut();
}
