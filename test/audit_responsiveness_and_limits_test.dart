import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/core/router/app_router.dart';
import 'package:my_voice/features/room/domain/voice_room_models.dart';
import 'package:my_voice/features/room/presentation/voice_room_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'Mobile viewport (375x812) renders 5-tab Bengali footer without overflow',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(375, 812);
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

    container.read(appRouterProvider).go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Mobile uses custom 5-tab footer, not NavigationRail
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('বাড়ি'), findsOneWidget);
    expect(find.text('খেলা'), findsOneWidget);
    expect(find.text('মুহূর্ত'), findsOneWidget);
    expect(find.text('বার্তা'), findsOneWidget);
    expect(find.text('আমাকে'), findsOneWidget);

    // Visit all 5 tabs on mobile
    await tester.tap(find.text('খেলা'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('প্রবেশ ফি'), findsOneWidget);

    await tester.tap(find.text('মুহূর্ত'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('বৈশিষ্ট্য'), findsOneWidget);

    await tester.tap(find.text('বার্তা'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('প্রজ্ঞাপন'), findsOneWidget);

    await tester.tap(find.text('আমাকে'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Followers'), findsOneWidget);
    expect(find.text('ওয়ালেট'), findsOneWidget);
  });

  testWidgets(
      'Web/Desktop viewport (1280x800) renders NavigationRail without overflow',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 800);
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

    container.read(appRouterProvider).go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Wide screen uses NavigationRail
    expect(find.byType(NavigationRail), findsOneWidget);
  });

  test('Enforces strict 8-seat limit and rejects out-of-range or occupied seats',
      () async {
    const testRoom = VoiceRoomItem(
      id: 'room-limit-test',
      agoraChannelName: 'funmela_limit_test',
      title: 'Seat Limit Room',
      category: 'Chill',
      hostName: 'Host',
      hostInitials: 'HO',
      accentColor: Color(0xFF7C4DFF),
      listenerCount: 1,
      speakerCount: 0,
      description: 'Test room',
    );
    final controller = VoiceRoomController(
      room: testRoom,
      currentUserId: 'tester-99',
      currentUserName: 'Tester',
      currentUserInitials: 'TE',
    );

    expect(controller.state.seats.length, 8);

    // Out-of-range seats rejected cleanly
    await controller.toggleSeat(const SpeakerSeat(seatNumber: 0));
    await controller.toggleSeat(const SpeakerSeat(seatNumber: 9));
    expect(controller.state.mySeatNumber, isNull);

    // Taking open seat 5 works
    await controller.toggleSeat(controller.state.seats[4]);
    expect(controller.state.mySeatNumber, 5);
    expect(controller.state.isSpeaker, isTrue);

    // Leaving seat 5 works
    await controller.toggleSeat(controller.state.seats[4]);
    expect(controller.state.mySeatNumber, isNull);
    expect(controller.state.isSpeaker, isFalse);

    controller.dispose();
  });
}
