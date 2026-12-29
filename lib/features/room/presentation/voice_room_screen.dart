import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_speaker_avatar.dart';
import '../domain/voice_room_models.dart';
import 'voice_room_providers.dart';
import 'widgets/room_customization_sheets.dart';

/// Original Fun Star Midnight-Aurora Live Voice Room Screen.
///
/// Features full-bleed selectable room themes, 8 glowing speaker seats,
/// Room Bonus & Club pills, PK Battle modal, editable Room Announcement,
/// interactive Gift Store, Emoji Reactions, inline Chat, and Agora RTC audio.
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
  static const List<({String name, String asset, List<Color> scrim})> _themes =
      [
    (
      name: 'Aurora Stage',
      asset: 'assets/images/rooms/music.jpg',
      scrim: [Color(0x99120A2A), Color(0xCC160B2E), Color(0xE60B0618)],
    ),
    (
      name: 'Party Glow',
      asset: 'assets/images/rooms/party.jpg',
      scrim: [Color(0x99240E33), Color(0xCC1B0A29), Color(0xE60D0618)],
    ),
    (
      name: 'Butterfly Lounge',
      asset: 'assets/images/rooms/butterfly.jpg',
      scrim: [Color(0x990D1836), Color(0xCC121433), Color(0xE6090A1C)],
    ),
    (
      name: 'Late Night Adda',
      asset: 'assets/images/rooms/adda.jpg',
      scrim: [Color(0x991E102E), Color(0xCC140B24), Color(0xE60A0614)],
    ),
    (
      name: 'Gaming Arena',
      asset: 'assets/images/rooms/gaming.jpg',
      scrim: [Color(0x990B1530), Color(0xCC0D1029), Color(0xE6070816)],
    ),
  ];

  static const List<({String name, String emoji, int diamonds, Color color})>
      _gifts = [
    (name: 'Rose', emoji: '🌹', diamonds: 10, color: Color(0xFFFF4D8D)),
    (name: 'Crown', emoji: '👑', diamonds: 99, color: Color(0xFFFFB300)),
    (name: 'Love Heart', emoji: '💖', diamonds: 50, color: Color(0xFFEC4899)),
    (name: 'Sports Car', emoji: '🏎️', diamonds: 500, color: Color(0xFF00D4FF)),
    (name: 'Galaxy Rocket', emoji: '🚀', diamonds: 1000, color: Color(0xFF7C4DFF)),
    (name: 'Diamond Ring', emoji: '💍', diamonds: 299, color: Color(0xFF38BDF8)),
  ];

  final _chatController = TextEditingController();
  final _chatFocusNode = FocusNode();
  late final VoiceRoomController _controller;

  int _themeIndex = 0;
  String _chatFilter = 'All';
  bool _showChatInput = false;
  String _announcement =
      'স্বাগতম! ভদ্রভাবে আড্ডা দিন, মাইকে আসুন এবং নতুন বন্ধু তৈরি করুন। 💜✨';
  String? _floatingReaction;
  int _roomCharm = 1280;
  int _diamondBalance = 2500;
  final Set<int> _lockedSeats = {};
  bool _followersOnly = false;
  bool _roomLocked = false;
  String _customAvatarAsset = 'assets/images/rooms/music.jpg';
  final Set<String> _ownedCosmeticIds = {'wp_aurora', 'wp_party', 'wp_butterfly', 'badge_star', 'badge_heart', 'veh_scooter'};
  String _equippedBadgeId = 'badge_star';
  String _equippedVehicleId = 'veh_scooter';

  void _openRoomStudio() {
    showRoomCustomizationSheet(
      context: context,
      diamondBalance: _diamondBalance,
      followersOnly: _followersOnly,
      roomLocked: _roomLocked,
      selectedAvatarAsset: _customAvatarAsset,
      selectedWallpaperIndex: _themeIndex,
      ownedIds: _ownedCosmeticIds,
      equippedBadgeId: _equippedBadgeId,
      equippedVehicleId: _equippedVehicleId,
      onFollowersOnlyChanged: (v) => setState(() => _followersOnly = v),
      onRoomLockedChanged: (v) => setState(() => _roomLocked = v),
      onAvatarSelected: (path) => setState(() => _customAvatarAsset = path),
      onWallpaperSelected: (idx) => setState(() => _themeIndex = idx.clamp(0, _themes.length - 1)),
      onBuyWallpaper: (wp) {
        if (_diamondBalance < wp.diamondPrice) {
          context.push(AppRoutes.diamondStore);
          return;
        }
        setState(() {
          _diamondBalance -= wp.diamondPrice;
          _ownedCosmeticIds.add(wp.id);
          final idx = kRoomWallpapers.indexWhere((w) => w.id == wp.id);
          if (idx >= 0) _themeIndex = idx.clamp(0, _themes.length - 1);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✨ Unlocked & applied ${wp.name} wallpaper!')),
        );
      },
      onSelectOrBuyCosmetic: (item) {
        final owned = item.isFree || _ownedCosmeticIds.contains(item.id);
        if (!owned) {
          if (_diamondBalance < item.diamondPrice) {
            context.push(AppRoutes.diamondStore);
            return;
          }
          setState(() {
            _diamondBalance -= item.diamondPrice;
            _ownedCosmeticIds.add(item.id);
          });
        }
        setState(() {
          if (item.category == 'badge') {
            _equippedBadgeId = item.id;
          } else {
            _equippedVehicleId = item.id;
            _floatingReaction = '${item.emoji} ${item.name} Entry!';
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.emoji} Equipped ${item.name}!')),
        );
      },
      onOpenGooglePlayDiamondStore: () => context.push(AppRoutes.diamondStore),
    );
  }

  void _openSeatSheet(SpeakerSeat seat, VoiceRoomState state) {
    final isLocked = _lockedSeats.contains(seat.seatNumber);
    final allLocked = _lockedSeats.length >= state.seats.length;
    showSeatActionSheet(
      context: context,
      seatNumber: seat.seatNumber,
      isLocked: isLocked,
      allLocked: allLocked,
      isOccupied: seat.isOccupied,
      isCurrentUserOnSeat: seat.isOccupied && seat.isHost,
      isMuted: seat.isMuted,
      onToggleLock: () {
        setState(() {
          if (isLocked) {
            _lockedSeats.remove(seat.seatNumber);
          } else {
            _lockedSeats.add(seat.seatNumber);
          }
        });
      },
      onToggleLockAll: () {
        setState(() {
          if (allLocked) {
            _lockedSeats.clear();
          } else {
            _lockedSeats.addAll(state.seats.map((s) => s.seatNumber));
          }
        });
      },
      onToggleMicSeat: () {
        if (isLocked) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🔒 This seat is locked. Unlock it first.')),
          );
          return;
        }
        _controller.toggleSeat(seat);
      },
      onInvite: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invitation sent to followers for Seat ${seat.seatNumber}!')),
        );
      },
      onToggleMuteSeat: seat.isOccupied
          ? () {
              _controller.toggleMute();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Toggled mic mute on Seat ${seat.seatNumber}.')),
              );
            }
          : null,
      onKickUser: seat.isOccupied
          ? () {
              _controller.toggleSeat(seat);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Removed user from Seat ${seat.seatNumber}.')),
              );
            }
          : null,
    );
  }

  VoiceRoomItem get _activeRoom {
    if (widget.room != null) return widget.room!;
    final rooms = ref.read(liveRoomsProvider);
    for (final item in rooms) {
      if (item.id == widget.roomId) return item;
    }
    return VoiceRoomItem(
      id: widget.roomId,
      agoraChannelName: 'funmela_${widget.roomId}',
      title: 'Live Voice Room',
      category: 'Chill',
      hostName: 'Host',
      hostInitials: 'HO',
      accentColor: AppColors.primary,
      listenerCount: 1,
      speakerCount: 0,
      roomLevel: 1,
      badgeTag: 'LIVE',
      description: 'Live voice room on Fun Star.',
    );
  }

  String get _roomNumericId {
    final hash = _activeRoom.id.codeUnits.fold<int>(0, (a, b) => a * 31 + b);
    return (38000000 + (hash.abs() % 999999)).toString();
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
    _chatFocusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;
    _controller.sendLocalMessage(text);
    _chatController.clear();
    setState(() => _showChatInput = false);
  }

  void _hopOnFirstOpenSeat(VoiceRoomState state) {
    final openSeat = state.seats.cast<SpeakerSeat?>().firstWhere(
          (s) => s != null && !s.isOccupied,
          orElse: () => null,
        );
    if (openSeat != null) {
      _controller.toggleSeat(openSeat);
    }
  }

  void _triggerReaction(String emoji) {
    setState(() => _floatingReaction = emoji);
    _controller.sendLocalMessage('Sent reaction $emoji');
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted && _floatingReaction == emoji) {
        setState(() => _floatingReaction = null);
      }
    });
  }

  Future<void> _handleExit() async {
    ref.read(minimizedRoomProvider.notifier).clear();
    await _controller.leaveRoom();
    if (mounted) {
      context.pop();
    }
  }

  void _handleKeep() {
    ref.read(minimizedRoomProvider.notifier).keepRoom(_activeRoom);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            '🎙️ "${_activeRoom.title}" মিনিমাইজ (Keep) করা হয়েছে।',
          ),
        ),
      );
      context.pop();
    }
  }

  void _openExitOrKeepOverlay() {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Room Exit Options',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogCtx, _, _) {
        return SafeArea(
          child: Material(
            color: Colors.transparent,
            child: Stack(
              children: [
                // Tap anywhere outside to dismiss
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => Navigator.of(dialogCtx).pop(),
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox.expand(),
                  ),
                ),

                // Top-Right Report Pill
                Positioned(
                  top: 14,
                  right: 16,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(dialogCtx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'রুম রিপোর্ট জমা দেওয়া হয়েছে। আমাদের মডারেটর টিম যাচাই করবে।',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Text(
                        'Report',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),

                // Center Stacked Keep & Exit Emerald-Teal Circular Buttons
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _RoomExitCircleAction(
                        icon: Icons.upload_rounded,
                        label: 'Keep',
                        onTap: () {
                          Navigator.of(dialogCtx).pop();
                          _handleKeep();
                        },
                      ),
                      const SizedBox(height: 36),
                      _RoomExitCircleAction(
                        icon: Icons.power_settings_new_rounded,
                        label: 'Exit',
                        onTap: () {
                          Navigator.of(dialogCtx).pop();
                          _handleExit();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditAnnouncementDialog() {
    final ctrl = TextEditingController(text: _announcement);
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Edit Room Announcement',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Write a room announcement...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final next = ctrl.text.trim();
              if (next.isNotEmpty) {
                setState(() => _announcement = next);
              }
              Navigator.of(dialogCtx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showGiftSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.card_giftcard_rounded,
                      color: Color(0xFFFFB300),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Send Room Gift',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        context.push(AppRoutes.wallet);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '💎 $_diamondBalance +',
                          style: const TextStyle(
                            color: Color(0xFF7DF9FF),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _gifts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, index) {
                    final gift = _gifts[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        setState(() {
                          _roomCharm += gift.diamonds;
                          if (_diamondBalance >= gift.diamonds) {
                            _diamondBalance -= gift.diamonds;
                          }
                        });
                        _triggerReaction(gift.emoji);
                        _controller.sendLocalMessage(
                          '🎁 Sent ${gift.emoji} ${gift.name} (${gift.diamonds} 💎)',
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: gift.color.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(gift.emoji, style: const TextStyle(fontSize: 28)),
                            const SizedBox(height: 4),
                            Text(
                              gift.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '💎 ${gift.diamonds}',
                              style: const TextStyle(
                                color: Color(0xFFFFD54F),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEmojiSheet() {
    const emojis = ['❤️', '🔥', '👏', '😂', '🎉', '🌹', '🎵', '👑'];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: emojis
                .map(
                  (e) => InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _triggerReaction(e);
                    },
                    child: Container(
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 28)),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  void _showPkModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flash_on_rounded, color: Color(0xFFFFD54F)),
                  SizedBox(width: 6),
                  Text(
                    'Room PK Battle',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: ColoredBox(
                        color: Color(0xFF7C4DFF),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Aurora 640',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: ColoredBox(
                        color: Color(0xFFFF4D8D),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Neon 420',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  _controller.sendLocalMessage('⚡ Cheered for Team Aurora in PK!');
                },
                icon: const Icon(Icons.local_fire_department_rounded),
                label: const Text('Cheer Team Aurora (+50)'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRoomMenuSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Room Theme & Tools',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 78,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _themes.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final theme = _themes[index];
                    final selected = index == _themeIndex;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _themeIndex = index);
                        Navigator.of(sheetCtx).pop();
                      },
                      child: Container(
                        width: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF00D4FF)
                                : Colors.white24,
                            width: selected ? 2.2 : 1,
                          ),
                          image: DecorationImage(
                            image: AssetImage(theme.asset),
                            fit: BoxFit.cover,
                          ),
                        ),
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: const BoxDecoration(
                            color: Color(0xAA000000),
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(12),
                            ),
                          ),
                          child: Text(
                            theme.name,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_note_rounded, color: AppColors.secondary),
                title: const Text('Edit Announcement'),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _showEditAnnouncementDialog();
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.share_rounded, color: AppColors.primary),
                title: const Text('Copy Room ID'),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: _roomNumericId));
                  Navigator.of(sheetCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Room ID $_roomNumericId copied!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final theme = _themes[_themeIndex];

    return Directionality(
      textDirection: strings.textDirection,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final state = _controller.state;
          final room = state.room;
          final filteredMessages = state.messages.where((m) {
            if (_chatFilter == 'Gifts') return m.content.contains('🎁');
            if (_chatFilter == 'Chat') return !m.isSystem;
            return true;
          }).toList();

          return Scaffold(
            backgroundColor: AppColors.background,
            body: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Full-bleed atmospheric backdrop
                Image.asset(
                  theme.asset,
                  fit: BoxFit.cover,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: theme.scrim,
                    ),
                  ),
                ),

                // 2. Main Foreground UI
                SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        children: [
                          // Top Header Bar
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 10, 4),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => _showParticipantsSheet(state),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: const Color(0xFF00D4FF),
                                            width: 1.5,
                                          ),
                                          image: DecorationImage(
                                            image: AssetImage(theme.asset),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: 155,
                                            child: Text(
                                              room.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              Text(
                                                'ID:$_roomNumericId',
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.72),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Icon(
                                                Icons.person_rounded,
                                                size: 12,
                                                color: Color(0xFF7DF9FF),
                                              ),
                                              Text(
                                                ' ${state.participants.length} ›',
                                                style: const TextStyle(
                                                  color: Color(0xFF7DF9FF),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                _TopCircleAction(
                                  icon: Icons.ios_share_rounded,
                                  tooltip: 'Share',
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: _roomNumericId),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Room ID $_roomNumericId copied!',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 6),
                                _TopCircleAction(
                                  icon: Icons.more_horiz_rounded,
                                  tooltip: 'Room Studio & Shop',
                                  onTap: _openRoomStudio,
                                ),
                                const SizedBox(width: 6),
                                _TopCircleAction(
                                  icon: Icons.power_settings_new_rounded,
                                  tooltip: 'Keep or Exit room',
                                  iconColor: const Color(0xFFFF6B8B),
                                  onTap: _openExitOrKeepOverlay,
                                ),
                              ],
                            ),
                          ),

                          // Sub-header: Club / Room Bonus + Top Listeners
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                            child: Row(
                              children: [
                                _StatusPill(
                                  icon: Icons.favorite_rounded,
                                  label: 'Club 99',
                                  colors: const [
                                    Color(0xFF7C4DFF),
                                    Color(0xFFEC4899),
                                  ],
                                  onTap: _showPkModal,
                                ),
                                const SizedBox(width: 6),
                                _StatusPill(
                                  icon: Icons.diamond_rounded,
                                  label: 'Bonus $_roomCharm',
                                  colors: const [
                                    Color(0xFF06B6D4),
                                    Color(0xFF6366F1),
                                  ],
                                  onTap: _showGiftSheet,
                                ),
                                const SizedBox(width: 6),
                                _ConnectionPill(
                                  status: state.connectionStatus,
                                  onRetry: state.errorMessage != null
                                      ? () => _controller.connect()
                                      : null,
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => _showParticipantsSheet(state),
                                  child: Row(
                                    children: [
                                      for (var i = 0; i < 3; i++)
                                        Container(
                                          margin: const EdgeInsets.only(left: 2),
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white
                                                .withValues(alpha: 0.2),
                                            border: Border.all(
                                              color: Colors.white54,
                                              width: 1,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.person_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Colors.white70,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // 8-Seat Aurora Grid (2 rows × 4 columns)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: state.seats.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                mainAxisExtent: 92,
                              ),
                              itemBuilder: (context, index) {
                                final seat = state.seats[index];
                                return _AuroraSeatTile(
                                  seat: seat,
                                  isLocked: _lockedSeats.contains(seat.seatNumber),
                                  onTap: () => _openSeatSheet(seat, state),
                                );
                              },
                            ),
                          ),

                          // Middle Stage Controls (All Filter + PK + Weekly CP)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
                            child: Row(
                              children: [
                                PopupMenuButton<String>(
                                  color: AppColors.surface,
                                  onSelected: (v) =>
                                      setState(() => _chatFilter = v),
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 'All', child: Text('All')),
                                    PopupMenuItem(value: 'Chat', child: Text('Chat')),
                                    PopupMenuItem(value: 'Gifts', child: Text('Gifts')),
                                  ],
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: Colors.white24),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _chatFilter,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: Colors.white70,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: _showPkModal,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFF4D8D),
                                          Color(0xFF7C4DFF),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(99),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFFF4D8D)
                                              .withValues(alpha: 0.45),
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                    child: const Text(
                                      'PK',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => context.go(AppRoutes.games),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF4C1D95),
                                          Color(0xFFDB2777),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFFFFD54F),
                                        width: 1,
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('🎡', style: TextStyle(fontSize: 12)),
                                        SizedBox(width: 4),
                                        Text(
                                          'Weekly CP',
                                          style: TextStyle(
                                            color: Color(0xFFFFE082),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Live Chat + Notice + Editable Announcement Feed
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
                              children: [
                                // Community Guidelines Glass Card
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.1),
                                    ),
                                  ),
                                  child: const Text(
                                    'Please respect each other and chat in a friendly manner. Abuse or harmful content is not allowed.',
                                    style: TextStyle(
                                      color: Color(0xFFFFD580),
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ),

                                // Editable Announcement Card
                                GestureDetector(
                                  onTap: _showEditAnnouncementDialog,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFF7C4DFF)
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Row(
                                          children: [
                                            Text(
                                              'Announcement:',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(width: 6),
                                            Icon(
                                              Icons.edit_rounded,
                                              size: 13,
                                              color: Color(0xFF7DF9FF),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          _announcement,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // "Come on mic" Interactive Gradient Banner
                                GestureDetector(
                                  onTap: () => _hopOnFirstOpenSeat(state),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF9333EA),
                                          Color(0xFFEC4899),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Come on mic and chat together~',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.mic_rounded,
                                          color: Color(0xFFFFD54F),
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Live Chat Messages
                                ...filteredMessages.map(
                                  (msg) => Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: msg.isSystem
                                          ? AppColors.primary
                                              .withValues(alpha: 0.25)
                                          : Colors.black
                                              .withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.1),
                                      ),
                                    ),
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          height: 1.3,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: '${msg.senderName}: ',
                                            style: TextStyle(
                                              color: msg.isSystem
                                                  ? const Color(0xFF7DF9FF)
                                                  : const Color(0xFFFF80AB),
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          TextSpan(
                                            text: msg.content,
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Inline Chat Input Bar (when toggled)
                          if (_showChatInput)
                            Container(
                              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                              color: Colors.black.withValues(alpha: 0.65),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _chatController,
                                      focusNode: _chatFocusNode,
                                      onSubmitted: (_) => _sendMessage(),
                                      style:
                                          const TextStyle(color: Colors.white),
                                      decoration: InputDecoration(
                                        hintText: 'Say something...',
                                        isDense: true,
                                        filled: true,
                                        fillColor: AppColors.surfaceElevated,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton.filled(
                                    onPressed: _sendMessage,
                                    icon: const Icon(Icons.send_rounded),
                                  ),
                                ],
                              ),
                            ),

                          // Bottom Action Dock
                          Container(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.72),
                                ],
                              ),
                            ),
                            child: Row(
                              children: [
                                _DockCircleButton(
                                  icon: state.isSpeakerphoneOn
                                      ? Icons.volume_up_rounded
                                      : Icons.volume_off_rounded,
                                  tooltip: 'Speaker',
                                  onTap: _controller.toggleSpeakerphone,
                                ),
                                const SizedBox(width: 8),
                                _DockCircleButton(
                                  icon: state.isMuted
                                      ? Icons.mic_off_rounded
                                      : Icons.mic_rounded,
                                  tooltip: state.isSpeaker
                                      ? (state.isMuted ? 'Unmute' : 'Mute')
                                      : 'Take a seat to speak',
                                  activeColor: state.isSpeaker
                                      ? (state.isMuted
                                          ? AppColors.error
                                          : AppColors.primary)
                                      : null,
                                  onTap: state.isSpeaker
                                      ? _controller.toggleMute
                                      : () => _hopOnFirstOpenSeat(state),
                                ),
                                const SizedBox(width: 8),
                                _DockCircleButton(
                                  icon: Icons.chat_bubble_rounded,
                                  tooltip: 'Chat',
                                  onTap: () {
                                    setState(
                                      () => _showChatInput = !_showChatInput,
                                    );
                                    if (_showChatInput) {
                                      Future.microtask(
                                        () => _chatFocusNode.requestFocus(),
                                      );
                                    }
                                  },
                                ),
                                const SizedBox(width: 8),
                                _DockCircleButton(
                                  icon: Icons.emoji_emotions_rounded,
                                  tooltip: 'Reactions',
                                  onTap: _showEmojiSheet,
                                ),
                                const Spacer(),
                                // Glowing Gift Box Button
                                GestureDetector(
                                  onTap: _showGiftSheet,
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFF6B6B),
                                          Color(0xFFFFB300),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFFF6B6B)
                                              .withValues(alpha: 0.45),
                                          blurRadius: 12,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.card_giftcard_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _DockCircleButton(
                                  icon: Icons.sports_esports_rounded,
                                  tooltip: 'Games',
                                  activeColor: const Color(0xFF10B981),
                                  onTap: () => context.go(AppRoutes.games),
                                ),
                                const SizedBox(width: 8),
                                _DockCircleButton(
                                  icon: Icons.menu_rounded,
                                  tooltip: 'Room Menu',
                                  onTap: _showRoomMenuSheet,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Floating Emoji Reaction Burst
                if (_floatingReaction != null)
                  IgnorePointer(
                    child: Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.5, end: 1.25),
                        duration: const Duration(milliseconds: 500),
                        builder: (context, scale, child) => Transform.scale(
                          scale: scale,
                          child: child,
                        ),
                        child: Text(
                          _floatingReaction!,
                          style: const TextStyle(fontSize: 72),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TopCircleAction extends StatelessWidget {
  const _TopCircleAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.38),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectionPill extends StatelessWidget {
  const _ConnectionPill({required this.status, this.onRetry});

  final VoiceConnectionStatus status;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      VoiceConnectionStatus.connected => ('LIVE', AppColors.success),
      VoiceConnectionStatus.connecting => ('SYNC', AppColors.warning),
      VoiceConnectionStatus.reconnecting => ('SYNC', AppColors.warning),
      VoiceConnectionStatus.error => ('RETRY', AppColors.error),
      VoiceConnectionStatus.disconnected => ('OFFLINE', AppColors.textMuted),
    };

    return GestureDetector(
      onTap: onRetry,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _AuroraSeatTile extends StatelessWidget {
  const _AuroraSeatTile({
    required this.seat,
    required this.onTap,
    this.isLocked = false,
  });

  final SpeakerSeat seat;
  final VoidCallback onTap;
  final bool isLocked;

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
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (isLocked ? const Color(0xFFF59E0B) : const Color(0xFF7C4DFF))
                        .withValues(alpha: 0.28),
                    Colors.black.withValues(alpha: 0.42),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFFFFD580).withValues(alpha: 0.65),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.25),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Icon(
                isLocked ? Icons.lock_rounded : Icons.mic_none_rounded,
                color: isLocked ? Colors.white70 : const Color(0xFFFFE082),
                size: 24,
              ),
            ),
          const SizedBox(height: 5),
          Text(
            seat.isOccupied
                ? (seat.displayName ?? 'Speaker')
                : 'Seat ${seat.seatNumber}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: seat.isOccupied
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.78),
              fontSize: 11,
              fontWeight: seat.isOccupied ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DockCircleButton extends StatelessWidget {
  const _DockCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.activeColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: activeColor ?? Colors.black.withValues(alpha: 0.45),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _RoomExitCircleAction extends StatelessWidget {
  const _RoomExitCircleAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1CE2A8), Color(0xFF0FB88A)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF14D9A2).withValues(alpha: 0.45),
                  blurRadius: 22,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 38),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
