import 'package:material_ui/material_ui.dart';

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
  });

  final String id;
  final String title;
  final String category;
  final String hostName;
  final String hostInitials;
  final Color accentColor;
  final int listenerCount;
  final int speakerCount;
  final String description;
}

/// UI preview catalog of rooms (replaced by live Supabase queries once connected).
const List<VoiceRoomItem> sampleVoiceRooms = [
  VoiceRoomItem(
    id: 'room-101',
    title: 'Late Night Bangla Adda',
    category: 'Chill',
    hostName: 'Rafi Hasan',
    hostInitials: 'RH',
    accentColor: Color(0xFF7C4DFF),
    listenerCount: 128,
    speakerCount: 6,
    description: 'Music, stories, and friendly late-night conversations.',
  ),
  VoiceRoomItem(
    id: 'room-102',
    title: 'Acoustic Guitar & Singing',
    category: 'Music',
    hostName: 'Nadia Islam',
    hostInitials: 'NI',
    accentColor: Color(0xFFFF4D8D),
    listenerCount: 94,
    speakerCount: 5,
    description: 'Open mic acoustic sessions — hop on a seat and sing!',
  ),
  VoiceRoomItem(
    id: 'room-103',
    title: 'Mobile Gaming Squad Lobby',
    category: 'Gaming',
    hostName: 'Tanvir Ahmed',
    hostInitials: 'TA',
    accentColor: Color(0xFF00B8D9),
    listenerCount: 67,
    speakerCount: 4,
    description: 'Find teammates for ranked matches and voice comms.',
  ),
  VoiceRoomItem(
    id: 'room-104',
    title: 'English Speaking Practice',
    category: 'Learn',
    hostName: 'Farhana Akter',
    hostInitials: 'FA',
    accentColor: Color(0xFF10B981),
    listenerCount: 52,
    speakerCount: 3,
    description: 'Friendly room to practice daily spoken English together.',
  ),
  VoiceRoomItem(
    id: 'room-105',
    title: 'Cricket Match Live Watch',
    category: 'Sports',
    hostName: 'Sakib Chowdhury',
    hostInitials: 'SC',
    accentColor: Color(0xFFF59E0B),
    listenerCount: 215,
    speakerCount: 7,
    description: 'Ball-by-ball reactions, debates, and fan commentary.',
  ),
];
