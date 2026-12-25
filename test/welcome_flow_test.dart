import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/core/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Welcome screen shows social/phone/email login without removed quick registration button',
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

    container.read(appRouterProvider).go(AppRoutes.login);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('লাইভ ভয়েস রুম, আসল বন্ধুত্ব'), findsAtLeastNWidgets(1));
    expect(find.text('দ্রুত রেজিস্ট্রেশন'), findsNothing);
  });
}
