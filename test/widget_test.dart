import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/core/config/demo_showcase_config.dart';
import 'package:my_voice/core/router/app_router.dart';
import 'package:my_voice/features/room/domain/voice_room_models.dart';
import 'package:my_voice/features/room/presentation/voice_room_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('FunMela navigation flow: Splash -> Welcome -> Home -> Voice Room',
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

    // 1. Splash screen renders cleanly
    expect(find.text('Fun Star'), findsOneWidget);
    expect(find.text('শুরু করুন'), findsOneWidget);

    // 2. Navigate to Welcome screen
    await tester.tap(find.text('শুরু করুন'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('লাইভ ভয়েস রুম, আসল বন্ধুত্ব'), findsOneWidget);

    // 3. Navigate to Home screen
    container.read(appRouterProvider).go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    if (kEnableShowcaseDemoData) {
      expect(find.text(sampleVoiceRooms.first.title), findsOneWidget);
    } else {
      expect(find.text('এখনো কোনো লাইভ ভয়েস রুম নেই'), findsOneWidget);
    }

    // 4. Create a real room and open VoiceRoomScreen with 8 clean seats
    const room = VoiceRoomItem(
      id: 'room-test-live',
      agoraChannelName: 'funmela_test_live',
      title: 'Test Live Room',
      category: 'Chill',
      hostName: 'Rafi Hasan',
      hostInitials: 'RH',
      accentColor: Color(0xFF7C4DFF),
      listenerCount: 1,
      speakerCount: 0,
      description: 'Live voice room',
    );
    await container.read(liveRoomsProvider.notifier).addRoom(room);
    container.read(appRouterProvider).push('/room/${room.id}', extra: room);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Seat 5'), findsOneWidget);
  });
}
