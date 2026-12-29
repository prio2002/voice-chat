import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';
import '../data/social_rankings_store.dart';

/// Original Fun Star Family Honor Screen — Cyber-Amethyst & Gold stage,
/// animated hexagonal crest, This Week / Last Week / Reward tabs,
/// live countdown, and real Create My Family action.
class FamilyHonorScreen extends ConsumerStatefulWidget {
  const FamilyHonorScreen({super.key});

  @override
  ConsumerState<FamilyHonorScreen> createState() => _FamilyHonorScreenState();
}

class _FamilyHonorScreenState extends ConsumerState<FamilyHonorScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTab = 0; // 0: This Week, 1: Last Week, 2: Reward
  late final AnimationController _pulseCtrl;
  late final Timer _countdownTimer;
  Duration _remaining =
      const Duration(days: 1, hours: 23, minutes: 20, seconds: 6);

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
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
    _pulseCtrl.dispose();
    _countdownTimer.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  void _openCreateFamilySheet() {
    final nameCtrl = TextEditingController();
    final mottoCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF151238),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            20,
            22,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create My Family',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFFDE047),
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Family Name',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'e.g. Royal Fun Star Club',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: mottoCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Family Tagline / Motto',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'Together we shine!',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final owner =
                        ref.read(authControllerProvider).user?.displayName ??
                            'Host';
                    await ref
                        .read(socialRankingsProvider.notifier)
                        .createFamily(
                          name: name,
                          ownerName: owner,
                          motto: mottoCtrl.text.trim(),
                        );
                    ref
                        .read(profileCustomizationProvider.notifier)
                        .setFamily(name);
                    if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('🎉 "$name" ফ্যামিলি তৈরি হয়েছে!'),
                        ),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFACC15),
                    foregroundColor: const Color(0xFF1F1606),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Create Family Now',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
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
    final families = ref.watch(socialRankingsProvider).families;
    final topFamily = families.isNotEmpty ? families.first : null;

    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final mins = _remaining.inMinutes % 60;
    final secs = _remaining.inSeconds % 60;

    return Scaffold(
      backgroundColor: const Color(0xFF0C153B),
      body: Stack(
        children: [
          // Deep Cyber-Amethyst & Indigo Stage Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF3E1075),
                  Color(0xFF1B1456),
                  Color(0xFF0A1438),
                ],
                stops: [0.0, 0.42, 1.0],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Color(0xFF38BDF8),
                          size: 26,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'ফ্যামিলি তৈরি করে ভয়েস রুম ও গিফট অ্যাক্টিভিটি দিয়ে টপ ১ অর্জন করুন।',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.help_outline_rounded,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                // Glowing Title: FAMILY HONOR
                const Text(
                  'FAMILY\nHONOR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFF59D),
                    fontSize: 32,
                    height: 1.0,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                    shadows: [
                      Shadow(
                        color: Color(0xFFF59E0B),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Animated Center Hexagonal Top-1 Family Crest
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (context, _) {
                    final dy = math.sin(_pulseCtrl.value * math.pi) * -5.0;
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            color: const Color(0xFFEC4899)
                                .withValues(alpha: 0.75 + _pulseCtrl.value * 0.25),
                            size: 34,
                          ),
                          const SizedBox(width: 14),
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF38BDF8),
                                  Color(0xFF7C3AED),
                                  Color(0xFFFACC15),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF38BDF8)
                                      .withValues(alpha: 0.45),
                                  blurRadius: 22,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(4),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF1F164D),
                              ),
                              child: Center(
                                child: topFamily == null
                                    ? const Text(
                                        '?',
                                        style: TextStyle(
                                          color: Color(0xFFFDE047),
                                          fontSize: 40,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      )
                                    : Text(
                                        topFamily.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Color(0xFFFDE047),
                                          fontSize: 38,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Icon(
                            Icons.bolt_rounded,
                            color: const Color(0xFF38BDF8)
                                .withValues(alpha: 0.75 + _pulseCtrl.value * 0.25),
                            size: 34,
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // Top 1 Family Ribbon Banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0EA5E9), Color(0xFF6366F1)],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: const Color(0xFF7DD3FC),
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    topFamily == null
                        ? 'THIS WEEK TOP 1 — OPEN'
                        : 'TOP 1 • ${topFamily.name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 13.5,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 3 Cyber Tabs: This Week Ranking | Last Week Ranking | Reward
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      for (final (idx, label) in [
                        (0, 'This Week\nRanking'),
                        (1, 'Last Week\nRanking'),
                        (2, 'Reward'),
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedTab = idx),
                              child: Container(
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: _selectedTab == idx
                                        ? const [
                                            Color(0xFF2563EB),
                                            Color(0xFF0EA5E9),
                                          ]
                                        : const [
                                            Color(0xFF172554),
                                            Color(0xFF1E1B4B),
                                          ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _selectedTab == idx
                                        ? const Color(0xFF7DD3FC)
                                        : Colors.white24,
                                  ),
                                ),
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _selectedTab == idx
                                        ? Colors.white
                                        : Colors.white70,
                                    fontSize: 12,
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

                const SizedBox(height: 10),

                // Countdown Bar
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF172554).withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'CountDown  ',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                      _CyberDigit(_two(days)),
                      const Text(' Days | ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      _CyberDigit(_two(hours)),
                      const Text(' : ', style: TextStyle(color: Colors.white)),
                      _CyberDigit(_two(mins)),
                      const Text(' : ', style: TextStyle(color: Colors.white)),
                      _CyberDigit(_two(secs)),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Tab Body
                Expanded(
                  child: _selectedTab == 2
                      ? _buildRewardsView()
                      : families.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 28),
                                child: Text(
                                  'এখনো কোনো ফ্যামিলি তৈরি করা হয়নি।\nনিচের "Create My Family" বাটনে ক্লিক করে প্রথম ফ্যামিলি তৈরি করুন!',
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
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 86),
                              itemCount: families.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final fam = families[index];
                                final isTop1 = index == 0;
                                return Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: isTop1
                                          ? const [
                                              Color(0xFF3B82F6),
                                              Color(0xFFA855F7),
                                            ]
                                          : const [
                                              Color(0xFF172554),
                                              Color(0xFF1E1B4B),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isTop1
                                          ? const Color(0xFFFDE047)
                                          : Colors.white12,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        'TOP${index + 1}',
                                        style: TextStyle(
                                          color: isTop1
                                              ? const Color(0xFFFDE047)
                                              : const Color(0xFF38BDF8),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: const Color(0xFF0F172A),
                                        child: Text(
                                          fam.name[0].toUpperCase(),
                                          style: const TextStyle(
                                            color: Color(0xFFFDE047),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              fam.name,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              'Owner: ${fam.ownerName} • ${fam.memberCount} Member',
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '🪙 ${fam.score}',
                                        style: const TextStyle(
                                          color: Color(0xFFFDE047),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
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

          // Sticky Bottom Golden CTA: Create My Family
          Positioned(
            left: 18,
            right: 18,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: _openCreateFamilySheet,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFACC15),
                    foregroundColor: const Color(0xFF1F1606),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Create My Family',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardsView() {
    const tiers = [
      ('TOP 1 Family', 'Royal Family Crest + 50,000 Bonus Coins + Room Frame (7 Days)'),
      ('TOP 2 Family', 'Silver Family Crest + 25,000 Bonus Coins + Badge (7 Days)'),
      ('TOP 3 Family', 'Bronze Family Crest + 10,000 Bonus Coins + Badge (5 Days)'),
    ];
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 86),
      itemCount: tiers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final (title, desc) = tiers[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFFACC15).withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: Color(0xFFFACC15), size: 30),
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
                        fontSize: 15,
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

class _CyberDigit extends StatelessWidget {
  const _CyberDigit(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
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
