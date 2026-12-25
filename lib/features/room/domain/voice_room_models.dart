import 'package:material_ui/material_ui.dart';

/// Role of a participant inside a live voice room.
enum RoomRole {
  host,
  speaker,
  listener,
}

/// Connection lifecycle state for Agora RTC audio.
enum VoiceConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

/// Short-lived token payload returned by the Supabase `generate-agora-token` Edge Function.
class AgoraTokenPayload {
  const AgoraTokenPayload({
    required this.token,
    required this.appId,
    required this.channelName,
    required this.uid,
    required this.isPublisher,
    required this.expiresAt,
  });

  final String token;
  final String appId;
  final String channelName;
  final int uid;
  final bool isPublisher;
  final DateTime expiresAt;
}

/// Represents a participant in a live voice room (speaker or audience listener).
class RoomParticipant {
  const RoomParticipant({
    required this.userId,
    required this.displayName,
    required this.initials,
    required this.avatarColor,
    required this.role,
    this.seatNumber,
    this.isMuted = false,
    this.isSpeaking = false,
  });

  final String userId;
  final String displayName;
  final String initials;
  final Color avatarColor;
  final RoomRole role;
  final int? seatNumber;
  final bool isMuted;
  final bool isSpeaking;

  bool get isSpeaker => role == RoomRole.host || role == RoomRole.speaker;

  RoomParticipant copyWith({
    RoomRole? role,
    int? seatNumber,
    bool clearSeat = false,
    bool? isMuted,
    bool? isSpeaking,
  }) {
    return RoomParticipant(
      userId: userId,
      displayName: displayName,
      initials: initials,
      avatarColor: avatarColor,
      role: role ?? this.role,
      seatNumber: clearSeat ? null : (seatNumber ?? this.seatNumber),
      isMuted: isMuted ?? this.isMuted,
      isSpeaking: isSpeaking ?? this.isSpeaking,
    );
  }
}

/// Represents a single speaker seat (1..8) inside a voice room.
class SpeakerSeat {
  const SpeakerSeat({
    required this.seatNumber,
    this.userId,
    this.displayName,
    this.initials,
    this.avatarColor,
    this.isHost = false,
    this.isMuted = false,
    this.isSpeaking = false,
  });

  final int seatNumber;
  final String? userId;
  final String? displayName;
  final String? initials;
  final Color? avatarColor;
  final bool isHost;
  final bool isMuted;
  final bool isSpeaking;

  bool get isOccupied => userId != null;

  SpeakerSeat copyWith({
    String? userId,
    String? displayName,
    String? initials,
    Color? avatarColor,
    bool? isHost,
    bool? isMuted,
    bool? isSpeaking,
    bool clearOccupant = false,
  }) {
    if (clearOccupant) {
      return SpeakerSeat(seatNumber: seatNumber);
    }
    return SpeakerSeat(
      seatNumber: seatNumber,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      initials: initials ?? this.initials,
      avatarColor: avatarColor ?? this.avatarColor,
      isHost: isHost ?? this.isHost,
      isMuted: isMuted ?? this.isMuted,
      isSpeaking: isSpeaking ?? this.isSpeaking,
    );
  }
}

/// Represents a live chat message inside a voice room.
class RoomChatMessage {
  const RoomChatMessage({
    required this.id,
    required this.senderName,
    required this.content,
    required this.timestampLabel,
    this.isSystem = false,
  });

  final String id;
  final String senderName;
  final String content;
  final String timestampLabel;
  final bool isSystem;
}

/// Represents a voice room card shown on Home and Voice Room List screens.
class VoiceRoomItem {
  const VoiceRoomItem({
    required this.id,
    required this.title,
    required this.category,
    required this.hostName,
    required this.hostInitials,
    required this.accentColor,
    required this.listenerCount,
    required this.speakerCount,
    required this.description,
    this.coverAsset,
    this.roomLevel = 12,
    this.badgeTag = 'LIVE',
    String? agoraChannelName,
  }) : agoraChannelName = agoraChannelName ?? id;

  final String id;
  final String title;
  final String category;
  final String hostName;
  final String hostInitials;
  final Color accentColor;
  final int listenerCount;
  final int speakerCount;
  final String description;
  final String? coverAsset;
  final int roomLevel;
  final String badgeTag;
  final String agoraChannelName;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'hostName': hostName,
      'hostInitials': hostInitials,
      'accentColor': accentColor.toARGB32(),
      'listenerCount': listenerCount,
      'speakerCount': speakerCount,
      'description': description,
      'coverAsset': coverAsset,
      'roomLevel': roomLevel,
      'badgeTag': badgeTag,
      'agoraChannelName': agoraChannelName,
    };
  }

  factory VoiceRoomItem.fromJson(Map<String, dynamic> json) {
    return VoiceRoomItem(
      id: (json['id'] as String?) ?? 'room-1',
      title: (json['title'] as String?) ?? 'Live Room',
      category: (json['category'] as String?) ?? 'Chill',
      hostName: (json['hostName'] as String?) ?? 'Host',
      hostInitials: (json['hostInitials'] as String?) ?? 'HO',
      accentColor: Color((json['accentColor'] as int?) ?? 0xFF7C4DFF),
      listenerCount: (json['listenerCount'] as int?) ?? 1,
      speakerCount: (json['speakerCount'] as int?) ?? 1,
      description: (json['description'] as String?) ?? '',
      coverAsset: json['coverAsset'] as String?,
      roomLevel: (json['roomLevel'] as int?) ?? 1,
      badgeTag: (json['badgeTag'] as String?) ?? 'LIVE',
      agoraChannelName: (json['agoraChannelName'] as String?) ?? 'funmela_room',
    );
  }
}

/// No pre-populated demo rooms — real testers create and join live rooms.
const List<VoiceRoomItem> sampleVoiceRooms = [];
