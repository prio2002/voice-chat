import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/demo_showcase_config.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/data/test_users_registry.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/agora_voice_audio_engine.dart';
import '../data/supabase_voice_room_repository.dart';
import '../domain/voice_audio_engine.dart';
import '../domain/voice_room_models.dart';
import '../domain/voice_room_repository.dart';

/// Persists real user-created voice rooms locally, with optional showcase demo rooms.
class LiveRoomsController extends Notifier<List<VoiceRoomItem>> {
  static const String _storageKey = 'funmela_created_voice_rooms_v1';

  @override
  List<VoiceRoomItem> build() {
    Future.microtask(_loadSavedRooms);
    return kEnableShowcaseDemoData ? sampleVoiceRooms : const [];
  }

  Future<void> _loadSavedRooms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final loaded = decoded
          .whereType<Map<String, dynamic>>()
          .map(VoiceRoomItem.fromJson)
          .toList();
      if (kEnableShowcaseDemoData) {
        final existingIds = loaded.map((r) => r.id).toSet();
        state = [
          ...loaded,
          ...sampleVoiceRooms.where((r) => !existingIds.contains(r.id)),
        ];
      } else {
        state = loaded;
      }
    } catch (_) {
      // Ignore storage errors in test environments.
    }
  }

  Future<void> _saveRooms(List<VoiceRoomItem> rooms) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(rooms.map((r) => r.toJson()).toList()),
      );
    } catch (_) {
      // Ignore storage errors in test environments.
    }
  }

  Future<void> addRoom(VoiceRoomItem room) async {
    final updated = [room, ...state.where((r) => r.id != room.id)];
    state = updated;
    await _saveRooms(updated);
  }

  Future<void> removeRoom(String roomId) async {
    final updated = state.where((r) => r.id != roomId).toList();
    state = updated;
    await _saveRooms(updated);
  }
}

final liveRoomsProvider =
    NotifierProvider<LiveRoomsController, List<VoiceRoomItem>>(
  LiveRoomsController.new,
);

/// Holds the currently minimized ("Keep") voice room so the user can browse
/// the app and jump back into the room from the floating mini-bubble.
class MinimizedRoomController extends Notifier<VoiceRoomItem?> {
  @override
  VoiceRoomItem? build() => null;

  void keepRoom(VoiceRoomItem room) => state = room;

  void clear() => state = null;
}

final minimizedRoomProvider =
    NotifierProvider<MinimizedRoomController, VoiceRoomItem?>(
  MinimizedRoomController.new,
);

/// Provides the [VoiceRoomRepository] when Supabase is configured, or `null` in UI preview mode.
final voiceRoomRepositoryProvider = Provider<VoiceRoomRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) return null;
  return SupabaseVoiceRoomRepository(client);
});

/// Factory provider for [VoiceAudioEngine] so tests can inject a fake engine.
final voiceAudioEngineFactoryProvider = Provider<VoiceAudioEngine Function()>((
  ref,
) {
  return AgoraVoiceAudioEngine.new;
});

/// Live state for an active Voice Room session.
class VoiceRoomState {
  const VoiceRoomState({
    required this.room,
    required this.seats,
    required this.participants,
    required this.messages,
    this.connectionStatus = VoiceConnectionStatus.disconnected,
    this.myRole = RoomRole.listener,
    this.mySeatNumber,
    this.isMuted = false,
    this.isSpeakerphoneOn = true,
    this.errorMessage,
    this.isLiveAudioMode = false,
  });

  final VoiceRoomItem room;
  final List<SpeakerSeat> seats;
  final List<RoomParticipant> participants;
  final List<RoomChatMessage> messages;
  final VoiceConnectionStatus connectionStatus;
  final RoomRole myRole;
  final int? mySeatNumber;
  final bool isMuted;
  final bool isSpeakerphoneOn;
  final String? errorMessage;
  final bool isLiveAudioMode;

  bool get isSpeaker => myRole == RoomRole.host || myRole == RoomRole.speaker;

  int get speakerCount => seats.where((s) => s.isOccupied).length;

  int get audienceCount =>
      participants.where((p) => p.role == RoomRole.listener).length;

  VoiceRoomState copyWith({
    VoiceRoomItem? room,
    List<SpeakerSeat>? seats,
    List<RoomParticipant>? participants,
    List<RoomChatMessage>? messages,
    VoiceConnectionStatus? connectionStatus,
    RoomRole? myRole,
    int? mySeatNumber,
    bool clearMySeat = false,
    bool? isMuted,
    bool? isSpeakerphoneOn,
    String? errorMessage,
    bool clearError = false,
    bool? isLiveAudioMode,
  }) {
    return VoiceRoomState(
      room: room ?? this.room,
      seats: seats ?? this.seats,
      participants: participants ?? this.participants,
      messages: messages ?? this.messages,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      myRole: myRole ?? this.myRole,
      mySeatNumber: clearMySeat ? null : (mySeatNumber ?? this.mySeatNumber),
      isMuted: isMuted ?? this.isMuted,
      isSpeakerphoneOn: isSpeakerphoneOn ?? this.isSpeakerphoneOn,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLiveAudioMode: isLiveAudioMode ?? this.isLiveAudioMode,
    );
  }
}

/// Manages Agora RTC connection, 8 speaker seats, audience/speaker role switching,
/// mute/unmute, real-time participants, and error handling for a voice room.
class VoiceRoomController extends ChangeNotifier {
  VoiceRoomController({
    required VoiceRoomItem room,
    required this.currentUserId,
    required this.currentUserName,
    required this.currentUserInitials,
    this.repository,
    VoiceAudioEngine Function()? audioEngineFactory,
  }) : _audioEngineFactory = audioEngineFactory ?? AgoraVoiceAudioEngine.new {
    _state = _buildInitialState(room);
  }

  final String currentUserId;
  final String currentUserName;
  final String currentUserInitials;
  final VoiceRoomRepository? repository;
  final VoiceAudioEngine Function() _audioEngineFactory;

  late VoiceRoomState _state;
  VoiceRoomState get state => _state;

  VoiceAudioEngine? _engine;
  StreamSubscription<VoiceAudioEvent>? _audioSub;
  StreamSubscription<List<RoomParticipant>>? _participantsSub;
  bool _disposed = false;
  bool _hasLeftRoom = false;

  int get _agoraUid {
    final testAccount = TestUsersRegistry.findByUserId(currentUserId);
    if (testAccount != null) return testAccount.agoraUid;
    return currentUserId.hashCode.abs() % 2147483647;
  }

  VoiceRoomState _buildInitialState(VoiceRoomItem room) {
    final isLive = repository != null || AppConfig.isAgoraConfigured;

    // Start with 8 clean empty speaker seats — no fake/demo bots or messages.
    final seats = List.generate(8, (i) => SpeakerSeat(seatNumber: i + 1));

    final messages = [
      RoomChatMessage(
        id: 'sys-1',
        senderName: 'System',
        content: 'Welcome to ${room.title}! Tap any open seat to speak.',
        timestampLabel: 'Now',
        isSystem: true,
      ),
    ];

    return VoiceRoomState(
      room: room,
      seats: seats,
      participants: const <RoomParticipant>[],
      messages: messages,
      connectionStatus: isLive
          ? VoiceConnectionStatus.connecting
          : VoiceConnectionStatus.connected,
      isLiveAudioMode: isLive,
    );
  }

  /// Joins the room in Supabase (when configured) or directly via Agora RTC
  /// (when testing with the 5 QA accounts and AGORA_APP_ID).
  Future<void> connect({bool joinAsHost = false}) async {
    final repo = repository;
    if (repo == null) {
      if (!AppConfig.isAgoraConfigured) return;
      await _connectDirectAgoraTestMode();
      return;
    }

    _update(
      _state.copyWith(
        connectionStatus: VoiceConnectionStatus.connecting,
        clearError: true,
      ),
    );

    try {
      final initialRole = joinAsHost ? RoomRole.host : RoomRole.listener;
      final initialSeat = joinAsHost ? 1 : null;

      await repo.joinRoom(
        roomId: _state.room.id,
        role: initialRole,
        seatNumber: initialSeat,
      );

      await _participantsSub?.cancel();
      _participantsSub = repo
          .watchParticipants(roomId: _state.room.id)
          .listen(
            _applyParticipantSnapshot,
            onError: (Object error) {
              _update(
                _state.copyWith(
                  errorMessage: 'Lost real-time participant sync.',
                ),
              );
            },
          );

      final isPublisher = initialRole != RoomRole.listener;
      final tokenPayload = await repo.requestAgoraToken(
        channelName: _state.room.agoraChannelName,
        uid: _agoraUid,
        isPublisher: isPublisher,
      );

      final appId = tokenPayload.appId.isNotEmpty
          ? tokenPayload.appId
          : AppConfig.agoraAppId;

      _engine ??= _audioEngineFactory();
      await _engine!.initialize(appId: appId);

      await _audioSub?.cancel();
      _audioSub = _engine!.events.listen(_handleAudioEvent);

      await _engine!.joinChannel(
        token: tokenPayload.token,
        channelName: tokenPayload.channelName,
        uid: tokenPayload.uid,
        isPublisher: isPublisher,
      );

      await _engine!.setSpeakerphoneOn(_state.isSpeakerphoneOn);

      _update(
        _state.copyWith(
          myRole: initialRole,
          mySeatNumber: initialSeat,
          clearMySeat: initialSeat == null,
          clearError: true,
        ),
      );
    } on VoiceRoomFailure catch (e) {
      _update(
        _state.copyWith(
          connectionStatus: VoiceConnectionStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      _update(
        _state.copyWith(
          connectionStatus: VoiceConnectionStatus.error,
          errorMessage: 'Failed to connect to live voice room. Please retry.',
        ),
      );
    }
  }

  /// Toggles taking an open seat (audience -> speaker) or leaving own seat (speaker -> audience).
  Future<void> toggleSeat(SpeakerSeat seat) async {
    if (seat.seatNumber < 1 || seat.seatNumber > 8) {
      _update(
        _state.copyWith(errorMessage: 'Invalid seat number. Only 8 seats exist.'),
      );
      return;
    }

    // Leaving own seat -> switch back to audience
    if (_state.mySeatNumber == seat.seatNumber) {
      await leaveSeat();
      return;
    }

    if (seat.isOccupied) {
      _update(
        _state.copyWith(
          errorMessage: 'Seat ${seat.seatNumber} is already occupied.',
        ),
      );
      return;
    }

    final repo = repository;
    if (repo == null) {
      // UI preview mode
      final updatedSeats = List<SpeakerSeat>.from(_state.seats);
      if (_state.mySeatNumber != null) {
        updatedSeats[_state.mySeatNumber! - 1] =
            updatedSeats[_state.mySeatNumber! - 1].copyWith(clearOccupant: true);
      }
      updatedSeats[seat.seatNumber - 1] = SpeakerSeat(
        seatNumber: seat.seatNumber,
        userId: currentUserId,
        displayName: currentUserName,
        initials: currentUserInitials,
        avatarColor: AppColors.primary,
        isMuted: _state.isMuted,
        isSpeaking: !_state.isMuted,
      );
      _update(
        _state.copyWith(
          seats: updatedSeats,
          myRole: RoomRole.speaker,
          mySeatNumber: seat.seatNumber,
        ),
      );
      return;
    }

    try {
      await repo.takeSeat(roomId: _state.room.id, seatNumber: seat.seatNumber);

      // Upgrade Agora role from Audience -> Broadcaster with a publisher token
      final tokenPayload = await repo.requestAgoraToken(
        channelName: _state.room.agoraChannelName,
        uid: _agoraUid,
        isPublisher: true,
      );
      await _engine?.renewToken(tokenPayload.token);
      await _engine?.setRole(isPublisher: true);
      await _engine?.setLocalAudioMuted(_state.isMuted);

      _update(
        _state.copyWith(
          myRole: RoomRole.speaker,
          mySeatNumber: seat.seatNumber,
          clearError: true,
        ),
      );
    } on VoiceRoomFailure catch (e) {
      _update(_state.copyWith(errorMessage: e.message));
    } catch (_) {
      _update(
        _state.copyWith(
          errorMessage: 'Could not claim seat ${seat.seatNumber}. Try again.',
        ),
      );
    }
  }

  /// Steps down from speaker seat back to audience listener role.
  Future<void> leaveSeat() async {
    if (_state.mySeatNumber == null) return;

    final repo = repository;
    if (repo == null) {
      final updatedSeats = List<SpeakerSeat>.from(_state.seats);
      updatedSeats[_state.mySeatNumber! - 1] =
          updatedSeats[_state.mySeatNumber! - 1].copyWith(clearOccupant: true);
      _update(
        _state.copyWith(
          seats: updatedSeats,
          myRole: RoomRole.listener,
          clearMySeat: true,
          isMuted: false,
        ),
      );
      return;
    }

    try {
      await repo.leaveSeat(roomId: _state.room.id);
      await _engine?.setRole(isPublisher: false);
      await _engine?.setLocalAudioMuted(true);

      _update(
        _state.copyWith(
          myRole: RoomRole.listener,
          clearMySeat: true,
          isMuted: false,
          clearError: true,
        ),
      );
    } on VoiceRoomFailure catch (e) {
      _update(_state.copyWith(errorMessage: e.message));
    }
  }

  /// Mutes or unmutes the local microphone in Agora and Supabase.
  Future<void> toggleMute() async {
    final nextMuted = !_state.isMuted;

    await _engine?.setLocalAudioMuted(nextMuted);
    if (repository != null) {
      try {
        await repository!.setMuted(roomId: _state.room.id, isMuted: nextMuted);
      } on VoiceRoomFailure catch (e) {
        _update(_state.copyWith(errorMessage: e.message));
        return;
      }
    }

    final updatedSeats = List<SpeakerSeat>.from(_state.seats);
    if (_state.mySeatNumber != null) {
      final current = updatedSeats[_state.mySeatNumber! - 1];
      updatedSeats[_state.mySeatNumber! - 1] = current.copyWith(
        isMuted: nextMuted,
        isSpeaking: !nextMuted,
      );
    }

    _update(_state.copyWith(isMuted: nextMuted, seats: updatedSeats));
  }

  /// Toggles loudspeaker vs earpiece routing.
  Future<void> toggleSpeakerphone() async {
    final next = !_state.isSpeakerphoneOn;
    await _engine?.setSpeakerphoneOn(next);
    _update(_state.copyWith(isSpeakerphoneOn: next));
  }

  /// Appends a chat message in the room feed.
  void sendLocalMessage(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final updated = List<RoomChatMessage>.from(_state.messages)
      ..add(
        RoomChatMessage(
          id: 'msg-${_state.messages.length + 1}',
          senderName: currentUserName,
          content: clean,
          timestampLabel: 'Now',
        ),
      );
    _update(_state.copyWith(messages: updated));
  }

  /// Leaves the Agora channel and removes membership from Supabase.
  Future<void> leaveRoom() async {
    if (_hasLeftRoom) return;
    _hasLeftRoom = true;
    await _participantsSub?.cancel();
    await _audioSub?.cancel();
    await _engine?.leaveChannel();
    await repository?.leaveRoom(roomId: _state.room.id);
    _update(
      _state.copyWith(
        connectionStatus: VoiceConnectionStatus.disconnected,
        myRole: RoomRole.listener,
        clearMySeat: true,
      ),
    );
  }

  void _applyParticipantSnapshot(List<RoomParticipant> participants) {
    final seats = List<SpeakerSeat>.generate(
      8,
      (i) => SpeakerSeat(seatNumber: i + 1),
    );

    RoomRole myRole = _state.myRole;
    int? mySeat = _state.mySeatNumber;

    for (final p in participants) {
      if (p.userId == currentUserId) {
        myRole = p.role;
        mySeat = p.seatNumber;
      }
      if (p.seatNumber != null && p.seatNumber! >= 1 && p.seatNumber! <= 8) {
        seats[p.seatNumber! - 1] = SpeakerSeat(
          seatNumber: p.seatNumber!,
          userId: p.userId,
          displayName: p.displayName,
          initials: p.initials,
          avatarColor: p.avatarColor,
          isHost: p.role == RoomRole.host,
          isMuted: p.isMuted,
          isSpeaking: p.isSpeaking && !p.isMuted,
        );
      }
    }

    _update(
      _state.copyWith(
        seats: seats,
        participants: participants,
        myRole: myRole,
        mySeatNumber: mySeat,
        clearMySeat: mySeat == null,
      ),
    );
  }

  Future<void> _handleAudioEvent(VoiceAudioEvent event) async {
    switch (event) {
      case VoiceConnectionChangedEvent(:final status, :final errorMessage):
        _update(
          _state.copyWith(
            connectionStatus: status,
            errorMessage: errorMessage,
            clearError: errorMessage == null,
          ),
        );
      case VoiceActiveSpeakersEvent(:final speakingUids):
        final isLocalSpeaking =
            speakingUids.contains(0) || speakingUids.contains(_agoraUid);
        final updatedSeats = _state.seats.map((seat) {
          if (!seat.isOccupied) return seat;
          final isLocalSeat = seat.userId == currentUserId;
          final seatUid = seat.userId!.hashCode.abs() % 2147483647;
          final speaking = isLocalSeat
              ? isLocalSpeaking && !seat.isMuted
              : speakingUids.contains(seatUid) && !seat.isMuted;
          return seat.copyWith(isSpeaking: speaking);
        }).toList();
        _update(_state.copyWith(seats: updatedSeats));
      case VoiceTokenWillExpireEvent():
        await _refreshToken();
      case VoiceRemoteUserJoinedEvent(:final remoteUid):
        if (repository == null) {
          _seatRemoteAgoraTester(remoteUid);
        }
      case VoiceRemoteUserLeftEvent(:final remoteUid):
        if (repository == null) {
          _removeRemoteAgoraTester(remoteUid);
        }
    }
  }

  Future<void> _connectDirectAgoraTestMode() async {
    _update(
      _state.copyWith(
        connectionStatus: VoiceConnectionStatus.connecting,
        clearError: true,
      ),
    );
    try {
      _engine ??= _audioEngineFactory();
      await _engine!.initialize(appId: AppConfig.agoraAppId);

      await _audioSub?.cancel();
      _audioSub = _engine!.events.listen(_handleAudioEvent);

      final seatIndex = (_agoraUid >= 10001 && _agoraUid <= 10005)
          ? (_agoraUid - 10001)
          : 0;
      final seatNum = seatIndex + 1;

      await _engine!.joinChannel(
        token: '',
        channelName: _state.room.agoraChannelName,
        uid: _agoraUid,
        isPublisher: true,
      );
      await _engine!.setSpeakerphoneOn(_state.isSpeakerphoneOn);

      final updatedSeats = List<SpeakerSeat>.from(_state.seats);
      updatedSeats[seatIndex] = SpeakerSeat(
        seatNumber: seatNum,
        userId: currentUserId,
        displayName: currentUserName,
        initials: currentUserInitials,
        avatarColor: AppColors.primary,
        isHost: seatNum == 1,
        isMuted: _state.isMuted,
        isSpeaking: !_state.isMuted,
      );

      _update(
        _state.copyWith(
          seats: updatedSeats,
          myRole: seatNum == 1 ? RoomRole.host : RoomRole.speaker,
          mySeatNumber: seatNum,
          clearError: true,
        ),
      );
    } on VoiceRoomFailure catch (e) {
      _update(
        _state.copyWith(
          connectionStatus: VoiceConnectionStatus.error,
          errorMessage: e.message,
        ),
      );
    } catch (error) {
      final detail = error.toString();
      final isTokenError =
          detail.contains('110') ||
          detail.toLowerCase().contains('token') ||
          detail.contains('109');
      _update(
        _state.copyWith(
          connectionStatus: VoiceConnectionStatus.error,
          errorMessage: isTokenError
              ? 'Agora Token required: disable App Certificate in Agora Console for Testing Mode, or connect Supabase.'
              : 'Agora audio error: $detail',
        ),
      );
    }
  }

  void _seatRemoteAgoraTester(int remoteUid) {
    final testAccount = TestUsersRegistry.accounts
        .where((a) => a.agoraUid == remoteUid)
        .firstOrNull;
    final seatIndex = (remoteUid >= 10001 && remoteUid <= 10008)
        ? (remoteUid - 10001)
        : _state.seats.indexWhere((s) => !s.isOccupied);
    if (seatIndex < 0 || seatIndex >= 8) return;

    final updatedSeats = List<SpeakerSeat>.from(_state.seats);
    updatedSeats[seatIndex] = SpeakerSeat(
      seatNumber: seatIndex + 1,
      userId: testAccount?.user.id ?? 'remote-$remoteUid',
      displayName: testAccount?.user.displayName ?? 'Speaker $remoteUid',
      initials: testAccount?.user.initials ?? 'SP',
      avatarColor: AppColors.accentPink,
      isHost: seatIndex == 0,
      isSpeaking: true,
    );
    _update(_state.copyWith(seats: updatedSeats));
  }

  void _removeRemoteAgoraTester(int remoteUid) {
    final targetId = TestUsersRegistry.accounts
        .where((a) => a.agoraUid == remoteUid)
        .firstOrNull
        ?.user
        .id ??
        'remote-$remoteUid';
    final updatedSeats = _state.seats
        .map(
          (s) => s.userId == targetId ? s.copyWith(clearOccupant: true) : s,
        )
        .toList();
    _update(_state.copyWith(seats: updatedSeats));
  }

  Future<void> _refreshToken() async {
    final repo = repository;
    if (repo == null) return;
    try {
      final payload = await repo.requestAgoraToken(
        channelName: _state.room.agoraChannelName,
        uid: _agoraUid,
        isPublisher: _state.isSpeaker,
      );
      await _engine?.renewToken(payload.token);
    } catch (_) {
      _update(
        _state.copyWith(
          errorMessage: 'Session token refresh failed. Tap Retry to reconnect.',
          connectionStatus: VoiceConnectionStatus.error,
        ),
      );
    }
  }

  void _update(VoiceRoomState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (!_hasLeftRoom) {
      _hasLeftRoom = true;
      repository?.leaveRoom(roomId: _state.room.id);
    }
    _participantsSub?.cancel();
    _audioSub?.cancel();
    _engine?.dispose();
    super.dispose();
  }
}

/// Helper to create a [VoiceRoomController] wired with the active Riverpod providers.
VoiceRoomController createVoiceRoomController(
  WidgetRef ref,
  VoiceRoomItem room,
) {
  final authUser = ref.read(authControllerProvider).user;
  final repo = ref.read(voiceRoomRepositoryProvider);
  final engineFactory = ref.read(voiceAudioEngineFactoryProvider);

  return VoiceRoomController(
    room: room,
    currentUserId: authUser?.id ?? 'preview-me',
    currentUserName: authUser?.displayName ?? 'You',
    currentUserInitials: authUser?.initials ?? 'ME',
    repository: repo,
    audioEngineFactory: engineFactory,
  );
}
