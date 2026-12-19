import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('MyVoice navigation flow: Splash -> Login -> Home -> Voice Room', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MyVoiceApp(),
      ),
    );

    // 1. Splash screen renders
    expect(find.text('MyVoice'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // 2. Navigate to Login screen
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);

    // 3. Navigate to Home screen via Preview App UI
    await tester.ensureVisible(find.text('Preview App UI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview App UI'));
    await tester.pumpAndSettle();
    expect(find.text('Popular Voice Rooms'), findsOneWidget);

    // 4. Open a Voice Room
    await tester.scrollUntilVisible(
      find.text('Late Night Bangla Adda'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Late Night Bangla Adda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Late Night Bangla Adda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Seat 5'), findsOneWidget);
  });
}
