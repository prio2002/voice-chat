import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_voice/features/auth/presentation/auth_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('persists login across app restarts until explicit signOut', () async {
    SharedPreferences.setMockInitialValues({});

    // 1. First launch: sign in with test user credentials.
    final container1 = ProviderContainer();
    addTearDown(container1.dispose);

    // Trigger initial restore.
    container1.read(authControllerProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container1.read(authControllerProvider).isAuthenticated, isFalse);

    final signedIn = await container1.read(authControllerProvider.notifier).signIn(
          email: 'user1@myvoice.app',
          password: 'FunMela@123',
        );
    expect(signedIn, isTrue);
    expect(container1.read(authControllerProvider).isAuthenticated, isTrue);
    expect(
      container1.read(authControllerProvider).user?.email,
      'user1@myvoice.app',
    );

    // 2. Second launch (new ProviderContainer = app closed & reopened):
    // Session must be restored automatically without logging in again.
    final container2 = ProviderContainer();
    addTearDown(container2.dispose);

    container2.read(authControllerProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final restoredState = container2.read(authControllerProvider);
    expect(restoredState.isInitializing, isFalse);
    expect(restoredState.isAuthenticated, isTrue);
    expect(restoredState.user?.email, 'user1@myvoice.app');

    // 3. Explicit signOut clears the persisted session.
    await container2.read(authControllerProvider.notifier).signOut();
    expect(container2.read(authControllerProvider).isAuthenticated, isFalse);

    // 4. Third launch after signOut: stays logged out.
    final container3 = ProviderContainer();
    addTearDown(container3.dispose);

    container3.read(authControllerProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(container3.read(authControllerProvider).isAuthenticated, isFalse);
  });
}
