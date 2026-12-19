import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../home/presentation/home_screen.dart';

/// Notifications & Messages screen (বার্তা / প্রজ্ঞাপন) matching the inbox screenshot.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  bool _showNotificationBanner = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: CustomScrollView(
            slivers: [
              // Royal Red Header: প্রজ্ঞাপন
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.paddingOf(context).top + 12,
                    left: 16,
                    right: 16,
                    bottom: 14,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF7B0C18),
                        Color(0xFFC1202F),
                        Color(0xFF8F1222),
                      ],
                    ),
                  ),
                  child: const Text(
                    'প্রজ্ঞাপন',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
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
                              const Expanded(
                                child: Text(
                                  'নোটিফিকেশন চালু করুন, বন্ধুদের মেসেজ আর কখনো মিস করবেন না',
                                  style: TextStyle(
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
                                child: const Text(
                                  'সেটিংসে যান',
                                  style: TextStyle(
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

                      // 3 Quick Action Tiles: কমেন্ট, লাইক, অনুগামী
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
                              label: 'কমেন্ট',
                              onTap: () => context.go(AppRoutes.moments),
                            ),
                            _QuickCategoryTile(
                              icon: Icons.thumb_up_rounded,
                              color: const Color(0xFFFF4D67),
                              label: 'লাইক',
                              onTap: () => context.go(AppRoutes.moments),
                            ),
                            _QuickCategoryTile(
                              icon: Icons.people_alt_rounded,
                              color: const Color(0xFF22C55E),
                              label: 'অনুগামী',
                              onTap: () => context.push(AppRoutes.friends),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Inbox List: সিস্টেম, এক্টিভিটি, MyVoice Team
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
                              title: 'সিস্টেম',
                              subtitle: 'MyVoice-এ স্বাগতম!',
                              onTap: () {},
                            ),
                            const Divider(height: 1, indent: 72),
                            _InboxRow(
                              icon: Icons.flag_rounded,
                              color: const Color(0xFFFF6B6B),
                              title: 'এক্টিভিটি',
                              subtitle: '৫-জন লাইভ ভয়েস টেস্ট রুমে জয়েন করুন!',
                              dateLabel: '19/12 2026',
                              unreadCount: 2,
                              onTap: () => context.push(
                                '/room/${fiveUserTestRoom.id}',
                                extra: fiveUserTestRoom,
                              ),
                            ),
                            const Divider(height: 1, indent: 72),
                            _InboxRow(
                              icon: Icons.headset_mic_rounded,
                              color: const Color(0xFF22C55E),
                              title: 'MyVoice Team',
                              subtitle: 'যেকোনো সাহায্যের জন্য মেসেজ করুন',
                              onTap: () => context.push(AppRoutes.friends),
                            ),
                          ],
                        ),
                      ),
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
    this.dateLabel,
    this.unreadCount = 0,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? dateLabel;
  final int unreadCount;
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF1E2230),
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (dateLabel != null)
                        Text(
                          dateLabel!,
                          style: const TextStyle(
                            color: Color(0xFF8A8F9E),
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF8A8F9E),
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (unreadCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF3B30),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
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
