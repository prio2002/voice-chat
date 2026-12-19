import 'voice_room_models.dart';

/// Friendly error thrown by voice room or Agora RTC operations.
class VoiceRoomFailure implements Exception {
  const VoiceRoomFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Backend contract for voice room persistence, realtime participants, and Agora tokens.
abstract class VoiceRoomRepository {
  /// Creates a new live voice room and seats the creator as host (seat 1).
  Future<VoiceRoomItem> createRoom({
    required String title,
    required String category,
    required String description,
  });

  /// Registers the current user as a member of the room (audience by default).
  Future<void> joinRoom({
    required String roomId,
    RoomRole role = RoomRole.listener,
    int? seatNumber,
  });

  /// Removes the current user from the room's member list.
  Future<void> leaveRoom({required String roomId});

  /// Claims a speaker seat (1..8) and switches role to speaker.
  Future<void> takeSeat({
    required String roomId,
    required int seatNumber,
  });

  /// Releases the current user's seat and switches role back to listener (audience).
  Future<void> leaveSeat({required String roomId});

  /// Persists the current user's mute status in `room_members`.
  Future<void> setMuted({
    required String roomId,
    required bool isMuted,
  });

  /// Streams real-time participant updates (speakers + audience) for a room.
  Stream<List<RoomParticipant>> watchParticipants({required String roomId});

  /// Requests a short-lived Agora RTC token from the Supabase Edge Function.
  Future<AgoraTokenPayload> requestAgoraToken({
    required String channelName,
    required int uid,
    required bool isPublisher,
  });
}
