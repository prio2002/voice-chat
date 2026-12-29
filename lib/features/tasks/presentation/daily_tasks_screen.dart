import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';

class _TaskItem {
  _TaskItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.target,
    required this.rewardPoints,
    this.progress = 0,
    this.route,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final int target;
  final int rewardPoints;
  int progress;
  bool claimed = false;
  final String? route;

  bool get isCompleted => progress >= target;
}

class _ExchangeReward {
  const _ExchangeReward({
    required this.id,
    required this.name,
    required this.emoji,
    required this.cost,
    required this.colors,
  });

  final String id;
  final String name;
  final String emoji;
  final int cost;
  final List<Color> colors;
}

/// Original Fun Star Daily Task Center (দৈনিক টাস্ক সেন্টার).
///
/// Combines a live Task Points balance, 7-day check-in streak, reward exchange
/// shelf, Daily Tasks with progress bars, and Novice Tasks.
class DailyTasksScreen extends ConsumerStatefulWidget {
  const DailyTasksScreen({super.key});

  @override
  ConsumerState<DailyTasksScreen> createState() => _DailyTasksScreenState();
}

class _DailyTasksScreenState extends ConsumerState<DailyTasksScreen> {
  static const List<int> _checkInRewards = [10, 20, 50, 30, 40, 60, 150];

  static const List<_ExchangeReward> _exchangeItems = [
    _ExchangeReward(
      id: 'room-lock',
      name: 'রুম লক',
      emoji: '🔐',
      cost: 10,
      colors: [Color(0xFFFF7A59), Color(0xFFFFB347)],
    ),
    _ExchangeReward(
      id: 'gold-crown',
      name: 'গোল্ডেন মুকুট',
      emoji: '👑',
      cost: 800,
      colors: [Color(0xFFFFD54F), Color(0xFFF59E0B)],
    ),
    _ExchangeReward(
      id: 'fire-dragon',
      name: 'জ্বলন্ত ড্রাগন',
      emoji: '🐉',
      cost: 1000,
      colors: [Color(0xFFEF4444), Color(0xFFF97316)],
    ),
    _ExchangeReward(
      id: 'aurora-vip',
      name: 'Aurora ব্যাজ',
      emoji: '💎',
      cost: 500,
      colors: [Color(0xFF7C4DFF), Color(0xFF00D4FF)],
    ),
  ];

  int _points = 500;
  int _checkedInDays = 2; // Day 1 & Day 2 already done
  bool _checkedInToday = false;
  final Set<String> _redeemedIds = {};

  late final List<_TaskItem> _dailyTasks = [
    _TaskItem(
      id: 'stay-5',
      title: 'যেকোনো রুমে ৫ মিনিট থাকুন',
      subtitle: 'লাইভ ভয়েস রুমে আড্ডা দিন',
      icon: Icons.schedule_rounded,
      iconColor: const Color(0xFFFF9800),
      target: 5,
      progress: 5,
      rewardPoints: 30,
      route: AppRoutes.home,
    ),
    _TaskItem(
      id: 'stay-15',
      title: 'যেকোনো রুমে ১৫ মিনিট থাকুন',
      subtitle: 'বন্ধুদের সাথে ভয়েস রুমে সময় কাটান',
      icon: Icons.timer_rounded,
      iconColor: const Color(0xFFF59E0B),
      target: 15,
      progress: 6,
      rewardPoints: 50,
      route: AppRoutes.home,
    ),
    _TaskItem(
      id: 'mic-5',
      title: '৫ মিনিট রুমে মাইকে থাকুন',
      subtitle: 'যেকোনো সিটে বসে কথা বলুন',
      icon: Icons.mic_rounded,
      iconColor: const Color(0xFF7C4DFF),
      target: 5,
      progress: 0,
      rewardPoints: 40,
      route: AppRoutes.home,
    ),
    _TaskItem(
      id: 'chat-1',
      title: 'রুমে চ্যাট করুন',
      subtitle: 'যেকোনো রুমে একটি মেসেজ পাঠান',
      icon: Icons.chat_bubble_rounded,
      iconColor: const Color(0xFF06B6D4),
      target: 1,
      progress: 0,
      rewardPoints: 20,
      route: AppRoutes.home,
    ),
    _TaskItem(
      id: 'follow-2',
      title: 'আরও ২ জনকে ফলো করুন',
      subtitle: 'মুহূর্ত পেজ থেকে নতুন বন্ধু ফলো করুন',
      icon: Icons.person_add_alt_1_rounded,
      iconColor: const Color(0xFFEC4899),
      target: 2,
      progress: 1,
      rewardPoints: 30,
      route: AppRoutes.moments,
    ),
    _TaskItem(
      id: 'recharge-10',
      title: '১০ ডায়মন্ড রিচার্জ করুন',
      subtitle: 'ওয়ালেট থেকে ডায়মন্ড টপ-আপ করুন',
      icon: Icons.diamond_rounded,
      iconColor: const Color(0xFF3B82F6),
      target: 10,
      progress: 0,
      rewardPoints: 60,
      route: AppRoutes.wallet,
    ),
    _TaskItem(
      id: 'pk-5',
      title: '৫টি PK রাউন্ড সম্পন্ন করুন',
      subtitle: 'রুমের PK ব্যাটেলে অংশ নিন',
      icon: Icons.flash_on_rounded,
      iconColor: const Color(0xFFFF4D8D),
      target: 5,
      progress: 0,
      rewardPoints: 80,
      route: AppRoutes.home,
    ),
    _TaskItem(
      id: 'gift-1',
      title: 'রুমে গিফট সেন্ড করুন',
      subtitle: 'পছন্দের হোস্টকে একটি গিফট দিন',
      icon: Icons.card_giftcard_rounded,
      iconColor: const Color(0xFF10B981),
      target: 1,
      progress: 0,
      rewardPoints: 40,
      route: AppRoutes.home,
    ),
  ];

  late final List<_TaskItem> _noviceTasks = [
    _TaskItem(
      id: 'album-1',
      title: 'অ্যালবামে ছবি আপলোড করুন',
      subtitle: 'প্রোফাইল আরও সুন্দর করে সাজান',
      icon: Icons.photo_library_rounded,
      iconColor: const Color(0xFF8B5CF6),
      target: 1,
      progress: 0,
      rewardPoints: 40,
      route: AppRoutes.profileDetail,
    ),
    _TaskItem(
      id: 'friend-1',
      title: 'একজন নতুন বন্ধু বানান',
      subtitle: 'একে অপরকে ফলো করে বন্ধু হন',
      icon: Icons.groups_rounded,
      iconColor: const Color(0xFF0EA5E9),
      target: 1,
      progress: 0,
      rewardPoints: 30,
      route: AppRoutes.moments,
    ),
    _TaskItem(
      id: 'profile-1',
      title: 'প্রোফাইল তথ্য পূরণ করুন',
      subtitle: 'ছবি ও বায়ো যুক্ত করে বোনাস জিতুন',
      icon: Icons.verified_user_rounded,
      iconColor: const Color(0xFF22C55E),
      target: 1,
      progress: 1,
      rewardPoints: 50,
      route: AppRoutes.profileDetail,
    ),
  ];

  void _handleCheckIn() {
    if (_checkedInToday) return;
    final dayIdx = _checkedInDays.clamp(0, 6);
    final reward = _checkInRewards[dayIdx];
    setState(() {
      _checkedInToday = true;
      _checkedInDays = (_checkedInDays + 1).clamp(1, 7);
      _points += reward;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎉 দৈনিক চেক-ইন সফল! +$reward স্কোর যোগ হয়েছে!'),
      ),
    );
  }

  void _redeemReward(_ExchangeReward item) {
    if (_redeemedIds.contains(item.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.name} ইতিমধ্যেই আনলক করা আছে!')),
      );
      return;
    }
    if (_points < item.cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'আরও ${item.cost - _points} স্কোর প্রয়োজন। দৈনিক টাস্ক সম্পন্ন করুন!',
          ),
        ),
      );
      return;
    }
    setState(() {
      _points -= item.cost;
      _redeemedIds.add(item.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✨ অভিনন্দন! ${item.emoji} ${item.name} বিনিময় সফল!'),
      ),
    );
  }

  void _handleTaskAction(_TaskItem task) {
    if (task.claimed) return;
    if (task.isCompleted) {
      setState(() {
        task.claimed = true;
        _points += task.rewardPoints;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🎁 +${task.rewardPoints} স্কোর সংগ্রহ করা হয়েছে!'),
        ),
      );
      return;
    }

    // Advance progress by 1 for instant interactive feedback + navigate if needed
    setState(() {
      task.progress = (task.progress + 1).clamp(0, task.target);
    });
    if (task.isCompleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ "${task.title}" সম্পন্ন! এখন "সংগ্রহ" বাটনে ট্যাপ করুন।'),
        ),
      );
    } else if (task.route != null) {
      context.go(task.route!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return Directionality(
      textDirection: strings.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1E1B3A),
          elevation: 0,
          centerTitle: true,
          title: Text(
            strings.t('daily_tasks'),
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
              children: [
                // 1. Hero Points Banner (Aurora Indigo -> Cyan)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF5B35F5), Color(0xFF00B8D9)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'আমার স্কোর (My Points)',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Text('💎', style: TextStyle(fontSize: 26)),
                                const SizedBox(width: 8),
                                Text(
                                  '$_points',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.workspace_premium_rounded,
                          color: Color(0xFFFFE082),
                          size: 38,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Reward Exchange Shelf (বিনিময়)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'পুরস্কার বিনিময়',
                            style: TextStyle(
                              color: Color(0xFF1E1B3A),
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Spacer(),
                          Text(
                            '💎 স্কোর দিয়ে আনলক করুন',
                            style: TextStyle(
                              color: Color(0xFF7C4DFF),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 138,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _exchangeItems.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (_, idx) {
                            final item = _exchangeItems[idx];
                            final owned = _redeemedIds.contains(item.id);
                            return Container(
                              width: 110,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8F9FC),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFFE7E9F2),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient:
                                          LinearGradient(colors: item.colors),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      item.emoji,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF1E1B3A),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '💎 ${item.cost}',
                                    style: const TextStyle(
                                      color: Color(0xFFEC4899),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 26,
                                    child: ElevatedButton(
                                      onPressed: () => _redeemReward(item),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: owned
                                            ? const Color(0xFF22C55E)
                                            : const Color(0xFFFF9800),
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                      ),
                                      child: Text(
                                        owned ? 'আনলকড' : 'বিনিময়',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3. 7-Day Daily Check-in Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'দৈনিক চেক-ইন (Daily Check-in)',
                        style: TextStyle(
                          color: Color(0xFF1E1B3A),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'প্রতিদিন সাইন ইন করে ফ্রি স্কোর ও বোনাস জিতুন',
                        style: TextStyle(
                          color: Color(0xFF7B809A),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(7, (i) {
                          final done = i < _checkedInDays;
                          final isGift = i == 2 || i == 6;
                          return Column(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: done
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFF7C4DFF),
                                            Color(0xFF00D4FF),
                                          ],
                                        )
                                      : null,
                                  color: done
                                      ? null
                                      : const Color(0xFFF1F3F9),
                                  border: Border.all(
                                    color: done
                                        ? Colors.transparent
                                        : const Color(0xFFDDE1EE),
                                  ),
                                ),
                                child: isGift
                                    ? const Text(
                                        '🎁',
                                        style: TextStyle(fontSize: 18),
                                      )
                                    : Text(
                                        '+${_checkInRewards[i]}',
                                        style: TextStyle(
                                          color: done
                                              ? Colors.white
                                              : const Color(0xFF3A3F58),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Day ${i + 1}',
                                style: TextStyle(
                                  color: done
                                      ? const Color(0xFF7C4DFF)
                                      : const Color(0xFF8C92A8),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: _checkedInToday
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF9CA3AF),
                                      Color(0xFF6B7280),
                                    ],
                                  )
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFF00C9A7),
                                      Color(0xFF00B4D8),
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: ElevatedButton(
                            onPressed: _checkedInToday ? null : _handleCheckIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            child: Text(
                              _checkedInToday
                                  ? 'আজকের চেক-ইন সম্পন্ন ✓'
                                  : 'চেক-ইন করে পুরস্কার নিন',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 4. Daily Tasks Section
                _buildTaskGroupCard('দৈনিক কর্ম (Daily Tasks)', _dailyTasks),
                const SizedBox(height: 14),

                // 5. Novice Tasks Section
                _buildTaskGroupCard('নতুন ইউজার টাস্ক (Novice Tasks)', _noviceTasks),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskGroupCard(String heading, List<_TaskItem> tasks) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              color: Color(0xFF1E1B3A),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          ...tasks.map((task) {
            final ratio = (task.progress / task.target).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: task.iconColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(task.icon, color: task.iconColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                task.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF1E1B3A),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '(${task.progress}/${task.target})',
                              style: const TextStyle(
                                color: Color(0xFF7B809A),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          task.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF8C92A8),
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 5,
                                  backgroundColor: const Color(0xFFECEEF6),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    task.iconColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '💎 +${task.rewardPoints}',
                              style: const TextStyle(
                                color: Color(0xFFEC4899),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 72,
                    height: 32,
                    child: ElevatedButton(
                      onPressed: task.claimed
                          ? null
                          : () => _handleTaskAction(task),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: task.claimed
                            ? const Color(0xFFE5E7EB)
                            : task.isCompleted
                                ? const Color(0xFF22C55E)
                                : const Color(0xFF00B4D8),
                        foregroundColor: task.claimed
                            ? const Color(0xFF6B7280)
                            : Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: Text(
                        task.claimed
                            ? 'সম্পন্ন'
                            : task.isCompleted
                                ? 'সংগ্রহ'
                                : 'যাওয়া',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
