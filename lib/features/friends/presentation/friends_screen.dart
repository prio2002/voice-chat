import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_speaker_avatar.dart';
import '../../../core/widgets/glass_card.dart';

class _FriendItem {
  const _FriendItem({
    required this.name,
    required this.handle,
    required this.initials,
    required this.color,
    required this.statusText,
    required this.isOnline,
    this.activeRoomId,
  });

  final String name;
  final String handle;
  final String initials;
  final Color color;
  final String statusText;
  final bool isOnline;
  final String? activeRoomId;
}

/// Friends screen showing pending requests and online/offline friends.
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final List<_FriendItem> _requests = [
    const _FriendItem(
      name: 'Mehedi Hasan',
      handle: '@mehedi_live',
      initials: 'MH',
      color: Color(0xFF00B8D9),
      statusText: 'Wants to connect with you',
      isOnline: true,
    ),
  ];

  final List<_FriendItem> _friends = [
    const _FriendItem(
      name: 'Rafi Hasan',
      handle: '@rafi_host',
      initials: 'RH',
      color: Color(0xFF7C4DFF),
      statusText: 'Live in Late Night Bangla Adda',
      isOnline: true,
      activeRoomId: 'room-101',
    ),
    const _FriendItem(
      name: 'Nadia Islam',
      handle: '@nadia_sings',
      initials: 'NI',
      color: Color(0xFFFF4D8D),
      statusText: 'Live in Acoustic Guitar & Singing',
      isOnline: true,
      activeRoomId: 'room-102',
    ),
    const _FriendItem(
      name: 'Tanvir Ahmed',
      handle: '@tanvir_gg',
      initials: 'TA',
      color: Color(0xFF10B981),
      statusText: 'Online',
      isOnline: true,
    ),
    const _FriendItem(
      name: 'Farhana Akter',
      handle: '@farhana_a',
      initials: 'FA',
      color: Color(0xFFF59E0B),
      statusText: 'Last seen 2h ago',
      isOnline: false,
    ),
  ];

  void _acceptRequest(_FriendItem request) {
    setState(() {
      _requests.remove(request);
      _friends.insert(
        0,
        _FriendItem(
          name: request.name,
          handle: request.handle,
          initials: request.initials,
          color: request.color,
          statusText: 'Online',
          isOnline: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              if (_requests.isNotEmpty) ...[
                Text(
                  'Friend Requests (${_requests.length})',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ..._requests.map(
                  (req) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          AnimatedSpeakerAvatar(
                            initials: req.initials,
                            color: req.color,
                            size: 46,
                            isOnline: req.isOnline,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  req.name,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  req.statusText,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            onPressed: () => _acceptRequest(req),
                            child: const Text('Accept'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                'Your Friends (${_friends.length})',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ..._friends.map(
                (friend) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        AnimatedSpeakerAvatar(
                          initials: friend.initials,
                          color: friend.color,
                          size: 46,
                          isOnline: friend.isOnline,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                friend.name,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                friend.statusText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: friend.activeRoomId != null
                                      ? AppColors.secondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (friend.activeRoomId != null)
                          FilledButton.tonal(
                            onPressed: () =>
                                context.push('/room/${friend.activeRoomId}'),
                            child: const Text('Join'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
