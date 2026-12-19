import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_voice/app.dart';

void main() {
  setUpAll(() {
    // Prevent GoogleFonts from attempting HTTP downloads in headless unit tests.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('MyVoiceApp renders the architecture setup screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MyVoiceApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MyVoice'), findsOneWidget);
    expect(
      find.textContaining('Project architecture initialized.'),
      findsOneWidget,
    );
  });
}
