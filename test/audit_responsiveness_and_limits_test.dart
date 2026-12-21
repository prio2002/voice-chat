import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/app.dart';
import 'package:my_voice/features/room/domain/voice_room_models.dart';
import 'package:my_voice/features/room/presentation/voice_room_providers.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Mobile viewport (375x812) renders 5-tab Bengali footer without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: FunMelaApp()));
    await tester.tap(find.text('শুরু করুন'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Preview App UI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview App UI'));
    await tester.pumpAndSettle();

    // Mobile uses custom 5-tab footer, not NavigationRail
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('বাড়ি'), findsOneWidget);
    expect(find.text('খেলা'), findsOneWidget);
    expect(find.text('মুহূর্ত'), findsOneWidget);
    expect(find.text('বার্তা'), findsOneWidget);
    expect(find.text('আমাকে'), findsOneWidget);

    // Visit all 5 tabs on mobile
    await tester.tap(find.text('খেলা'));
    await tester.pumpAndSettle();
    expect(find.text('প্রবেশ ফি'), findsOneWidget);
    expect(find.text('বহুজন'), findsOneWidget);
    expect(find.text('1 vs 1'), findsOneWidget);

    await tester.tap(find.text('মুহূর্ত'));
    await tester.pumpAndSettle();
    expect(find.text('বৈশিষ্ট্য'), findsOneWidget);

    await tester.tap(find.text('বার্তা'));
    await tester.pumpAndSettle();
    expect(find.text('প্রজ্ঞাপন'), findsOneWidget);

    await tester.tap(find.text('আমাকে'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('আমি'), findsOneWidget);
    expect(find.text('অনুগামী'), findsOneWidget);
    expect(find.text('ওয়ালেট'), findsOneWidget);

    // Open Wallet and verify all 3 tabs (ডায়মন্ড, বিনস, মুদ্রা)
    await tester.tap(find.text('ওয়ালেট'));
    await tester.pumpAndSettle();
    expect(find.text('ডায়মন্ড'), findsOneWidget);
    expect(find.text('13.10 BDT রিচার্জ করুন'), findsOneWidget);

    await tester.tap(find.text('বিনস'));
    await tester.pumpAndSettle();
    expect(find.text('বিনকে হীরাতে বদলান'), findsOneWidget);

    await tester.tap(find.text('মুদ্রা'));
    await tester.pumpAndSettle();
    expect(find.text('বিনিময় কাস্টমাইজ করুন'), findsOneWidget);
  });

  testWidgets('Web/Desktop viewport (1280x800) renders NavigationRail without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: FunMelaApp()));
    await tester.tap(find.text('শুরু করুন'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ইমেইল ও পাসওয়ার্ড'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Preview App UI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview App UI'));
    await tester.pumpAndSettle();

    // Wide screen uses NavigationRail
    expect(find.byType(NavigationRail), findsOneWidget);

    // Open Voice Room on wide screen
    await tester.tap(find.text('Late Night Bangla Adda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Seat 8'), findsOneWidget);
  });

  test('Enforces strict 8-seat limit and rejects out-of-range or occupied seats',
      () async {
    final controller = VoiceRoomController(
      room: sampleVoiceRooms.first,
      currentUserId: 'me',
      currentUserName: 'Prio',
      currentUserInitials: 'PR',
    );
    addTearDown(controller.dispose);

    expect(controller.state.seats.length, 8);

    // Reject out-of-range seats (0 and 9)
    await controller.toggleSeat(const SpeakerSeat(seatNumber: 9));
    expect(controller.state.errorMessage, contains('Only 8 seats exist'));
    expect(controller.state.mySeatNumber, isNull);

    await controller.toggleSeat(const SpeakerSeat(seatNumber: 0));
    expect(controller.state.errorMessage, contains('Only 8 seats exist'));

    // Reject already occupied seat 1
    await controller.toggleSeat(controller.state.seats[0]);
    expect(controller.state.errorMessage, contains('already occupied'));
    expect(controller.state.mySeatNumber, isNull);

    // Claim valid open seat 8
    await controller.toggleSeat(controller.state.seats[7]);
    expect(controller.state.mySeatNumber, 8);
    expect(controller.state.myRole, RoomRole.speaker);
  });
}
