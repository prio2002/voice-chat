import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../domain/voice_audio_engine.dart';
import '../domain/voice_room_models.dart';
import '../domain/voice_room_repository.dart';

/// Production Agora RTC Engine implementation for Fun Star live audio rooms.
class AgoraVoiceAudioEngine implements VoiceAudioEngine {
  RtcEngine? _engine;
  bool _initialized = false;

  final _eventsController = StreamController<VoiceAudioEvent>.broadcast();

  @override
  Stream<VoiceAudioEvent> get events => _eventsController.stream;

  @override
  Future<void> initialize({required String appId}) async {
    if (_initialized && _engine != null) return;

    if (appId.trim().isEmpty) {
      throw const VoiceRoomFailure('Agora App ID is missing.');
    }

    final engine = createAgoraRtcEngine();
    await engine.initialize(
      RtcEngineContext(
        appId: appId.trim(),
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ),
    );

    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          _emit(const VoiceConnectionChangedEvent(VoiceConnectionStatus.connected));
        },
        onRejoinChannelSuccess: (connection, elapsed) {
          _emit(const VoiceConnectionChangedEvent(VoiceConnectionStatus.connected));
        },
        onConnectionStateChanged: (connection, state, reason) {
          switch (state) {
            case ConnectionStateType.connectionStateConnecting:
              _emit(
                const VoiceConnectionChangedEvent(VoiceConnectionStatus.connecting),
              );
            case ConnectionStateType.connectionStateConnected:
              _emit(
                const VoiceConnectionChangedEvent(VoiceConnectionStatus.connected),
              );
            case ConnectionStateType.connectionStateReconnecting:
              _emit(
                const VoiceConnectionChangedEvent(
                  VoiceConnectionStatus.reconnecting,
                ),
              );
            case ConnectionStateType.connectionStateFailed:
              _emit(
                VoiceConnectionChangedEvent(
                  VoiceConnectionStatus.error,
                  errorMessage: 'Audio connection failed (${reason.name}).',
                ),
              );
            case ConnectionStateType.connectionStateDisconnected:
              _emit(
                const VoiceConnectionChangedEvent(
                  VoiceConnectionStatus.disconnected,
                ),
              );
          }
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          _emit(VoiceRemoteUserJoinedEvent(remoteUid));
        },
        onUserOffline: (connection, remoteUid, reason) {
          _emit(VoiceRemoteUserLeftEvent(remoteUid));
        },
        onAudioVolumeIndication: (
          connection,
          speakers,
          speakerNumber,
          totalVolume,
        ) {
          final activeUids = <int>{};
          for (final info in speakers) {
            if ((info.volume ?? 0) > 15 && info.uid != null) {
              activeUids.add(info.uid!);
            }
          }
          _emit(VoiceActiveSpeakersEvent(activeUids));
        },
        onTokenPrivilegeWillExpire: (connection, token) {
          _emit(const VoiceTokenWillExpireEvent());
        },
        onError: (err, msg) {
          _emit(
            VoiceConnectionChangedEvent(
              VoiceConnectionStatus.error,
              errorMessage: msg.isNotEmpty
                  ? msg
                  : 'Agora audio error (${err.name}).',
            ),
          );
        },
      ),
    );

    await engine.enableAudio();
    if (!kIsWeb) {
      try {
        await engine.setDefaultAudioRouteToSpeakerphone(true);
      } catch (_) {
        // Ignore on devices/platforms that manage speaker routing automatically.
      }
    }
    try {
      await engine.enableAudioVolumeIndication(
        interval: 300,
        smooth: 3,
        reportVad: true,
      );
    } catch (_) {
      // Volume indication is optional if unsupported on a platform.
    }

    _engine = engine;
    _initialized = true;
  }

  @override
  Future<void> joinChannel({
    required String token,
    required String channelName,
    required int uid,
    required bool isPublisher,
  }) async {
    final engine = _engine;
    if (engine == null) {
      throw const VoiceRoomFailure('Audio engine is not initialized.');
    }

    if (isPublisher) {
      await _ensureMicrophonePermission();
    }

    _emit(const VoiceConnectionChangedEvent(VoiceConnectionStatus.connecting));

    final clientRole = isPublisher
        ? ClientRoleType.clientRoleBroadcaster
        : ClientRoleType.clientRoleAudience;

    await engine.setClientRole(role: clientRole);
    await engine.joinChannel(
      token: token,
      channelId: channelName,
      uid: uid,
      options: ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        clientRoleType: clientRole,
        publishMicrophoneTrack: isPublisher,
        autoSubscribeAudio: true,
      ),
    );
  }

  @override
  Future<void> renewToken(String token) async {
    await _engine?.renewToken(token);
  }

  @override
  Future<void> setRole({required bool isPublisher}) async {
    final engine = _engine;
    if (engine == null) return;

    if (isPublisher) {
      await _ensureMicrophonePermission();
    }

    final clientRole = isPublisher
        ? ClientRoleType.clientRoleBroadcaster
        : ClientRoleType.clientRoleAudience;

    await engine.setClientRole(role: clientRole);
    await engine.updateChannelMediaOptions(
      ChannelMediaOptions(
        clientRoleType: clientRole,
        publishMicrophoneTrack: isPublisher,
        autoSubscribeAudio: true,
      ),
    );
  }

  @override
  Future<void> setLocalAudioMuted(bool muted) async {
    try {
      await _engine?.muteLocalAudioStream(muted);
    } catch (_) {}
  }

  @override
  Future<void> setSpeakerphoneOn(bool enabled) async {
    if (kIsWeb) return;
    try {
      await _engine?.setEnableSpeakerphone(enabled);
    } catch (_) {
      // Avoid failing room join if audio route changes before channel connect finishes.
    }
  }

  @override
  Future<void> leaveChannel() async {
    await _engine?.leaveChannel();
    _emit(const VoiceConnectionChangedEvent(VoiceConnectionStatus.disconnected));
  }

  @override
  Future<void> dispose() async {
    await _engine?.leaveChannel();
    await _engine?.release();
    _engine = null;
    _initialized = false;
    await _eventsController.close();
  }

  Future<void> _ensureMicrophonePermission() async {
    if (kIsWeb) return;
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      throw const VoiceRoomFailure(
        'Microphone permission is required to speak on a seat.',
      );
    }
  }

  void _emit(VoiceAudioEvent event) {
    if (!_eventsController.isClosed) {
      _eventsController.add(event);
    }
  }
}
