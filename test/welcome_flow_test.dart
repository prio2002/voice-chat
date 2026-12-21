import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/core/l10n/app_languages.dart';
import 'package:my_voice/features/auth/domain/auth_repository.dart';
import 'package:my_voice/features/auth/presentation/auth_providers.dart';
import 'package:my_voice/features/profile/presentation/profile_customization_provider.dart';

import 'auth_flow_test.dart' show FakeAuthRepository;

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> openWelcome(WidgetTester tester, {AuthRepository? repo}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const MyVoiceApp(),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('শুরু করুন'));
    await tester.pumpAndSettle();
  }

  testWidgets('Welcome screen switches language live across all 17 languages',
      (tester) async {
    await openWelcome(tester);
    expect(find.text('দ্রুত রেজিস্ট্রেশন'), findsOneWidget);
    expect(find.text('Google দিয়ে চালিয়ে যান'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MyVoiceApp)),
    );
    for (final lang in SupportedLanguages.all) {
      container.read(appLanguageProvider.notifier).setLanguage(lang);
      await tester.pumpAndSettle();
      final strings = AppStrings(lang.code);
      expect(find.text(strings.t('quick_reg')), findsOneWidget,
          reason: 'quick_reg missing for ${lang.code}');
      expect(
        find.text(strings.t('continue_with').replaceAll('{p}', 'Google')),
        findsOneWidget,
      );
      expect(strings.t('terms'), isNot('terms'));
    }
  });

  testWidgets('Social sign-in explains setup when Supabase is not configured',
      (tester) async {
    await openWelcome(tester);
    await tester.tap(find.text('Google দিয়ে চালিয়ে যান'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Supabase'), findsOneWidget);
  });

  testWidgets('Social sign-in starts the OAuth flow when backend is configured',
      (tester) async {
    final repo = FakeAuthRepository();
    addTearDown(repo.dispose);
    await openWelcome(tester, repo: repo);

    await tester.tap(find.text('Facebook দিয়ে চালিয়ে যান'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('X দিয়ে চালিয়ে যান'));
    await tester.pumpAndSettle();

    expect(repo.socialRequests, [SocialProvider.facebook, SocialProvider.twitter]);
  });

  testWidgets('Phone login sends SMS code, verifies it and opens Home',
      (tester) async {
    final repo = FakeAuthRepository();
    addTearDown(repo.dispose);
    await openWelcome(tester, repo: repo);

    await tester.tap(find.text('মোবাইল নম্বর দিয়ে চালিয়ে যান'));
    await tester.pumpAndSettle();

    // Invalid number is rejected locally.
    await tester.enterText(find.byType(TextField).first, '12');
    await tester.tap(find.text('কোড পাঠান'));
    await tester.pumpAndSettle();
    expect(find.text('সঠিক মোবাইল নম্বর দিন'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '01711 000000');
    await tester.tap(find.text('কোড পাঠান'));
    await tester.pumpAndSettle();
    expect(repo.otpRequests, ['+8801711000000']);
    expect(find.text('ভেরিফিকেশন কোড দিন'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '123456');
    await tester.tap(find.text('যাচাই করুন'));
    await tester.pumpAndSettle();
    expect(find.text('Late Night Bangla Adda'), findsOneWidget);
  });

  testWidgets('Quick registration wizard creates a real profile and wallet currency',
      (tester) async {
    await openWelcome(tester);

    await tester.tap(find.text('দ্রুত রেজিস্ট্রেশন'));
    await tester.pumpAndSettle();

    // Step 1: nickname, gender.
    await tester.enterText(find.byType(TextField).first, 'Nadia Voice');
    await tester.tap(find.text('মেয়ে'));
    await tester.pump();
    await tester.tap(find.text('পরবর্তী'));
    await tester.pumpAndSettle();

    // Step 2: country → Nigeria (recommended list).
    expect(find.text('আপনার দেশ বেছে নিন 🌍'), findsOneWidget);
    await tester.tap(find.text('Nigeria').first);
    await tester.pump();
    await tester.tap(find.text('পরবর্তী'));
    await tester.pumpAndSettle();

    // Step 3: pick interests, then complete.
    await tester.tap(find.text('গান'));
    await tester.pump();
    await tester.tap(find.text('রেজিস্ট্রেশন সম্পন্ন করুন'));
    await tester.pumpAndSettle();

    expect(find.text('Late Night Bangla Adda'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MyVoiceApp)),
    );
    final user = container.read(authControllerProvider).user;
    expect(user?.displayName, 'Nadia Voice');
    final profile = container.read(profileCustomizationProvider);
    expect(profile.gender, 'female');
    expect(profile.countryCode, 'NG');
    expect(profile.interests, ['tag_music']);
    expect(container.read(appCurrencyProvider).currencyCode, 'NGN');
  });

  testWidgets('Setup requires a nickname before continuing', (tester) async {
    await openWelcome(tester);
    await tester.tap(find.text('দ্রুত রেজিস্ট্রেশন'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.tap(find.text('পরবর্তী'));
    await tester.pumpAndSettle();
    expect(find.text('ডাকনাম লিখুন'), findsOneWidget);
    expect(find.text('আপনার দেশ বেছে নিন 🌍'), findsNothing);
  });
}
