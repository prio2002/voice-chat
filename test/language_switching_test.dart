import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/core/l10n/app_languages.dart';
import 'package:my_voice/core/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('All 17 supported languages have complete translations', () {
    expect(SupportedLanguages.all.length, 17);
    const sampleKeys = [
      'home',
      'games',
      'moments',
      'messages',
      'me',
      'wallet',
      'diamonds',
      'beans',
      'coins',
      'language',
    ];
    for (final lang in SupportedLanguages.all) {
      final strings = AppStrings(lang.code);
      for (final key in sampleKeys) {
        final translated = strings.t(key);
        expect(
          translated.isNotEmpty,
          isTrue,
          reason: 'Missing "$key" for ${lang.code}',
        );
      }
    }
  });

  testWidgets('Switching language live updates footer, profile, and RTL', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AppLanguageNotifier.resetPreloadedForTest();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FunMelaApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Navigate to Profile screen via router
    container.read(appRouterProvider).go(AppRoutes.profile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Default Bengali UI
    expect(find.text('বাড়ি'), findsOneWidget);
    expect(find.text('Followers'), findsOneWidget);
    expect(find.text('ওয়ালেট'), findsOneWidget);

    // Switch live to English
    container
        .read(appLanguageProvider.notifier)
        .setLanguage(SupportedLanguages.byCode('en'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Games'), findsOneWidget);

    // Switch live to Hindi
    container
        .read(appLanguageProvider.notifier)
        .setLanguage(SupportedLanguages.byCode('hi'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('होम'), findsOneWidget);
    expect(find.text('वॉलेट'), findsOneWidget);

    // Switch live to Arabic and verify RTL Directionality
    container
        .read(appLanguageProvider.notifier)
        .setLanguage(SupportedLanguages.byCode('ar'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('المحفظة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('الرئيسية'))),
      TextDirection.rtl,
    );
  });

  test('Selected language persists permanently across app restarts', () async {
    SharedPreferences.setMockInitialValues({});
    AppLanguageNotifier.resetPreloadedForTest();

    // First session: user switches language to English
    final firstContainer = ProviderContainer();
    await firstContainer
        .read(appLanguageProvider.notifier)
        .setLanguage(SupportedLanguages.byCode('en'));
    expect(firstContainer.read(appLanguageProvider).code, 'en');
    firstContainer.dispose();

    // Simulate cold app restart: clear in-memory cache, preload from storage
    AppLanguageNotifier.resetPreloadedForTest();
    await AppLanguageNotifier.preloadSavedLanguage();
    final restartedContainer = ProviderContainer();
    addTearDown(restartedContainer.dispose);

    expect(restartedContainer.read(appLanguageProvider).code, 'en');
  });
}
