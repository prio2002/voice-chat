import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/demo_showcase_config.dart';
import '../../auth/data/test_users_registry.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';

class RankingEntry {
  const RankingEntry({
    required this.userId,
    required this.displayName,
    required this.score,
  });

  final String userId;
  final String displayName;
  final int score;
}

/// Fun Star Royal Palace Ranking Screen matching the exact reference UI:
/// - Main tabs: "Stars of Wealth" (Royal Gold) & "Stars of Charm" (Royal Rose-Pink)
/// - Sub-tabs: "Today" | "This week" | "Last week" | "Reward"
/// - Live countdown pill, 3D Winged TOP1 Crest + TOP2/TOP3 Royal Shields,
///   ornate corner-gem ranked list, sticky bottom "My Rank" bar, and full TOP1/2/3 Reward showcase.
class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() => _RankingScreenState();
}

enum _MainBoard { wealth, charm }

enum _SubTab { today, thisWeek, lastWeek, reward }

class _RankingScreenState extends ConsumerState<RankingScreen>
    with SingleTickerProviderStateMixin {
  _MainBoard _mainBoard = _MainBoard.wealth;
  _SubTab _subTab = _SubTab.today;
  late Timer _countdownTimer;
  late AnimationController _shimmerCtrl;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  bool get _isWealth => _mainBoard == _MainBoard.wealth;

  String _formatCountdown() {
    if (_subTab == _SubTab.today) {
      final endOfDay = DateTime(_now.year, _now.month, _now.day, 23, 59, 59);
      final diff = endOfDay.difference(_now);
      final h = diff.inHours.clamp(0, 23).toString().padLeft(2, '0');
      final m = (diff.inMinutes % 60).clamp(0, 59).toString().padLeft(2, '0');
      final s = (diff.inSeconds % 60).clamp(0, 59).toString().padLeft(2, '0');
      return '$h:$m:$s';
    }
    final daysUntilSunday = (7 - _now.weekday) % 7;
    final endOfWeek = DateTime(
      _now.year,
      _now.month,
      _now.day + (daysUntilSunday == 0 ? 7 : daysUntilSunday),
      23,
      59,
      59,
    );
    final diff = endOfWeek.difference(_now);
    final d = diff.inDays.clamp(0, 6);
    final h = (diff.inHours % 24).clamp(0, 23).toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).clamp(0, 59).toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).clamp(0, 59).toString().padLeft(2, '0');
    return '${d}D $h:$m:$s';
  }

  String _formatScore(int score) {
    if (score >= 1000000) {
      return '${(score / 1000000).toStringAsFixed(2)}M';
    }
    if (score >= 1000) {
      return '${(score / 1000).toStringAsFixed(2)}K';
    }
    return '$score';
  }

  void _showRulesDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor:
            _isWealth ? const Color(0xFF231509) : const Color(0xFF2A0920),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: _isWealth
                ? const Color(0xFFF59E0B)
                : const Color(0xFFEC4899),
            width: 1.5,
          ),
        ),
        title: Text(
          _isWealth ? 'Stars of Wealth Rules' : 'Stars of Charm Rules',
          style: TextStyle(
            color: _isWealth
                ? const Color(0xFFFDE047)
                : const Color(0xFFFF88CC),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          _isWealth
              ? '1. Stars of Wealth ranks users by total Coins/Diamonds sent as gifts in Voice Rooms.\n\n'
                  '2. Daily ranking resets every day at 00:00.\n\n'
                  '3. Weekly TOP1, TOP2, and TOP3 automatically receive exclusive Nameplate (7Day), Animated Avatar Frame (7Day), and 500K / 250K / 100K Coins!'
              : '1. Stars of Charm ranks hosts & users by total Gift value received in Voice Rooms.\n\n'
                  '2. Daily ranking resets every day at 00:00.\n\n'
                  '3. Weekly TOP1, TOP2, and TOP3 automatically receive exclusive Charm Nameplate (7Day), Animated Rose Frame (7Day), and 500K / 250K / 100K Coins!',
          style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 13),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: _isWealth
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFFEC4899),
              foregroundColor: Colors.white,
            ),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  List<RankingEntry> _buildLeaderboardEntries() {
    if (!kEnableShowcaseDemoData) {
      return TestUsersRegistry.accounts
          .map(
            (acc) => RankingEntry(
              userId: acc.user.id,
              displayName: acc.user.displayName,
              score: 0,
            ),
          )
          .toList();
    }

    final int periodFactor = switch (_subTab) {
      _SubTab.today => 1,
      _SubTab.thisWeek => 4,
      _SubTab.lastWeek => 3,
      _SubTab.reward => 1,
    };

    if (_isWealth) {
      return [
        RankingEntry(
          userId: 'user-1',
          displayName: '👑 KING RAFI 🇧🇩',
          score: 48560000 * periodFactor,
        ),
        RankingEntry(
          userId: 'user-3',
          displayName: 'Tanvir Royal',
          score: 13035000 * periodFactor,
        ),
        RankingEntry(
          userId: 'demo-w-3',
          displayName: 'Prince Zayan',
          score: 11330000 * periodFactor,
        ),
        RankingEntry(
          userId: 'user-5',
          displayName: 'Mehedi Boss',
          score: 5725000 * periodFactor,
        ),
        RankingEntry(
          userId: 'demo-w-5',
          displayName: 'Arif Sultan',
          score: 4650000 * periodFactor,
        ),
        RankingEntry(
          userId: 'demo-w-6',
          displayName: 'Siam VIP',
          score: 3550000 * periodFactor,
        ),
        RankingEntry(
          userId: 'demo-w-7',
          displayName: 'Farhan Star',
          score: 2460000 * periodFactor,
        ),
        RankingEntry(
          userId: 'demo-w-8',
          displayName: 'Nabil Khan',
          score: 1600000 * periodFactor,
        ),
        RankingEntry(
          userId: 'demo-w-9',
          displayName: 'Rakib Legend',
          score: 1030000 * periodFactor,
        ),
        RankingEntry(
          userId: 'demo-w-10',
          displayName: 'Mahin BD',
          score: 712000 * periodFactor,
        ),
      ];
    }

    // Stars of Charm
    return [
      RankingEntry(
        userId: 'user-2',
        displayName: '🌸 Queen Nadia 🇧🇩',
        score: 42800000 * periodFactor,
      ),
      RankingEntry(
        userId: 'user-4',
        displayName: 'Sadia Angel ✨',
        score: 14920000 * periodFactor,
      ),
      RankingEntry(
        userId: 'demo-c-3',
        displayName: 'Princess Zara',
        score: 10450000 * periodFactor,
      ),
      RankingEntry(
        userId: 'demo-c-4',
        displayName: 'Meher Rose 🌹',
        score: 6180000 * periodFactor,
      ),
      RankingEntry(
        userId: 'demo-c-5',
        displayName: 'Tisha Melody',
        score: 4820000 * periodFactor,
      ),
      RankingEntry(
        userId: 'demo-c-6',
        displayName: 'Anika Star',
        score: 3290000 * periodFactor,
      ),
      RankingEntry(
        userId: 'demo-c-7',
        displayName: 'Lamia Doll',
        score: 2150000 * periodFactor,
      ),
      RankingEntry(
        userId: 'demo-c-8',
        displayName: 'Nusrat Queen',
        score: 1490000 * periodFactor,
      ),
      RankingEntry(
        userId: 'demo-c-9',
        displayName: 'Farzana VIP',
        score: 980000 * periodFactor,
      ),
      RankingEntry(
        userId: 'demo-c-10',
        displayName: 'Mahiya BD',
        score: 640000 * periodFactor,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authControllerProvider).user;
    final custom = ref.watch(profileCustomizationProvider);

    final entries = _buildLeaderboardEntries();

    final top1 = entries.isNotEmpty ? entries[0] : null;
    final top2 = entries.length > 1 ? entries[1] : null;
    final top3 = entries.length > 2 ? entries[2] : null;
    final rest = entries.length > 3 ? entries.sublist(3) : <RankingEntry>[];

    // Current user rank lookup
    final myUserId = authUser?.id ?? '';
    final myIndex = entries.indexWhere((e) => e.userId == myUserId);
    final myRankLabel = myIndex >= 0 ? '${myIndex + 1}' : '50+';
    final myScore = myIndex >= 0 ? entries[myIndex].score : 0;
    final myDisplayName = custom.customDisplayName?.trim().isNotEmpty == true
        ? custom.customDisplayName!
        : (authUser?.displayName ?? 'Fun Star User');

    final primaryAccent =
        _isWealth ? const Color(0xFFFDE047) : const Color(0xFFFF9AD5);
    final borderGold =
        _isWealth ? const Color(0xFFE5B55C) : const Color(0xFFF48FB1);
    final gemColor =
        _isWealth ? const Color(0xFFEF4444) : const Color(0xFFEC4899);
    final panelBg = _isWealth
        ? const Color(0xFF1F1206).withValues(alpha: 0.88)
        : const Color(0xFF2B071E).withValues(alpha: 0.88);
    final bgAsset = _isWealth
        ? 'assets/images/ui/ranking_wealth_bg.jpg'
        : 'assets/images/ui/ranking_charm_bg.jpg';

    return Scaffold(
      backgroundColor:
          _isWealth ? const Color(0xFF120A04) : const Color(0xFF190412),
      body: Stack(
        children: [
          // 1. Full-Bleed Luxury Palace Background
          Positioned.fill(
            child: Image.asset(
              bgAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: _isWealth
                        ? const [Color(0xFF2B1807), Color(0xFF120903)]
                        : const [Color(0xFF3E0A2C), Color(0xFF160410)],
                  ),
                ),
              ),
            ),
          ),

          // Atmospheric Dark Scrim for Perfect Text Contrast
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.35, 0.72, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.black.withValues(alpha: 0.22),
                    Colors.black.withValues(alpha: 0.62),
                    Colors.black.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
          ),

          // 2. Main Foreground Content
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top Bar: < | Stars of Wealth | Stars of Charm | ?
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _MainBoardTab(
                              label: 'Stars of Wealth',
                              selected: _isWealth,
                              accentColor: const Color(0xFFFDE047),
                              gemColor: const Color(0xFFEF4444),
                              onTap: () => setState(
                                () => _mainBoard = _MainBoard.wealth,
                              ),
                            ),
                            const SizedBox(width: 20),
                            _MainBoardTab(
                              label: 'Stars of Charm',
                              selected: !_isWealth,
                              accentColor: const Color(0xFFFFA8DC),
                              gemColor: const Color(0xFFEC4899),
                              onTap: () => setState(
                                () => _mainBoard = _MainBoard.charm,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _showRulesDialog,
                        icon: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white54,
                              width: 1.5,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              '?',
                              style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 4 Sub-Tabs: Today | This week | Last week | Reward
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.32),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: borderGold.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      _SubTabPill(
                        label: 'Today',
                        selected: _subTab == _SubTab.today,
                        isWealth: _isWealth,
                        onTap: () => setState(() => _subTab = _SubTab.today),
                      ),
                      _SubTabPill(
                        label: 'This week',
                        selected: _subTab == _SubTab.thisWeek,
                        isWealth: _isWealth,
                        onTap: () => setState(() => _subTab = _SubTab.thisWeek),
                      ),
                      _SubTabPill(
                        label: 'Last week',
                        selected: _subTab == _SubTab.lastWeek,
                        isWealth: _isWealth,
                        onTap: () => setState(() => _subTab = _SubTab.lastWeek),
                      ),
                      _SubTabPill(
                        label: 'Reward',
                        selected: _subTab == _SubTab.reward,
                        isWealth: _isWealth,
                        onTap: () => setState(() => _subTab = _SubTab.reward),
                      ),
                    ],
                  ),
                ),

                // Body: Either Leaderboard (Today / This week / Last week) OR Reward Showcase
                Expanded(
                  child: _subTab == _SubTab.reward
                      ? _RewardShowcaseList(isWealth: _isWealth)
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                          children: [
                            // Countdown Timer Pill (only on Today & This week)
                            if (_subTab == _SubTab.today ||
                                _subTab == _SubTab.thisWeek)
                              Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.52),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: borderGold.withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.alarm_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        _formatCountdown(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              const SizedBox(height: 8),

                            // TOP 1 Ornate Winged Hero Crest
                            if (top1 != null)
                              AnimatedBuilder(
                                animation: _shimmerCtrl,
                                builder: (context, child) {
                                  final glow = 0.8 + (_shimmerCtrl.value * 0.25);
                                  return _Top1WingedCrest(
                                    entry: top1,
                                    isWealth: _isWealth,
                                    scoreText: _formatScore(top1.score),
                                    glowFactor: glow,
                                  );
                                },
                              ),

                            const SizedBox(height: 10),

                            // TOP 2 & TOP 3 Ornate Shield Cards Side-by-Side
                            Row(
                              children: [
                                Expanded(
                                  child: top2 != null
                                      ? _RunnerUpRoyalShield(
                                          rank: 2,
                                          entry: top2,
                                          isWealth: _isWealth,
                                          scoreText: _formatScore(top2.score),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: top3 != null
                                      ? _RunnerUpRoyalShield(
                                          rank: 3,
                                          entry: top3,
                                          isWealth: _isWealth,
                                          scoreText: _formatScore(top3.score),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Ornate Framed List Container (Ranks 4+)
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: double.infinity,
                                  constraints:
                                      const BoxConstraints(minHeight: 210),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: panelBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: borderGold,
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: borderGold.withValues(alpha: 0.2),
                                        blurRadius: 16,
                                      ),
                                    ],
                                  ),
                                  child: rest.isEmpty
                                      ? Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 54,
                                          ),
                                          child: Center(
                                            child: Text(
                                              'আরও ইউজার জয়েন করলে র‍্যাঙ্ক ৪+ এখানে দেখাবে',
                                              style: TextStyle(
                                                color: Colors.white
                                                    .withValues(alpha: 0.5),
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        )
                                      : Column(
                                          children: [
                                            for (var i = 0;
                                                i < rest.length;
                                                i++) ...[
                                              _RankedListRow(
                                                rank: i + 4,
                                                entry: rest[i],
                                                isWealth: _isWealth,
                                                scoreText:
                                                    _formatScore(rest[i].score),
                                                rankColor: primaryAccent,
                                              ),
                                              if (i < rest.length - 1)
                                                Divider(
                                                  height: 14,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.08),
                                                ),
                                            ],
                                          ],
                                        ),
                                ),
                                // Corner Ruby / Pink Gems
                                Positioned(
                                  top: -5,
                                  left: -4,
                                  child: _CornerGem(color: gemColor),
                                ),
                                Positioned(
                                  top: -5,
                                  right: -4,
                                  child: _CornerGem(color: gemColor),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),

                // 3. Sticky Bottom "My Rank" Bar (Hidden on Reward tab)
                if (_subTab != _SubTab.reward)
                  _StickyMyRankBar(
                    rankLabel: myRankLabel,
                    displayName: myDisplayName,
                    avatarBytes: custom.avatarBytes,
                    scoreText: _formatScore(myScore),
                    isWealth: _isWealth,
                    borderGold: borderGold,
                    gemColor: gemColor,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MainBoardTab extends StatelessWidget {
  const _MainBoardTab({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.gemColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accentColor;
  final Color gemColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected ? accentColor : Colors.white54,
              fontSize: 16,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
              shadows: selected
                  ? [
                      Shadow(
                        color: accentColor.withValues(alpha: 0.6),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(height: 5),
          if (selected)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, accentColor],
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: math.pi / 4,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: gemColor,
                      border: Border.all(color: accentColor, width: 1),
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accentColor, Colors.transparent],
                    ),
                  ),
                ),
              ],
            )
          else
            const SizedBox(height: 7),
        ],
      ),
    );
  }
}

class _SubTabPill extends StatelessWidget {
  const _SubTabPill({
    required this.label,
    required this.selected,
    required this.isWealth,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isWealth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeBorder =
        isWealth ? const Color(0xFFF59E0B) : const Color(0xFFFF65B3);
    final activeBg =
        isWealth ? const Color(0xFF2B1906) : const Color(0xFF4A0D33);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: selected
              ? BoxDecoration(
                  color: activeBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: activeBorder, width: 1.6),
                  boxShadow: [
                    BoxShadow(
                      color: activeBorder.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ],
                )
              : null,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white70,
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _Top1WingedCrest extends StatelessWidget {
  const _Top1WingedCrest({
    required this.entry,
    required this.isWealth,
    required this.scoreText,
    required this.glowFactor,
  });

  final RankingEntry entry;
  final bool isWealth;
  final String scoreText;
  final double glowFactor;

  @override
  Widget build(BuildContext context) {
    final wingPrimary =
        isWealth ? const Color(0xFFFDE047) : const Color(0xFFFF88CC);
    final wingSecondary =
        isWealth ? const Color(0xFFD97706) : const Color(0xFFDB2777);
    final ribbonColors = isWealth
        ? const [Color(0xFF991B1B), Color(0xFFDC2626), Color(0xFF991B1B)]
        : const [Color(0xFF831843), Color(0xFFEC4899), Color(0xFF831843)];

    return Column(
      children: [
        SizedBox(
          height: 158,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ornate 3D Wings behind TOP 1 Avatar
              CustomPaint(
                size: const Size(290, 140),
                painter: _RoyalWingsPainter(
                  primary: wingPrimary,
                  secondary: wingSecondary,
                  isWealth: isWealth,
                ),
              ),

              // Royal Crown above Avatar
              Positioned(
                top: 4,
                child: Icon(
                  Icons.workspace_premium_rounded,
                  color: wingPrimary,
                  size: 38,
                  shadows: [
                    Shadow(
                      color: wingSecondary,
                      blurRadius: 12 * glowFactor,
                    ),
                  ],
                ),
              ),

              // Glowing Metallic Circular Avatar Frame
              Positioned(
                top: 32,
                child: Container(
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(4.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        wingPrimary,
                        wingSecondary,
                        Colors.white,
                        wingPrimary,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: wingPrimary.withValues(alpha: 0.55 * glowFactor),
                        blurRadius: 22,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFF1F1226),
                    child: Text(
                      entry.displayName.isNotEmpty
                          ? entry.displayName[0].toUpperCase()
                          : '1',
                      style: TextStyle(
                        color: wingPrimary,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),

              // Ornate "Top1" Ribbon Banner
              Positioned(
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: ribbonColors),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: wingPrimary, width: 1.6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Text(
                    'Top1',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Display Name Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                ribbonColors[1].withValues(alpha: 0.72),
                Colors.transparent,
              ],
            ),
          ),
          child: Text(
            entry.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 4),

        // Score Row
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(isWealth ? '🪙' : '🎁', style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 5),
            Text(
              scoreText,
              style: const TextStyle(
                color: Color(0xFFFDE047),
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RunnerUpRoyalShield extends StatelessWidget {
  const _RunnerUpRoyalShield({
    required this.rank,
    required this.entry,
    required this.isWealth,
    required this.scoreText,
  });

  final int rank;
  final RankingEntry entry;
  final bool isWealth;
  final String scoreText;

  @override
  Widget build(BuildContext context) {
    final isSecond = rank == 2;
    final shieldColors = isSecond
        ? (isWealth
            ? const [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF1E40AF)]
            : const [Color(0xFF4C1D95), Color(0xFF8B5CF6), Color(0xFF5B21B6)])
        : (isWealth
            ? const [Color(0xFF451A03), Color(0xFF7C2D12), Color(0xFF451A03)]
            : const [Color(0xFF7C2D12), Color(0xFFD97757), Color(0xFF7C2D12)]);
    final rimColor = isSecond
        ? const Color(0xFFCBD5E1)
        : (isWealth ? const Color(0xFFF59E0B) : const Color(0xFFFDBA74));

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.fromLTRB(10, 44, 10, 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: shieldColors,
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
            border: Border.all(color: rimColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: shieldColors[1].withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                entry.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isWealth ? '🪙' : '🎁',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    scoreText,
                    style: const TextStyle(
                      color: Color(0xFFFDE047),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Crown + Circular Avatar + Rank Crest
        Positioned(
          top: -2,
          child: Column(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: rimColor,
                size: 22,
              ),
              Container(
                width: 58,
                height: 58,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: rimColor, width: 2.2),
                  color: const Color(0xFF17132E),
                ),
                child: CircleAvatar(
                  backgroundColor: shieldColors.first,
                  child: Text(
                    entry.displayName.isNotEmpty
                        ? entry.displayName[0].toUpperCase()
                        : '$rank',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Small Rank Number Badge
        Positioned(
          top: 66,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: shieldColors.first,
              shape: BoxShape.circle,
              border: Border.all(color: rimColor, width: 1.5),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RankedListRow extends StatelessWidget {
  const _RankedListRow({
    required this.rank,
    required this.entry,
    required this.isWealth,
    required this.scoreText,
    required this.rankColor,
  });

  final int rank;
  final RankingEntry entry;
  final bool isWealth;
  final String scoreText;
  final Color rankColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: rankColor,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 22,
            backgroundColor: isWealth
                ? const Color(0xFF451A03)
                : const Color(0xFF500724),
            child: Text(
              entry.displayName.isNotEmpty
                  ? entry.displayName[0].toUpperCase()
                  : '$rank',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              entry.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(isWealth ? '🪙' : '🎁', style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 5),
          Text(
            scoreText,
            style: const TextStyle(
              color: Color(0xFFFDE047),
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyMyRankBar extends StatelessWidget {
  const _StickyMyRankBar({
    required this.rankLabel,
    required this.displayName,
    required this.avatarBytes,
    required this.scoreText,
    required this.isWealth,
    required this.borderGold,
    required this.gemColor,
  });

  final String rankLabel;
  final String displayName;
  final dynamic avatarBytes;
  final String scoreText;
  final bool isWealth;
  final Color borderGold;
  final Color gemColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            18,
            12,
            18,
            MediaQuery.paddingOf(context).bottom + 12,
          ),
          decoration: BoxDecoration(
            color:
                isWealth ? const Color(0xFF231407) : const Color(0xFF26091A),
            border: Border(top: BorderSide(color: borderGold, width: 2)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  rankLabel,
                  style: TextStyle(
                    color: borderGold,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 21,
                backgroundColor: borderGold.withValues(alpha: 0.25),
                backgroundImage:
                    avatarBytes != null ? MemoryImage(avatarBytes) : null,
                child: avatarBytes == null
                    ? Text(
                        displayName.isNotEmpty
                            ? displayName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(isWealth ? '🪙' : '🎁', style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 5),
              Text(
                scoreText,
                style: const TextStyle(
                  color: Color(0xFFFDE047),
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -7,
          child: _CornerGem(color: gemColor, size: 12),
        ),
      ],
    );
  }
}

/// Reward Tab matching image_2.png, image_6.png, and image_7.png:
/// Ornate TOP1 (500K Coins), TOP2 (250K Coins), TOP3 (100K Coins) luxury frames.
class _RewardShowcaseList extends StatelessWidget {
  const _RewardShowcaseList({required this.isWealth});

  final bool isWealth;

  @override
  Widget build(BuildContext context) {
    final prefix = isWealth ? 'Weekly Wealth' : 'Weekly Charm';
    final tiers = [
      (
        rank: 'TOP1',
        ribbon: 'Weekly Top 1',
        coins: '500K Coins',
        ringColors: isWealth
            ? const [Color(0xFFFDE047), Color(0xFFDC2626)]
            : const [Color(0xFFFF88CC), Color(0xFFEC4899)],
      ),
      (
        rank: 'TOP2',
        ribbon: 'Weekly Top 2',
        coins: '250K Coins',
        ringColors: const [Color(0xFF93C5FD), Color(0xFF2563EB)],
      ),
      (
        rank: 'TOP3',
        ribbon: 'Weekly Top 3',
        coins: '100K Coins',
        ringColors: const [Color(0xFFFDBA74), Color(0xFFBE7B69)],
      ),
    ];

    final borderGold =
        isWealth ? const Color(0xFFE5B55C) : const Color(0xFFF48FB1);
    final panelBg = isWealth
        ? const Color(0xFF221307).withValues(alpha: 0.92)
        : const Color(0xFF2C071E).withValues(alpha: 0.92);
    final gemColor =
        isWealth ? const Color(0xFFEF4444) : const Color(0xFFEC4899);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      itemCount: tiers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 22),
      itemBuilder: (context, index) {
        final tier = tiers[index];
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 14),
              padding: const EdgeInsets.fromLTRB(18, 34, 18, 22),
              decoration: BoxDecoration(
                color: panelBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderGold, width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: borderGold.withValues(alpha: 0.25),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Left Reward: Ornate Nameplate Ribbon (7Day)
                      Expanded(
                        child: _RewardItemTile(
                          borderColor: borderGold,
                          title: '$prefix ${tier.rank}',
                          subtitle: '7Day',
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: tier.ringColors),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white70,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              tier.ribbon,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Right Reward: Ornate Animated Winged Frame (7Day)
                      Expanded(
                        child: _RewardItemTile(
                          borderColor: borderGold,
                          title: '$prefix ${tier.rank}',
                          subtitle: '7Day',
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: tier.ringColors.first,
                                width: 4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: tier.ringColors.last
                                      .withValues(alpha: 0.6),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                tier.rank,
                                style: TextStyle(
                                  color: tier.ringColors.first,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Bottom Centered Reward: Golden Heart Coin (500K / 250K / 100K)
                  SizedBox(
                    width: 146,
                    child: _RewardItemTile(
                      borderColor: borderGold,
                      title: tier.coins,
                      subtitle: null,
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFDE047), Color(0xFFD97706)],
                          ),
                          border: Border.all(
                            color: const Color(0xFFFFFBEB),
                            width: 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF59E0B)
                                  .withValues(alpha: 0.55),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Color(0xFFB45309),
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Top Ornate Header Plaque ("TOP1" / "TOP2" / "TOP3")
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isWealth
                      ? const [Color(0xFF451A03), Color(0xFF78350F)]
                      : const [Color(0xFF500724), Color(0xFF9D174D)],
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: borderGold, width: 1.8),
              ),
              child: Text(
                tier.rank,
                style: TextStyle(
                  color: isWealth
                      ? const Color(0xFFFDE047)
                      : const Color(0xFFFFC1E3),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            // Bottom Center Gem Accent
            Positioned(
              bottom: -6,
              child: _CornerGem(color: gemColor, size: 12),
            ),
          ],
        );
      },
    );
  }
}

class _RewardItemTile extends StatelessWidget {
  const _RewardItemTile({
    required this.borderColor,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final Color borderColor;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 102,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor.withValues(alpha: 0.7),
              width: 1.6,
            ),
          ),
          child: Center(child: child),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: borderColor,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class _CornerGem extends StatelessWidget {
  const _CornerGem({required this.color, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: const Color(0xFFFDE047), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.75),
              blurRadius: 8,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoyalWingsPainter extends CustomPainter {
  const _RoyalWingsPainter({
    required this.primary,
    required this.secondary,
    required this.isWealth,
  });

  final Color primary;
  final Color secondary;
  final bool isWealth;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 6;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [primary, secondary],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // Draw symmetrical layered luxury angel/royal wings
    for (final side in [-1.0, 1.0]) {
      for (var feather = 0; feather < 4; feather++) {
        final spreadX = (84.0 + (3 - feather) * 18.0) * side;
        final spreadY = -48.0 + feather * 24.0;
        final path = Path()
          ..moveTo(cx + (28 * side), cy - 8 + feather * 8)
          ..quadraticBezierTo(
            cx + (spreadX * 0.75),
            cy + spreadY - 12,
            cx + spreadX,
            cy + spreadY,
          )
          ..quadraticBezierTo(
            cx + (spreadX * 0.65),
            cy + spreadY + 20,
            cx + (24 * side),
            cy + 8 + feather * 8,
          )
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoyalWingsPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.isWealth != isWealth;
}
