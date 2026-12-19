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
}

/// 6 original demo voice room profiles with bespoke copyright-free cover artworks.
const List<VoiceRoomItem> sampleVoiceRooms = [
  VoiceRoomItem(
    id: 'room-101',
    agoraChannelName: 'myvoice_room_101',
    title: 'Late Night Bangla Adda',
    category: 'Chill',
    hostName: 'Rafi Hasan',
    hostInitials: 'RH',
    accentColor: Color(0xFF7C4DFF),
    listenerCount: 28,
    speakerCount: 6,
    roomLevel: 64,
    badgeTag: 'HOT',
    coverAsset: 'assets/images/rooms/adda.jpg',
    description: 'Music, stories, and friendly late-night conversations.',
  ),
  VoiceRoomItem(
    id: 'room-102',
    agoraChannelName: 'myvoice_room_102',
    title: 'Butterfly Chill Zone',
    category: 'Chill',
    hostName: 'Nadia Islam',
    hostInitials: 'NI',
    accentColor: Color(0xFF00D4FF),
    listenerCount: 21,
    speakerCount: 5,
    roomLevel: 60,
    badgeTag: 'Activity',
    coverAsset: 'assets/images/rooms/butterfly.jpg',
    description: 'Relaxing evening chats, poetry, and soft vibes.',
  ),
  VoiceRoomItem(
    id: 'room-103',
    agoraChannelName: 'myvoice_room_103',
    title: 'শিশির ভেজা সকাল',
    category: 'Chill',
    hostName: 'Farhana Akter',
    hostInitials: 'FA',
    accentColor: Color(0xFFFF9800),
    listenerCount: 18,
    speakerCount: 4,
    roomLevel: 58,
    badgeTag: 'LIVE',
    coverAsset: 'assets/images/rooms/morning.jpg',
    description: 'Morning tea, good vibes, and warm Bangla conversations.',
  ),
  VoiceRoomItem(
    id: 'room-104',
    agoraChannelName: 'myvoice_room_104',
    title: 'Acoustic Guitar & Singing',
    category: 'Music',
    hostName: 'Sakib Chowdhury',
    hostInitials: 'SC',
    accentColor: Color(0xFFFF4D8D),
    listenerCount: 34,
    speakerCount: 7,
    roomLevel: 62,
    badgeTag: 'Music',
    coverAsset: 'assets/images/rooms/music.jpg',
    description: 'Open mic acoustic sessions — hop on a seat and sing!',
  ),
  VoiceRoomItem(
    id: 'room-105',
    agoraChannelName: 'myvoice_room_105',
    title: 'Mobile Gaming Squad',
    category: 'Gaming',
    hostName: 'Tanvir Ahmed',
    hostInitials: 'TA',
    accentColor: Color(0xFF06B6D4),
    listenerCount: 24,
    speakerCount: 5,
    roomLevel: 48,
    badgeTag: 'Gaming',
    coverAsset: 'assets/images/rooms/gaming.jpg',
    description: 'Find teammates for ranked matches and live voice comms.',
  ),
  VoiceRoomItem(
    id: 'room-106',
    agoraChannelName: 'myvoice_room_106',
    title: 'ঢাকা রুফটপ নাইট পার্টি',
    category: 'Music',
    hostName: 'Mehedi Hasan',
    hostInitials: 'MH',
    accentColor: Color(0xFFA855F7),
    listenerCount: 42,
    speakerCount: 8,
    roomLevel: 65,
    badgeTag: 'Party',
    coverAsset: 'assets/images/rooms/party.jpg',
    description: 'Live DJ beats, group voice games, and Dhaka rooftop vibes.',
  ),
];
