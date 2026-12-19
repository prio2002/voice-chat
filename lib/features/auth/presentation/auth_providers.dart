import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/supabase_service.dart';
import '../data/supabase_auth_repository.dart';
import '../data/test_users_registry.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

/// Provides the active [AuthRepository], or `null` when Supabase `.env` is not configured.
final authRepositoryProvider = Provider<AuthRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return SupabaseAuthRepository(client);
});

/// Immutable authentication state exposed to the UI.
class AuthState {
  const AuthState({
    this.user,
    this.isInitializing = true,
    this.isLoading = false,
    this.errorMessage,
    this.infoMessage,
  });

  final AuthUser? user;
  final bool isInitializing;
  final bool isLoading;
  final String? errorMessage;
  final String? infoMessage;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AuthUser? user,
    bool clearUser = false,
    bool? isInitializing,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isInitializing: isInitializing ?? this.isInitializing,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }
}

/// Manages persistent sessions, email login, registration, password reset, and logout.
class AuthController extends Notifier<AuthState> {
  StreamSubscription<AuthUser?>? _authSub;

  @override
  AuthState build() {
    final repo = ref.watch(authRepositoryProvider);

    ref.onDispose(() {
      _authSub?.cancel();
    });

    if (repo == null) {
      return const AuthState(isInitializing: false);
    }

    _authSub?.cancel();
    _authSub = repo.authStateChanges().listen((user) {
      state = state.copyWith(
        user: user,
        clearUser: user == null,
        isInitializing: false,
      );
    });

    Future.microtask(() => _restoreSession(repo));
    return const AuthState(isInitializing: true);
  }

  Future<void> _restoreSession(AuthRepository repo) async {
    try {
      final user = await repo.restoreSession();
      state = state.copyWith(
        user: user,
        clearUser: user == null,
        isInitializing: false,
      );
    } catch (_) {
      state = state.copyWith(clearUser: true, isInitializing: false);
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      final testAccount = TestUsersRegistry.authenticate(email, password);
      if (testAccount != null) {
        state = state.copyWith(
          user: testAccount.user,
          isLoading: false,
          isInitializing: false,
          clearError: true,
          clearInfo: true,
        );
        return true;
      }
      state = state.copyWith(
        errorMessage:
            'Invalid credentials. Use user1@myvoice.app to user5@myvoice.app with password MyVoice@123, or configure Supabase .env.',
        clearInfo: true,
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final user = await repo.signInWithEmail(email: email, password: password);
      state = state.copyWith(
        user: user,
        isLoading: false,
        isInitializing: false,
      );
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(isLoading: false, errorMessage: failure.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unexpected error while signing in.',
      );
      return false;
    }
  }

  /// Quick sign-in helper for one of the 5 QA test accounts.
  void signInAsTestAccount(TestUserAccount account) {
    state = state.copyWith(
      user: account.user,
      isLoading: false,
      isInitializing: false,
      clearError: true,
      clearInfo: true,
    );
  }

  Future<SignUpResult?> signUp({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      state = state.copyWith(
        errorMessage:
            'Supabase is not configured yet. Add SUPABASE_URL and SUPABASE_ANON_KEY to .env.',
        clearInfo: true,
      );
      return null;
    }

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final result = await repo.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
        username: username,
      );
      state = state.copyWith(
        user: result.user,
        clearUser: result.user == null,
        isLoading: false,
        isInitializing: false,
        infoMessage: result.requiresEmailConfirmation
            ? 'Account created! Please check your email to confirm your address.'
            : null,
      );
      return result;
    } on AuthFailure catch (failure) {
      state = state.copyWith(isLoading: false, errorMessage: failure.message);
      return null;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unexpected error while creating your account.',
      );
      return null;
    }
  }

  Future<bool> resetPassword({required String email}) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      state = state.copyWith(
        errorMessage:
            'Supabase is not configured yet. Add SUPABASE_URL and SUPABASE_ANON_KEY to .env.',
        clearInfo: true,
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await repo.sendPasswordResetEmail(email: email);
      state = state.copyWith(
        isLoading: false,
        infoMessage:
            'Password reset link sent! Check your inbox for instructions.',
      );
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(isLoading: false, errorMessage: failure.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not send reset email. Please try again.',
      );
      return false;
    }
  }

  Future<bool> signOut() async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      state = const AuthState(isInitializing: false);
      return true;
    }

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await repo.signOut();
      state = const AuthState(isInitializing: false);
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(isLoading: false, errorMessage: failure.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to sign out. Please try again.',
      );
      return false;
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
