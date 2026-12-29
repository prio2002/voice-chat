import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/test_users_registry.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';
import '../data/social_rankings_store.dart';

/// Original Fun Star CP & Friend Star Screen — Starlight Indigo-Magenta hero,
/// Ranking / Ranking Rewards / Weekly Rewards tabs, live countdown,
/// and real Invite CP/Friend action using the 5 registered accounts.
class CpFriendStarScreen extends ConsumerStatefulWidget {
  const CpFriendStarScreen({super.key});

  @override
  ConsumerState<CpFriendStarScreen> createState() => _CpFriendStarScreenState();
}

class _CpFriendStarScreenState extends ConsumerState<CpFriendStarScreen> {
  int _selectedTab = 0; // 0: Ranking, 1: Ranking Rewards, 2: Weekly Rewards
  late final Timer _timer;
  Duration _remaining =
      const Duration(days: 1, hours: 23, minutes: 19, seconds: 40);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining.inSeconds > 0) {
          _remaining -= const Duration(seconds: 1);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  void _openInviteSheet() {
    final currentUser = ref.read(authControllerProvider).user;
    final candidates = TestUsersRegistry.accounts
        .where((a) => a.user.id != currentUser?.id)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1F1247),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Invite CP / Best Friend',
                  style: TextStyle(
                    color: Color(0xFFFDE047),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                ...candidates.map(
                  (acc) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFEC4899),
                      child: Text(
                        acc.user.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    title: Text(
                      acc.user.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      'ID: ${acc.numericId}',
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    trailing: FilledButton(
                      onPressed: () async {
                        final myName = currentUser?.displayName ?? 'You';
                        await ref
                            .read(socialRankingsProvider.notifier)
                            .addCpPair(
                              userA: myName,
                              userB: acc.user.displayName,
                            );
                        ref
                            .read(profileCustomizationProvider.notifier)
                            .setCpPartner(acc.user.displayName);
                        if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '💖 ${acc.user.displayName}-এর সাথে CP / Friend যুক্ত হয়েছে!',
                              ),
                            ),
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFACC15),
                        foregroundColor: const Color(0xFF2B1C06),
                      ),
                      child: const Text('Invite'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pairs = ref.watch(socialRankingsProvider).cpPairs;
    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final mins = _remaining.inMinutes % 60;
    final secs = _remaining.inSeconds % 60;

    return Scaffold(
      backgroundColor: const Color(0xFF1F1457),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF6D28D9),
                  Color(0xFF311B92),
                  Color(0xFF1A104B),
                ],
                stops: [0.0, 0.35, 1.0],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _selectedTab = 2),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: const Text(
                            'My Rewards',
                            style: TextStyle(
                              color: Color(0xFFFDE047),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Hero Emblem: Friend Star
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_rounded, color: Color(0xFFF472B6), size: 28),
                    SizedBox(width: 10),
                    Text(
                      'Friend Star',
                      style: TextStyle(
                        color: Color(0xFFFFF176),
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(color: Color(0xFFEC4899), blurRadius: 16),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(Icons.favorite_rounded, color: Color(0xFFF472B6), size: 28),
                  ],
                ),

                const SizedBox(height: 12),

                // Countdown Strip
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'CountDown  ',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                      _StarDigit(_two(days)),
                      const Text(' Days | ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      _StarDigit(_two(hours)),
                      const Text(' : ', style: TextStyle(color: Colors.white)),
                      _StarDigit(_two(mins)),
                      const Text(' : ', style: TextStyle(color: Colors.white)),
                      _StarDigit(_two(secs)),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 3 Pill Tabs: Ranking | Ranking Rewards | Weekly Rewards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      for (final (idx, label) in [
                        (0, 'Ranking'),
                        (1, 'Ranking\nRewards'),
                        (2, 'Weekly\nRewards'),
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedTab = idx),
                              child: Container(
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: _selectedTab == idx
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFFEC4899),
                                            Color(0xFF8B5CF6),
                                          ],
                                        )
                                      : null,
                                  color: _selectedTab == idx
                                      ? null
                                      : Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: _selectedTab == idx
                                        ? const Color(0xFFFDE047)
                                        : Colors.white24,
                                  ),
                                ),
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Body
                Expanded(
                  child: _selectedTab != 0
                      ? _buildRewardsList()
                      : pairs.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 28),
                                child: Text(
                                  'এখনো কোনো CP / Friend পেয়ার তৈরি হয়নি।\nনিচের Invite বাটনে ক্লিক করে বন্ধুকে ইনভাইট করুন!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(14, 4, 14, 96),
                              itemCount: pairs.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final pair = pairs[index];
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: index == 0
                                          ? const [
                                              Color(0xFFDC2626),
                                              Color(0xFFF59E0B),
                                            ]
                                          : const [
                                              Color(0xFF3B1E78),
                                              Color(0xFF2A1459),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: index == 0
                                          ? const Color(0xFFFDE047)
                                          : Colors.white12,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        'TOP${index + 1}',
                                        style: const TextStyle(
                                          color: Color(0xFFFDE047),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          '${pair.userA}  🤝  ${pair.userB}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '💎 ${pair.score}',
                                        style: const TextStyle(
                                          color: Color(0xFFFFF176),
                                          fontWeight: FontWeight.w900,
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

          // Sticky Bottom Invite Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      pairs.isEmpty
                          ? 'No Friend yet, go and Invite'
                          : 'Invite another Best Friend or CP',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 170,
                      height: 38,
                      child: FilledButton(
                        onPressed: _openInviteSheet,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFACC15),
                          foregroundColor: const Color(0xFF2B1C06),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: const Text(
                          'Invite',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardsList() {
    const rewards = [
      ('TOP 1 CP / Friend', 'Golden Couple Ring + Weekly CP Medal No.1 + 30,000 Coins'),
      ('TOP 2 CP / Friend', 'Silver Couple Ring + Weekly CP Medal No.2 + 15,000 Coins'),
      ('TOP 3 CP / Friend', 'Starlight Couple Frame + 8,000 Coins'),
    ];
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
      itemCount: rewards.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final (title, desc) = rewards[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFF472B6).withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.favorite_rounded, color: Color(0xFFF472B6), size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFFFDE047),
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      desc,
                      style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StarDigit extends StatelessWidget {
  const _StarDigit(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF311B92),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}
