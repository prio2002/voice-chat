import 'auth_user.dart';

/// Social identity providers supported through Supabase Auth.
enum SocialProvider { google, facebook, twitter }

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

  /// Starts the OAuth redirect flow for [provider]. The session arrives later
  /// through [authStateChanges] once the user returns to the app.
  Future<void> signInWithSocial(SocialProvider provider);

  /// Sends a one-time SMS code to [phone] (E.164 format, e.g. +8801711000000).
  Future<void> sendPhoneOtp({required String phone});

  /// Verifies the SMS [code] and signs the user in.
  Future<AuthUser> verifyPhoneOtp({required String phone, required String code});

  /// Creates an instant guest account using the profile chosen during setup.
  Future<AuthUser> signInAnonymously({required String displayName});

  /// Signs out the current user and clears the persisted session.
  Future<void> signOut();
}
