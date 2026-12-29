import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/demo_showcase_config.dart';
import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/myvoice_neon_header.dart';

/// Notifications & Messages screen (বার্তা / প্রজ্ঞাপন) with live 17-language support.
class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key});

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  bool _showNotificationBanner = true;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: CustomScrollView(
            slivers: [
              // Neon Concert Wave Header
              SliverToBoxAdapter(
                child: MyVoiceNeonHeader(
                  tabs: [strings.t('notifications')],
                  selectedIndex: 0,
                  onTabSelected: (_) {},
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.all(14),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      // Notification Permission Card
                      if (_showNotificationBanner) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  strings.t('enable_notif'),
                                  style: const TextStyle(
                                    color: Color(0xFF1E2230),
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () {
                                  setState(
                                    () => _showNotificationBanner = false,
                                  );
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFC107),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                                child: Text(
                                  strings.t('go_settings'),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(
                                    () => _showNotificationBanner = false,
                                  );
                                },
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: Color(0xFF8A8F9E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // 3 Quick Action Tiles: Comments, Likes, Followers
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _QuickCategoryTile(
                              icon: Icons.chat_bubble_rounded,
                              color: const Color(0xFF6482E6),
                              label: strings.t('comments'),
                              onTap: () => context.go(AppRoutes.moments),
                            ),
                            _QuickCategoryTile(
                              icon: Icons.thumb_up_rounded,
                              color: const Color(0xFFFF4D67),
                              label: strings.t('likes'),
                              onTap: () => context.go(AppRoutes.moments),
                            ),
                            _QuickCategoryTile(
                              icon: Icons.people_alt_rounded,
                              color: const Color(0xFF22C55E),
                              label: strings.t('followers'),
                              onTap: () => context.push(AppRoutes.friends),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Inbox List: System, Activity, Fun Star Team
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _InboxRow(
                              icon: Icons.notifications_rounded,
                              color: const Color(0xFFFF9800),
                              title: strings.t('system'),
                              subtitle: 'Welcome to Fun Star!',
                              onTap: () {},
                            ),
                            const Divider(height: 1, indent: 72),
                            _InboxRow(
                              icon: Icons.flag_rounded,
                              color: const Color(0xFFFF6B6B),
                              title: strings.t('activity'),
                              subtitle: 'কোনো নতুন অ্যাক্টিভিটি নেই',
                              onTap: () => context.push(AppRoutes.rooms),
                            ),
                            const Divider(height: 1, indent: 72),
                            _InboxRow(
                              icon: Icons.headset_mic_rounded,
                              color: const Color(0xFF22C55E),
                              title: 'Fun Star Team',
                              subtitle: strings.t('help_feedback'),
                              onTap: () => context.push(AppRoutes.friends),
                            ),
                          ],
                        ),
                      ),
                      if (kEnableShowcaseDemoData) ...[
                        const SizedBox(height: 14),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            children: [
                              _InboxRow(
                                icon: Icons.music_note_rounded,
                                color: const Color(0xFFEC4899),
                                title: 'Nadia Islam',
                                subtitle:
                                    'আজ রাত ৯টায় মিউজিক রুমে চলে এসো! 🎵',
                                onTap: () => context.push(AppRoutes.rooms),
                              ),
                              const Divider(height: 1, indent: 72),
                              _InboxRow(
                                icon: Icons.workspace_premium_rounded,
                                color: const Color(0xFF7C3AED),
                                title: 'Rafi Hasan (ROYAL BENGAL)',
                                subtitle:
                                    'ফ্যামিলি অনার টপ ১ বোনাস ডায়মন্ড পাঠানো হয়েছে 👑',
                                onTap: () => context.push(AppRoutes.rooms),
                              ),
                              const Divider(height: 1, indent: 72),
                              _InboxRow(
                                icon: Icons.casino_rounded,
                                color: const Color(0xFFF59E0B),
                                title: 'Sadia Noor',
                                subtitle: 'লুডু ম্যাচ খেলবে? টেবিল রেডি! 🎲',
                                onTap: () => context.push(AppRoutes.games),
                              ),
                              const Divider(height: 1, indent: 72),
                              _InboxRow(
                                icon: Icons.favorite_rounded,
                                color: const Color(0xFFF43F5E),
                                title: 'Tanvir Ahmed',
                                subtitle:
                                    'ধন্যবাদ VIP গিফটের জন্য! দেখা হবে লাইভ রুমে ✨',
                                onTap: () => context.push(AppRoutes.rooms),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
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

class _QuickCategoryTile extends StatelessWidget {
  const _QuickCategoryTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF1E2230),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InboxRow extends StatelessWidget {
  const _InboxRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF1E2230),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF8A8F9E),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
