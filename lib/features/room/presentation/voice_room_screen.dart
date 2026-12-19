import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_speaker_avatar.dart';
import '../../../core/widgets/glass_card.dart';
import '../domain/voice_room_models.dart';

/// Live Voice Room Screen with 8 speaker seats, mute controls, participants, and chat.
class VoiceRoomScreen extends StatefulWidget {
  const VoiceRoomScreen({
    super.key,
    required this.roomId,
    this.room,
  });

  final String roomId;
  final VoiceRoomItem? room;

  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  final _chatController = TextEditingController();
  late List<SpeakerSeat> _seats;
  late List<RoomChatMessage> _messages;

  int? _mySeatNumber;
  bool _isMuted = false;
  bool _isSpeakerOn = true;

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
    final room = _activeRoom;
    _seats = [
      SpeakerSeat(
        seatNumber: 1,
        userId: 'host-1',
        displayName: room.hostName,
        initials: room.hostInitials,
        avatarColor: room.accentColor,
        isHost: true,
        isSpeaking: true,
      ),
      const SpeakerSeat(
        seatNumber: 2,
        userId: 'user-2',
        displayName: 'Nadia',
        initials: 'NI',
        avatarColor: Color(0xFFFF4D8D),
        isSpeaking: true,
      ),
      const SpeakerSeat(
        seatNumber: 3,
        userId: 'user-3',
        displayName: 'Tanvir',
        initials: 'TA',
        avatarColor: Color(0xFF00B8D9),
        isMuted: true,
      ),
      const SpeakerSeat(
        seatNumber: 4,
        userId: 'user-4',
        displayName: 'Farhana',
        initials: 'FA',
        avatarColor: Color(0xFF10B981),
      ),
      const SpeakerSeat(seatNumber: 5),
      const SpeakerSeat(seatNumber: 6),
      const SpeakerSeat(seatNumber: 7),
      const SpeakerSeat(seatNumber: 8),
    ];

    _messages = [
      RoomChatMessage(
        id: 'sys-1',
        senderName: 'System',
        content: 'Welcome to ${room.title}! Be respectful and enjoy the chat.',
        timestampLabel: 'Now',
        isSystem: true,
      ),
      RoomChatMessage(
        id: 'msg-1',
        senderName: room.hostName,
        content: 'Hey everyone! Tap any open seat to join us on the mic.',
        timestampLabel: 'Just now',
      ),
      const RoomChatMessage(
        id: 'msg-2',
        senderName: 'Nadia',
        content: 'Audio sounds super clear tonight!',
        timestampLabel: 'Just now',
      ),
    ];
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  void _toggleSeat(SpeakerSeat seat) {
    setState(() {
      if (_mySeatNumber == seat.seatNumber) {
        _seats[seat.seatNumber - 1] = seat.copyWith(clearOccupant: true);
        _mySeatNumber = null;
        return;
      }

      if (seat.isOccupied) return;

      if (_mySeatNumber != null) {
        _seats[_mySeatNumber! - 1] = _seats[_mySeatNumber! - 1].copyWith(
          clearOccupant: true,
        );
      }

      _seats[seat.seatNumber - 1] = SpeakerSeat(
        seatNumber: seat.seatNumber,
        userId: 'me',
        displayName: 'You',
        initials: 'ME',
        avatarColor: AppColors.primary,
        isMuted: _isMuted,
        isSpeaking: !_isMuted,
      );
      _mySeatNumber = seat.seatNumber;
    });
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      if (_mySeatNumber != null) {
        final seat = _seats[_mySeatNumber! - 1];
        _seats[_mySeatNumber! - 1] = seat.copyWith(
          isMuted: _isMuted,
          isSpeaking: !_isMuted,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(
        RoomChatMessage(
          id: 'msg-${_messages.length + 1}',
          senderName: 'You',
          content: text,
          timestampLabel: 'Now',
        ),
      );
      _chatController.clear();
    });
  }

  void _showParticipantsSheet() {
    final occupiedSeats = _seats.where((s) => s.isOccupied).toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Live Participants (${occupiedSeats.length} speakers)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              ...occupiedSeats.map(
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
                    seat.isHost ? 'Room Host • Seat 1' : 'Seat ${seat.seatNumber}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: Icon(
                    seat.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                    color: seat.isMuted ? AppColors.error : AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = _activeRoom;
    final textTheme = Theme.of(context).textTheme;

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
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          tooltip: 'Minimize room',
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
                              Text(
                                '${room.category} • ${room.listenerCount} listening',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _showParticipantsSheet,
                          icon: const Icon(Icons.people_alt_rounded),
                          tooltip: 'Participants',
                        ),
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(
                            Icons.exit_to_app_rounded,
                            color: AppColors.error,
                          ),
                          tooltip: 'Leave room',
                        ),
                      ],
                    ),
                  ),

                  // 8 Speaker Seats Grid
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _seats.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 8,
                          mainAxisExtent: 94,
                        ),
                        itemBuilder: (context, index) {
                          final seat = _seats[index];
                          return _SpeakerSeatTile(
                            seat: seat,
                            onTap: () => _toggleSeat(seat),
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
                      itemCount: _messages.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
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
                          onPressed: _toggleMute,
                          style: IconButton.styleFrom(
                            backgroundColor: _isMuted
                                ? AppColors.error
                                : AppColors.primary,
                          ),
                          icon: Icon(
                            _isMuted
                                ? Icons.mic_off_rounded
                                : Icons.mic_rounded,
                            color: Colors.white,
                          ),
                          tooltip: _isMuted ? 'Unmute' : 'Mute',
                        ),
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          onPressed: () {
                            setState(() => _isSpeakerOn = !_isSpeakerOn);
                          },
                          icon: Icon(
                            _isSpeakerOn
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
            seat.isOccupied ? (seat.displayName ?? 'Speaker') : 'Seat ${seat.seatNumber}',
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
