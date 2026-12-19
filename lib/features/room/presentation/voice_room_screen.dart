import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_speaker_avatar.dart';
import '../../../core/widgets/glass_card.dart';
import '../domain/voice_room_models.dart';
import 'voice_room_providers.dart';

/// Live Voice Room Screen powered by Agora RTC + Supabase Realtime.
class VoiceRoomScreen extends ConsumerStatefulWidget {
  const VoiceRoomScreen({
    super.key,
    required this.roomId,
    this.room,
  });

  final String roomId;
  final VoiceRoomItem? room;

  @override
  ConsumerState<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends ConsumerState<VoiceRoomScreen> {
  final _chatController = TextEditingController();
  late final VoiceRoomController _controller;

  VoiceRoomItem get _activeRoom {
    return widget.room ??
        sampleVoiceRooms.firstWhere(
          (item) => item.id == widget.roomId,
          orElse: () => sampleVoiceRooms.first,
        );
  }

  @override
  void initState() {
    super.initState();
    _controller = createVoiceRoomController(ref, _activeRoom);
    Future.microtask(() => _controller.connect());
  }

  @override
  void dispose() {
    _chatController.dispose();
    _controller.leaveRoom();
    _controller.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    _controller.sendLocalMessage(text);
    _chatController.clear();
  }

  void _showParticipantsSheet(VoiceRoomState state) {
    final speakers = state.seats.where((s) => s.isOccupied).toList();
    final listeners = state.participants
        .where((p) => p.role == RoomRole.listener)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Speakers (${speakers.length}/8) • Audience (${listeners.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                ...speakers.map(
                  (seat) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: AnimatedSpeakerAvatar(
                      initials: seat.initials ?? '?',
                      color: seat.avatarColor ?? AppColors.primary,
                      size: 40,
                      isHost: seat.isHost,
                      isMuted: seat.isMuted,
                    ),
                    title: Text(seat.displayName ?? 'Speaker'),
                    subtitle: Text(
                      seat.isHost
                          ? 'Host • Seat 1'
                          : 'Speaker • Seat ${seat.seatNumber}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    trailing: Icon(
                      seat.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                      color: seat.isMuted ? AppColors.error : AppColors.success,
                    ),
                  ),
                ),
                if (listeners.isNotEmpty) ...[
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 8),
                  Text(
                    'Audience',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  ...listeners.map(
                    (listener) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: AnimatedSpeakerAvatar(
                        initials: listener.initials,
                        color: listener.avatarColor,
                        size: 36,
                      ),
                      title: Text(listener.displayName),
                      subtitle: const Text(
                        'Listening',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleLeave() async {
    await _controller.leaveRoom();
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final state = _controller.state;
        final room = state.room;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF211648),
                  AppColors.background,
                ],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    children: [
                      // Top room header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: _handleLeave,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                              ),
                              tooltip: 'Leave room',
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    room.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      _ConnectionPill(
                                        status: state.connectionStatus,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          state.isSpeaker
                                              ? 'Speaker • Seat ${state.mySeatNumber ?? 1}'
                                              : 'Audience',
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _showParticipantsSheet(state),
                              icon: const Icon(Icons.people_alt_rounded),
                              tooltip: 'Participants',
                            ),
                            IconButton(
                              onPressed: _handleLeave,
                              icon: const Icon(
                                Icons.exit_to_app_rounded,
                                color: AppColors.error,
                              ),
                              tooltip: 'Leave room',
                            ),
                          ],
                        ),
                      ),

                      // Connection error banner with Retry
                      if (state.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.error.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.wifi_off_rounded,
                                  color: AppColors.error,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    state.errorMessage!,
                                    style: const TextStyle(
                                      color: AppColors.error,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => _controller.connect(),
                                  child: const Text(
                                    'Retry',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // 8 Speaker Seats Grid
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: state.seats.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 8,
                              mainAxisExtent: 94,
                            ),
                            itemBuilder: (context, index) {
                              final seat = state.seats[index];
                              return _SpeakerSeatTile(
                                seat: seat,
                                onTap: () => _controller.toggleSeat(seat),
                              );
                            },
                          ),
                        ),
                      ),

                      // Real-time Text Chat Feed
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          itemCount: state.messages.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final msg = state.messages[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: msg.isSystem
                                    ? AppColors.primary.withValues(alpha: 0.14)
                                    : AppColors.surface.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.border.withValues(alpha: 0.6),
                                ),
                              ),
                              child: RichText(
                                text: TextSpan(
                                  style: textTheme.bodyMedium,
                                  children: [
                                    TextSpan(
                                      text: '${msg.senderName}: ',
                                      style: TextStyle(
                                        color: msg.isSystem
                                            ? AppColors.secondary
                                            : AppColors.accentPink,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(
                                      text: msg.content,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Bottom Chat Input & Audio Controls
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          border: Border(
                            top: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _chatController,
                                onSubmitted: (_) => _sendMessage(),
                                decoration: InputDecoration(
                                  hintText: 'Say something...',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: _sendMessage,
                                    icon: const Icon(
                                      Icons.send_rounded,
                                      color: AppColors.secondary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton.filled(
                              onPressed: state.isSpeaker
                                  ? _controller.toggleMute
                                  : null,
                              style: IconButton.styleFrom(
                                backgroundColor: state.isMuted
                                    ? AppColors.error
                                    : AppColors.primary,
                              ),
                              icon: Icon(
                                state.isMuted
                                    ? Icons.mic_off_rounded
                                    : Icons.mic_rounded,
                                color: Colors.white,
                              ),
                              tooltip: state.isSpeaker
                                  ? (state.isMuted ? 'Unmute' : 'Mute')
                                  : 'Take a seat to speak',
                            ),
                            const SizedBox(width: 6),
                            IconButton.filledTonal(
                              onPressed: _controller.toggleSpeakerphone,
                              icon: Icon(
                                state.isSpeakerphoneOn
                                    ? Icons.volume_up_rounded
                                    : Icons.volume_off_rounded,
                              ),
                              tooltip: 'Toggle Speaker',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ConnectionPill extends StatelessWidget {
  const _ConnectionPill({required this.status});

  final VoiceConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      VoiceConnectionStatus.connected => ('LIVE AUDIO', AppColors.success),
      VoiceConnectionStatus.connecting => ('CONNECTING', AppColors.warning),
      VoiceConnectionStatus.reconnecting => ('RECONNECTING', AppColors.warning),
      VoiceConnectionStatus.error => ('ERROR', AppColors.error),
      VoiceConnectionStatus.disconnected => ('OFFLINE', AppColors.textMuted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SpeakerSeatTile extends StatelessWidget {
  const _SpeakerSeatTile({
    required this.seat,
    required this.onTap,
  });

  final SpeakerSeat seat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (seat.isOccupied)
            AnimatedSpeakerAvatar(
              initials: seat.initials ?? '?',
              color: seat.avatarColor ?? AppColors.primary,
              size: 52,
              isHost: seat.isHost,
              isMuted: seat.isMuted,
              isSpeaking: seat.isSpeaking,
            )
          else
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border,
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppColors.textMuted,
              ),
            ),
          const SizedBox(height: 6),
          Text(
            seat.isOccupied
                ? (seat.displayName ?? 'Speaker')
                : 'Seat ${seat.seatNumber}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: seat.isOccupied
                  ? AppColors.textPrimary
                  : AppColors.textMuted,
              fontWeight: seat.isOccupied ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
