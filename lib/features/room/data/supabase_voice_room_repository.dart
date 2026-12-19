import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/voice_room_models.dart';
import '../domain/voice_room_repository.dart';

/// Production Supabase repository for live voice rooms, 8 speaker seats,
/// Realtime participants, and secure Edge Function Agora token requests.
class SupabaseVoiceRoomRepository implements VoiceRoomRepository {
  SupabaseVoiceRoomRepository(this._client);

  final SupabaseClient _client;

  static const List<Color> _avatarPalette = [
    AppColors.primary,
    AppColors.accentPink,
    AppColors.secondary,
    Color(0xFF10B981),
    Color(0xFFF59E0B),
  ];

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const VoiceRoomFailure('Please sign in to join a voice room.');
    }
    return userId;
  }

  @override
  Future<VoiceRoomItem> createRoom({
    required String title,
    required String category,
    required String description,
  }) async {
    final userId = _requireUserId();
    final channelSlug =
        'myvoice_${DateTime.now().millisecondsSinceEpoch}_${userId.substring(0, 6)}';

    try {
      final row = await _client
          .from('voice_rooms')
          .insert({
            'host_id': userId,
            'title': title.trim(),
            'category': category,
            'description': description.trim(),
            'agora_channel_name': channelSlug,
            'max_speakers': 8,
            'is_live': true,
          })
          .select()
          .single();

      final roomId = row['id'] as String;

      // Seat the host in Seat 1 automatically.
      await _client.from('room_members').upsert({
        'room_id': roomId,
        'user_id': userId,
        'role': 'host',
        'seat_number': 1,
        'is_muted': false,
      });

      return VoiceRoomItem(
        id: roomId,
        agoraChannelName: row['agora_channel_name'] as String,
        title: row['title'] as String,
        category: row['category'] as String,
        hostName: 'You',
        hostInitials: 'ME',
        accentColor: AppColors.primary,
        listenerCount: 1,
        speakerCount: 1,
        description: (row['description'] as String?) ?? '',
      );
    } on PostgrestException catch (e) {
      throw VoiceRoomFailure('Could not create room: ${e.message}');
    }
  }

  @override
  Future<void> joinRoom({
    required String roomId,
    RoomRole role = RoomRole.listener,
    int? seatNumber,
  }) async {
    final userId = _requireUserId();
    try {
      await _client.from('room_members').upsert(
        {
          'room_id': roomId,
          'user_id': userId,
          'role': role.name,
          'seat_number': seatNumber,
          'is_muted': false,
        },
        onConflict: 'room_id,user_id',
      );
    } on PostgrestException catch (e) {
      throw VoiceRoomFailure('Could not join room: ${e.message}');
    }
  }

  @override
  Future<void> leaveRoom({required String roomId}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _client
          .from('room_members')
          .delete()
          .eq('room_id', roomId)
          .eq('user_id', userId);
    } catch (_) {
      // Best-effort cleanup on leave.
    }
  }

  @override
  Future<void> takeSeat({
    required String roomId,
    required int seatNumber,
  }) async {
    if (seatNumber < 1 || seatNumber > 8) {
      throw const VoiceRoomFailure('Seat number must be between 1 and 8.');
    }
    final userId = _requireUserId();
    try {
      await _client
          .from('room_members')
          .update({
            'role': 'speaker',
            'seat_number': seatNumber,
          })
          .eq('room_id', roomId)
          .eq('user_id', userId);
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const VoiceRoomFailure(
          'That seat was just taken. Please pick another open seat.',
        );
      }
      throw VoiceRoomFailure('Unable to take seat: ${e.message}');
    }
  }

  @override
  Future<void> leaveSeat({required String roomId}) async {
    final userId = _requireUserId();
    try {
      await _client
          .from('room_members')
          .update({
            'role': 'listener',
            'seat_number': null,
            'is_muted': false,
          })
          .eq('room_id', roomId)
          .eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw VoiceRoomFailure('Unable to leave seat: ${e.message}');
    }
  }

  @override
  Future<void> setMuted({
    required String roomId,
    required bool isMuted,
  }) async {
    final userId = _requireUserId();
    try {
      await _client
          .from('room_members')
          .update({'is_muted': isMuted})
          .eq('room_id', roomId)
          .eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw VoiceRoomFailure('Unable to update mute status: ${e.message}');
    }
  }

  @override
  Stream<List<RoomParticipant>> watchParticipants({required String roomId}) {
    return _client
        .from('room_members')
        .stream(primaryKey: ['id'])
        .eq('room_id', roomId)
        .asyncMap((rows) async {
          if (rows.isEmpty) return const <RoomParticipant>[];

          final userIds = rows
              .map((r) => r['user_id'] as String)
              .toSet()
              .toList();

          final profiles = await _client
              .from('profiles')
              .select('id, display_name, username')
              .inFilter('id', userIds);

          final profileMap = <String, Map<String, dynamic>>{
            for (final p in profiles) p['id'] as String: p,
          };

          return rows.map((row) {
            final uid = row['user_id'] as String;
            final profile = profileMap[uid];
            final name =
                (profile?['display_name'] as String?) ??
                (profile?['username'] as String?) ??
                'Speaker';
            final roleStr = (row['role'] as String?) ?? 'listener';
            final role = RoomRole.values.firstWhere(
              (r) => r.name == roleStr,
              orElse: () => RoomRole.listener,
            );

            return RoomParticipant(
              userId: uid,
              displayName: name,
              initials: _initialsFor(name),
              avatarColor: _avatarPalette[uid.hashCode.abs() % _avatarPalette.length],
              role: role,
              seatNumber: row['seat_number'] as int?,
              isMuted: (row['is_muted'] as bool?) ?? false,
            );
          }).toList();
        });
  }

  @override
  Future<AgoraTokenPayload> requestAgoraToken({
    required String channelName,
    required int uid,
    required bool isPublisher,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'generate-agora-token',
        body: {
          'channelName': channelName,
          'uid': uid,
          'role': isPublisher ? 'publisher' : 'subscriber',
        },
      );

      final data = response.data;
      if (response.status != 200 || data is! Map<String, dynamic>) {
        final message = data is Map<String, dynamic>
            ? (data['error'] as String?) ?? 'Token generation failed.'
            : 'Token generation failed (HTTP ${response.status}).';
        throw VoiceRoomFailure(message);
      }

      return AgoraTokenPayload(
        token: data['token'] as String,
        appId: data['appId'] as String,
        channelName: data['channelName'] as String,
        uid: (data['uid'] as num).toInt(),
        isPublisher: data['role'] == 'publisher',
        expiresAt: DateTime.parse(data['expiresAt'] as String),
      );
    } on FunctionException catch (e) {
      throw VoiceRoomFailure(
        'Unable to obtain secure audio token: ${e.details ?? e.reasonPhrase ?? 'Edge Function error'}',
      );
    } catch (e) {
      if (e is VoiceRoomFailure) rethrow;
      throw const VoiceRoomFailure(
        'Network error while requesting audio room token.',
      );
    }
  }

  String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
