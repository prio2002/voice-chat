import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/features/room/domain/voice_audio_engine.dart';
import 'package:my_voice/features/room/domain/voice_room_models.dart';
import 'package:my_voice/features/room/domain/voice_room_repository.dart';
import 'package:my_voice/features/room/presentation/voice_room_providers.dart';

class FakeVoiceAudioEngine implements VoiceAudioEngine {
  final _events = StreamController<VoiceAudioEvent>.broadcast();
  bool initialized = false;
  bool joined = false;
  bool isPublisher = false;
  bool isMuted = false;
  bool isSpeakerphoneOn = true;
  String? lastToken;
  String? lastChannel;

  @override
  Stream<VoiceAudioEvent> get events => _events.stream;

  void emitEvent(VoiceAudioEvent event) => _events.add(event);

  @override
  Future<void> initialize({required String appId}) async {
    initialized = true;
  }

  @override
  Future<void> joinChannel({
    required String token,
    required String channelName,
    required int uid,
    required bool isPublisher,
  }) async {
    lastToken = token;
    lastChannel = channelName;
    this.isPublisher = isPublisher;
    joined = true;
    _events.add(
      const VoiceConnectionChangedEvent(VoiceConnectionStatus.connected),
    );
  }

  @override
  Future<void> renewToken(String token) async {
    lastToken = token;
  }

  @override
  Future<void> setRole({required bool isPublisher}) async {
    this.isPublisher = isPublisher;
  }

  @override
  Future<void> setLocalAudioMuted(bool muted) async {
    isMuted = muted;
  }

  @override
  Future<void> setSpeakerphoneOn(bool enabled) async {
    isSpeakerphoneOn = enabled;
  }

  @override
  Future<void> leaveChannel() async {
    joined = false;
    _events.add(
      const VoiceConnectionChangedEvent(VoiceConnectionStatus.disconnected),
    );
  }

  @override
  Future<void> dispose() async {
    await _events.close();
  }
}

class FakeVoiceRoomRepository implements VoiceRoomRepository {
  FakeVoiceRoomRepository({this.failTokenRequest = false});

  bool failTokenRequest;
  final _participantsController =
      StreamController<List<RoomParticipant>>.broadcast();
  final List<RoomParticipant> _participants = [];
  int tokenRequests = 0;

  void emitParticipants(List<RoomParticipant> list) {
    _participants
      ..clear()
      ..addAll(list);
    _participantsController.add(List.unmodifiable(_participants));
  }

  @override
  Future<VoiceRoomItem> createRoom({
    required String title,
    required String category,
    required String description,
  }) async {
    return VoiceRoomItem(
      id: 'room-new',
      agoraChannelName: 'myvoice_room_new',
      title: title,
      category: category,
      hostName: 'Prio',
      hostInitials: 'PR',
      accentColor: const Color(0xFF7C4DFF),
      listenerCount: 1,
      speakerCount: 1,
      description: description,
    );
  }

  @override
  Future<void> joinRoom({
    required String roomId,
    RoomRole role = RoomRole.listener,
    int? seatNumber,
  }) async {
    _participants.removeWhere((p) => p.userId == 'me');
    _participants.add(
      RoomParticipant(
        userId: 'me',
        displayName: 'Prio',
        initials: 'PR',
        avatarColor: const Color(0xFF7C4DFF),
        role: role,
        seatNumber: seatNumber,
      ),
    );
    _participantsController.add(List.unmodifiable(_participants));
  }

  @override
  Future<void> leaveRoom({required String roomId}) async {
    _participants.removeWhere((p) => p.userId == 'me');
    _participantsController.add(List.unmodifiable(_participants));
  }

  @override
  Future<void> takeSeat({
    required String roomId,
    required int seatNumber,
  }) async {
    final idx = _participants.indexWhere((p) => p.userId == 'me');
    if (idx != -1) {
      _participants[idx] = _participants[idx].copyWith(
        role: RoomRole.speaker,
        seatNumber: seatNumber,
      );
      _participantsController.add(List.unmodifiable(_participants));
    }
  }

  @override
  Future<void> leaveSeat({required String roomId}) async {
    final idx = _participants.indexWhere((p) => p.userId == 'me');
    if (idx != -1) {
      _participants[idx] = _participants[idx].copyWith(
        role: RoomRole.listener,
        clearSeat: true,
        isMuted: false,
      );
      _participantsController.add(List.unmodifiable(_participants));
    }
  }

  @override
  Future<void> setMuted({
    required String roomId,
    required bool isMuted,
  }) async {
    final idx = _participants.indexWhere((p) => p.userId == 'me');
    if (idx != -1) {
      _participants[idx] = _participants[idx].copyWith(isMuted: isMuted);
      _participantsController.add(List.unmodifiable(_participants));
    }
  }

  @override
  Stream<List<RoomParticipant>> watchParticipants({required String roomId}) =>
      _participantsController.stream;

  @override
  Future<AgoraTokenPayload> requestAgoraToken({
    required String channelName,
    required int uid,
    required bool isPublisher,
  }) async {
    tokenRequests++;
    if (failTokenRequest) {
      throw const VoiceRoomFailure('Edge Function unreachable');
    }
    return AgoraTokenPayload(
      token: 'tok_${isPublisher ? 'pub' : 'sub'}_$tokenRequests',
      appId: 'test_agora_app_id',
      channelName: channelName,
      uid: uid,
      isPublisher: isPublisher,
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
    );
  }

  Future<void> dispose() async {
    await _participantsController.close();
  }
}

void main() {
  test('Full Agora voice room lifecycle: join, 8 seats, role switch, mute, realtime, leave',
      () async {
    final repo = FakeVoiceRoomRepository();
    final engine = FakeVoiceAudioEngine();

    final room = await repo.createRoom(
      title: 'Bangla Acoustic Night',
      category: 'Music',
      description: 'Live guitars',
    );

    final controller = VoiceRoomController(
      room: room,
      currentUserId: 'me',
      currentUserName: 'Prio',
      currentUserInitials: 'PR',
      repository: repo,
      audioEngineFactory: () => engine,
    );

    // 1. Join as Audience (subscriber token)
    await controller.connect();
    await Future<void>.delayed(Duration.zero);

    expect(engine.initialized, isTrue);
    expect(engine.joined, isTrue);
    expect(engine.isPublisher, isFalse);
    expect(engine.lastToken, 'tok_sub_1');
    expect(controller.state.connectionStatus, VoiceConnectionStatus.connected);
    expect(controller.state.myRole, RoomRole.listener);
    expect(controller.state.seats.length, 8);

    // 2. Real-time participant update: another speaker takes seat 1
    repo.emitParticipants([
      const RoomParticipant(
        userId: 'host-1',
        displayName: 'Rafi',
        initials: 'RF',
        avatarColor: Color(0xFFFF4D8D),
        role: RoomRole.host,
        seatNumber: 1,
      ),
      const RoomParticipant(
        userId: 'me',
        displayName: 'Prio',
        initials: 'PR',
        avatarColor: Color(0xFF7C4DFF),
        role: RoomRole.listener,
      ),
    ]);
    await Future<void>.delayed(Duration.zero);
    expect(controller.state.seats[0].displayName, 'Rafi');
    expect(controller.state.audienceCount, 1);

    // 3. Take Seat 5 -> upgrades role to Speaker + renews publisher token
    await controller.toggleSeat(controller.state.seats[4]);
    await Future<void>.delayed(Duration.zero);
    expect(controller.state.myRole, RoomRole.speaker);
    expect(controller.state.mySeatNumber, 5);
    expect(engine.isPublisher, isTrue);
    expect(engine.lastToken, 'tok_pub_2');

    // 4. Mute & Unmute
    await controller.toggleMute();
    expect(controller.state.isMuted, isTrue);
    expect(engine.isMuted, isTrue);

    await controller.toggleMute();
    expect(controller.state.isMuted, isFalse);
    expect(engine.isMuted, isFalse);

    // 5. Leave seat -> demotes back to Audience
    await controller.leaveSeat();
    expect(controller.state.myRole, RoomRole.listener);
    expect(controller.state.mySeatNumber, isNull);
    expect(engine.isPublisher, isFalse);

    // 6. Leave room -> disconnects Agora channel
    await controller.leaveRoom();
    expect(engine.joined, isFalse);
    expect(
      controller.state.connectionStatus,
      VoiceConnectionStatus.disconnected,
    );

    controller.dispose();
    await repo.dispose();
  });

  test('Handles Agora token / connection errors cleanly and supports retry',
      () async {
    final repo = FakeVoiceRoomRepository(failTokenRequest: true);
    final engine = FakeVoiceAudioEngine();

    final controller = VoiceRoomController(
      room: const VoiceRoomItem(
        id: 'room-retry-test',
        agoraChannelName: 'funmela_retry_test',
        title: 'Retry Test Room',
        category: 'Chill',
        hostName: 'Prio',
        hostInitials: 'PR',
        accentColor: Color(0xFF7C4DFF),
        listenerCount: 1,
        speakerCount: 0,
        description: 'Retry test room.',
      ),
      currentUserId: 'me',
      currentUserName: 'Prio',
      currentUserInitials: 'PR',
      repository: repo,
      audioEngineFactory: () => engine,
    );

    await controller.connect();
    expect(controller.state.connectionStatus, VoiceConnectionStatus.error);
    expect(controller.state.errorMessage, 'Edge Function unreachable');

    // Retry after backend recovers
    repo.failTokenRequest = false;
    await controller.connect();
    await Future<void>.delayed(Duration.zero);

    expect(controller.state.connectionStatus, VoiceConnectionStatus.connected);
    expect(controller.state.errorMessage, isNull);

    controller.dispose();
    await repo.dispose();
  });
}
