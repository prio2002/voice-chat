import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_speaker_avatar.dart';
import '../../../core/widgets/glass_card.dart';
import '../../auth/data/test_users_registry.dart';
import '../../auth/presentation/auth_providers.dart';

class _FriendItem {
  const _FriendItem({
    required this.name,
    required this.handle,
    required this.initials,
    required this.color,
    required this.statusText,
    required this.isOnline,
  });

  final String name;
  final String handle;
  final String initials;
  final Color color;
  final String statusText;
  final bool isOnline;
}

/// Friends screen showing the real registered Fun Star accounts (no demo bots).
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  static const List<Color> _palette = [
    Color(0xFF7C4DFF),
    Color(0xFFFF4D8D),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF00B8D9),
  ];

  final List<_FriendItem> _requests = [];

  List<_FriendItem> _buildRealUsers(String? currentUserId) {
    final others = TestUsersRegistry.accounts
        .where((acc) => acc.user.id != currentUserId)
        .toList();
    return [
      for (var i = 0; i < others.length; i++)
        _FriendItem(
          name: others[i].user.displayName,
          handle: '@${others[i].user.username}',
          initials: others[i].user.initials,
          color: _palette[i % _palette.length],
          statusText: 'ID: ${others[i].numericId}',
          isOnline: true,
        ),
    ];
  }

  void _acceptRequest(_FriendItem request) {
    setState(() {
      _requests.remove(request);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentUserId = ref.watch(authControllerProvider).user?.id;
    final friends = _buildRealUsers(currentUserId);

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
                'Your Friends (${friends.length})',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ...friends.map(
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
                                '${friend.handle} • ${friend.statusText}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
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
      ),
    );
  }
}
