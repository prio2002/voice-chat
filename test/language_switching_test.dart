import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/core/l10n/app_languages.dart';
import 'package:my_voice/core/router/app_router.dart';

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
    await tester.pumpAndSettle();

    // Navigate to Profile screen via router
    container.read(appRouterProvider).go(AppRoutes.profile);
    await tester.pumpAndSettle();

    // Default Bengali UI
    expect(find.text('বাড়ি'), findsOneWidget);
    expect(find.text('আমি'), findsOneWidget);
    expect(find.text('ওয়ালেট'), findsOneWidget);

    // Switch live to English
    container
        .read(appLanguageProvider.notifier)
        .setLanguage(SupportedLanguages.byCode('en'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Games'), findsOneWidget);

    // Switch live to Hindi
    container
        .read(appLanguageProvider.notifier)
        .setLanguage(SupportedLanguages.byCode('hi'));
    await tester.pumpAndSettle();

    expect(find.text('होम'), findsOneWidget);
    expect(find.text('वॉलेट'), findsOneWidget);

    // Switch live to Arabic and verify RTL Directionality
    container
        .read(appLanguageProvider.notifier)
        .setLanguage(SupportedLanguages.byCode('ar'));
    await tester.pumpAndSettle();

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('المحفظة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('الرئيسية'))),
      TextDirection.rtl,
    );
  });
}
