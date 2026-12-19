import 'voice_room_models.dart';

/// Events emitted by the live audio engine (Agora RTC).
sealed class VoiceAudioEvent {
  const VoiceAudioEvent();
}

class VoiceConnectionChangedEvent extends VoiceAudioEvent {
  const VoiceConnectionChangedEvent(this.status, {this.errorMessage});

  final VoiceConnectionStatus status;
  final String? errorMessage;
}

class VoiceRemoteUserJoinedEvent extends VoiceAudioEvent {
  const VoiceRemoteUserJoinedEvent(this.remoteUid);

  final int remoteUid;
}

class VoiceRemoteUserLeftEvent extends VoiceAudioEvent {
  const VoiceRemoteUserLeftEvent(this.remoteUid);

  final int remoteUid;
}

class VoiceActiveSpeakersEvent extends VoiceAudioEvent {
  const VoiceActiveSpeakersEvent(this.speakingUids);

  final Set<int> speakingUids;
}

class VoiceTokenWillExpireEvent extends VoiceAudioEvent {
  const VoiceTokenWillExpireEvent();
}

/// Abstract audio engine interface wrapping Agora RTC for clean testability.
abstract class VoiceAudioEngine {
  Stream<VoiceAudioEvent> get events;

  Future<void> initialize({required String appId});

  Future<void> joinChannel({
    required String token,
    required String channelName,
    required int uid,
    required bool isPublisher,
  });

  Future<void> renewToken(String token);

  Future<void> setRole({required bool isPublisher});

  Future<void> setLocalAudioMuted(bool muted);

  Future<void> setSpeakerphoneOn(bool enabled);

  Future<void> leaveChannel();

  Future<void> dispose();
}
