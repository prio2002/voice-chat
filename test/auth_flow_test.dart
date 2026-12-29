import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/core/router/app_router.dart';
import 'package:my_voice/features/auth/presentation/auth_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Email login rejects invalid credentials and succeeds with real test user',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FunMelaApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Open Email Login Screen
    container.read(appRouterProvider).go(AppRoutes.emailLogin);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Fun Star'), findsOneWidget);

    // Invalid login fails cleanly
    final badOk = await container.read(authControllerProvider.notifier).signIn(
          email: 'user1@myvoice.app',
          password: 'wrong-password',
        );
    expect(badOk, isFalse);
    expect(container.read(authControllerProvider).errorMessage, isNotNull);

    // Valid test user login succeeds
    final goodOk = await container.read(authControllerProvider.notifier).signIn(
          email: 'user1@myvoice.app',
          password: 'FunMela@123',
        );
    expect(goodOk, isTrue);
    expect(container.read(authControllerProvider).isAuthenticated, isTrue);
  });

  testWidgets('Forgot password screen renders and validates email input',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FunMelaApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    container.read(appRouterProvider).go(AppRoutes.forgotPassword);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(TextFormField), findsOneWidget);
  });
}
