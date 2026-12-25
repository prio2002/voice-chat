import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/supabase_service.dart';
import '../../settings/data/user_settings_service.dart';
import '../data/local_session_storage.dart';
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

    if (repo != null) {
      _authSub?.cancel();
      _authSub = repo.authStateChanges().listen((user) {
        if (user != null) {
          unawaited(LocalSessionStorage.saveUser(user));
          state = state.copyWith(
            user: user,
            isInitializing: false,
          );
        }
      });
    }

    Future.microtask(() => _restoreSession(repo));
    return const AuthState(isInitializing: true);
  }

  Future<void> _restoreSession(AuthRepository? repo) async {
    try {
      AuthUser? user;
      if (repo != null) {
        user = await repo.restoreSession();
        if (user != null) {
          await LocalSessionStorage.saveUser(user);
        }
      }
      user ??= await LocalSessionStorage.loadUser();
      state = state.copyWith(
        user: user,
        clearUser: user == null,
        isInitializing: false,
      );
    } catch (_) {
      final fallbackUser = await LocalSessionStorage.loadUser();
      state = state.copyWith(
        user: fallbackUser,
        clearUser: fallbackUser == null,
        isInitializing: false,
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  Future<void> updateCurrentUserEmail(String newEmail) async {
    final current = state.user;
    if (current == null) return;
    final updated = AuthUser(
      id: current.id,
      email: newEmail.trim().toLowerCase(),
      displayName: current.displayName,
      username: current.username,
      avatarUrl: current.avatarUrl,
      bio: current.bio,
    );
    await LocalSessionStorage.saveUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      final testAccount =
          await LocalCredentialsStore.authenticateWithOverrides(email, password);
      if (testAccount != null) {
        final ov = await LocalCredentialsStore.getOverride(testAccount.user.id);
        final effectiveUser = AuthUser(
          id: testAccount.user.id,
          email: ov['email'] ?? testAccount.user.email,
          displayName: testAccount.user.displayName,
          username: testAccount.user.username,
          avatarUrl: testAccount.user.avatarUrl,
          bio: testAccount.user.bio,
        );
        await LocalSessionStorage.saveUser(effectiveUser);
        state = state.copyWith(
          user: effectiveUser,
          isLoading: false,
          isInitializing: false,
          clearError: true,
          clearInfo: true,
        );
        return true;
      }
      state = state.copyWith(
        errorMessage:
            'Invalid credentials. Use user1@myvoice.app to user5@myvoice.app with password FunMela@123, or configure Supabase .env.',
        clearInfo: true,
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final user = await repo.signInWithEmail(email: email, password: password);
      await LocalSessionStorage.saveUser(user);
      state = state.copyWith(
        user: user,
        isLoading: false,
        isInitializing: false,
      );
      return true;
    } on AuthFailure catch (failure) {
      final testAccount =
          await LocalCredentialsStore.authenticateWithOverrides(email, password);
      if (testAccount != null) {
        final ov = await LocalCredentialsStore.getOverride(testAccount.user.id);
        final effectiveUser = AuthUser(
          id: testAccount.user.id,
          email: ov['email'] ?? testAccount.user.email,
          displayName: testAccount.user.displayName,
          username: testAccount.user.username,
          avatarUrl: testAccount.user.avatarUrl,
          bio: testAccount.user.bio,
        );
        await LocalSessionStorage.saveUser(effectiveUser);
        state = state.copyWith(
          user: effectiveUser,
          isLoading: false,
          isInitializing: false,
          clearError: true,
          clearInfo: true,
        );
        return true;
      }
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
  Future<void> signInAsTestAccount(TestUserAccount account) async {
    await LocalSessionStorage.saveUser(account.user);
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
      if (result.user != null) {
        await LocalSessionStorage.saveUser(result.user!);
      }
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

  /// Sentinel error shown (localized by the UI) when Supabase is not configured.
  static const String notConfiguredCode = 'auth.not_configured';

  Future<bool> signInWithSocial(SocialProvider provider) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      state = state.copyWith(errorMessage: notConfiguredCode, clearInfo: true);
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await repo.signInWithSocial(provider);
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(isLoading: false, errorMessage: failure.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Social sign-in failed. Please try again.',
      );
      return false;
    }
  }

  Future<bool> sendPhoneOtp(String phone) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      state = state.copyWith(errorMessage: notConfiguredCode, clearInfo: true);
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      await repo.sendPhoneOtp(phone: phone);
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthFailure catch (failure) {
      state = state.copyWith(isLoading: false, errorMessage: failure.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not send the SMS code. Please try again.',
      );
      return false;
    }
  }

  Future<bool> verifyPhoneOtp(String phone, String code) async {
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) {
      state = state.copyWith(errorMessage: notConfiguredCode, clearInfo: true);
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    try {
      final user = await repo.verifyPhoneOtp(phone: phone, code: code);
      await LocalSessionStorage.saveUser(user);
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
        errorMessage: 'Could not verify the code. Please try again.',
      );
      return false;
    }
  }

  /// Finishes "Quick registration": a real Supabase anonymous account when the
  /// backend is configured, otherwise a local on-device account so the app
  /// stays fully usable.
  Future<bool> completeQuickRegistration({required String nickname}) async {
    final name = nickname.trim();
    final repo = ref.read(authRepositoryProvider);
    if (repo != null) {
      state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
      try {
        final user = await repo.signInAnonymously(displayName: name);
        await LocalSessionStorage.saveUser(user);
        state = state.copyWith(
          user: user,
          isLoading: false,
          isInitializing: false,
        );
        return true;
      } on AuthFailure catch (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return false;
      }
    }

    final handle = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');
    final localUser = AuthUser(
      id: 'quick-${DateTime.now().millisecondsSinceEpoch}',
      email: '',
      displayName: name,
      username: handle.isEmpty ? 'voice_user' : handle,
    );
    await LocalSessionStorage.saveUser(localUser);
    state = state.copyWith(
      user: localUser,
      isLoading: false,
      isInitializing: false,
      clearError: true,
      clearInfo: true,
    );
    return true;
  }

  Future<bool> signOut() async {
    final repo = ref.read(authRepositoryProvider);
    await LocalSessionStorage.clear();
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
