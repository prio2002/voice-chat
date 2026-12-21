import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/features/auth/domain/auth_repository.dart';
import 'package:my_voice/features/auth/domain/auth_user.dart';
import 'package:my_voice/features/auth/presentation/auth_providers.dart';

/// In-memory test double for [AuthRepository] to test all auth flows deterministically.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initialSession}) : _currentUser = initialSession;

  final _controller = StreamController<AuthUser?>.broadcast();
  final Map<String, ({String password, AuthUser user})> _accounts = {};
  final List<String> passwordResetEmails = [];

  AuthUser? _currentUser;

  void seedAccount({
    required String email,
    required String password,
    required AuthUser user,
  }) {
    _accounts[email.toLowerCase()] = (password: password, user: user);
  }

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  @override
  Future<AuthUser?> restoreSession() async => _currentUser;

  @override
  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthFailure('An account with this email already exists.');
    }

    final user = AuthUser(
      id: 'uid-${_accounts.length + 1}',
      email: key,
      displayName: displayName.trim(),
      username: username.trim().toLowerCase(),
    );
    _accounts[key] = (password: password, user: user);
    _currentUser = user;
    _controller.add(user);

    return SignUpResult(user: user, requiresEmailConfirmation: false);
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final entry = _accounts[email.trim().toLowerCase()];
    if (entry == null || entry.password != password) {
      throw const AuthFailure('Incorrect email or password. Please try again.');
    }
    _currentUser = entry.user;
    _controller.add(entry.user);
    return entry.user;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    passwordResetEmails.add(email.trim().toLowerCase());
  }

  final List<SocialProvider> socialRequests = [];
  final List<String> otpRequests = [];

  @override
  Future<void> signInWithSocial(SocialProvider provider) async {
    socialRequests.add(provider);
  }

  @override
  Future<void> sendPhoneOtp({required String phone}) async {
    otpRequests.add(phone);
  }

  @override
  Future<AuthUser> verifyPhoneOtp({
    required String phone,
    required String code,
  }) async {
    if (code != '123456') {
      throw const AuthFailure('The code is invalid or expired.');
    }
    final user = AuthUser(
      id: 'phone-$phone',
      email: '',
      displayName: 'Phone User',
      username: 'phone_user',
    );
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<AuthUser> signInAnonymously({required String displayName}) async {
    final user = AuthUser(
      id: 'guest-1',
      email: '',
      displayName: displayName,
      username: 'guest',
    );
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Registration creates user profile, shows Home, and Logout works',
      (WidgetTester tester) async {
    final repo = FakeAuthRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const FunMelaApp(),
      ),
    );
    await tester.pump();

    // Splash -> Login -> Register
    await tester.tap(find.text('শুরু করুন'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    // Fill registration form
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Prio Sarkar');
    await tester.enterText(fields.at(1), 'prio_dev');
    await tester.enterText(fields.at(2), 'prio@example.com');
    await tester.enterText(fields.at(3), 'secret123');
    await tester.enterText(fields.at(4), 'secret123');

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    // Lands on Home
    expect(find.text('Late Night Bangla Adda'), findsOneWidget);

    // Navigate to Profile tab (আমাকে) and verify profile creation
    await tester.tap(find.text('আমাকে'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Prio Sarkar'), findsOneWidget);
    expect(find.textContaining('@prio_dev'), findsOneWidget);

    // Logout
    await tester.scrollUntilVisible(
      find.text('Sign Out'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Sign Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.text('লাইভ ভয়েস রুম, আসল বন্ধুত্ব'), findsOneWidget);
  });

  testWidgets('Email login handles invalid password error and succeeds on valid credentials',
      (WidgetTester tester) async {
    final repo = FakeAuthRepository()
      ..seedAccount(
        email: 'user@myvoice.app',
        password: 'password123',
        user: const AuthUser(
          id: 'u-1',
          email: 'user@myvoice.app',
          displayName: 'Nadia Islam',
          username: 'nadia_sings',
        ),
      );
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const FunMelaApp(),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('শুরু করুন'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'user@myvoice.app');
    await tester.enterText(fields.at(1), 'wrongpass');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Error banner displayed
    expect(
      find.text('Incorrect email or password. Please try again.'),
      findsOneWidget,
    );

    // Enter valid password
    await tester.enterText(fields.at(1), 'password123');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Late Night Bangla Adda'), findsOneWidget);
  });

  testWidgets('Password reset validates email and sends reset link',
      (WidgetTester tester) async {
    final repo = FakeAuthRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const FunMelaApp(),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('শুরু করুন'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'recover@myvoice.app');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(repo.passwordResetEmails, ['recover@myvoice.app']);
    expect(
      find.textContaining('Password reset link sent!'),
      findsOneWidget,
    );
  });

  testWidgets('Persistent login session restores user and opens Home directly',
      (WidgetTester tester) async {
    final repo = FakeAuthRepository(
      initialSession: const AuthUser(
        id: 'u-persisted',
        email: 'persisted@myvoice.app',
        displayName: 'Rafi Hasan',
        username: 'rafi_host',
      ),
    );
    addTearDown(repo.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const FunMelaApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Splash recognizes persisted session
    expect(find.text('শুরু করুন'), findsOneWidget);

    await tester.tap(find.text('শুরু করুন'));
    await tester.pumpAndSettle();
    expect(find.text('Late Night Bangla Adda'), findsOneWidget);
  });
}
