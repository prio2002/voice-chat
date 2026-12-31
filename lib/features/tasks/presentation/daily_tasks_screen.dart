import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/domain/user_profile_model.dart';
import '../../social/data/invite_friends_service.dart';

class _CashLevelTier {
  const _CashLevelTier({
    required this.level,
    required this.rewardUsd,
    required this.targetRechargeUsd,
    required this.frameDays,
  });

  final int level;
  final String rewardUsd;
  final String targetRechargeUsd;
  final int frameDays;
}

class _CashRankEntry {
  const _CashRankEntry({
    required this.rank,
    required this.maskedName,
    required this.amount,
    required this.avatarAsset,
  });

  final int rank;
  final String maskedName;
  final String amount;
  final String avatarAsset;
}

/// Fun Star "Earn Cash" ("INVITE FRIEND EARN UP TO 4000$ Monthly") screen
/// matching the exact Golden Luxury reference screenshot.
class DailyTasksScreen extends ConsumerStatefulWidget {
  const DailyTasksScreen({super.key});

  @override
  ConsumerState<DailyTasksScreen> createState() => _DailyTasksScreenState();
}

class _DailyTasksScreenState extends ConsumerState<DailyTasksScreen> {
  static const Color _bgEspresso = Color(0xFF281607);
  static const Color _goldPanelTop = Color(0xFFFFD369);
  static const Color _goldPanelBottom = Color(0xFFF3A724);
  static const Color _brownCard = Color(0xFF6B3E16);
  static const Color _brownDark = Color(0xFF472309);
  static const Color _crimsonPill = Color(0xFFD91E48);
  static const Color _goldBright = Color(0xFFFFE57F);
  static const Color _inkBrown = Color(0xFF4A2508);

  int _selectedLevelIndex = 0;
  int _countdownSeconds = (3 * 86400) + (9 * 3600) + (16 * 60) + 47;
  Timer? _countdownTimer;

  static const List<_CashLevelTier> _levels = [
    _CashLevelTier(
      level: 1,
      rewardUsd: '0.20',
      targetRechargeUsd: '1.00',
      frameDays: 1,
    ),
    _CashLevelTier(
      level: 2,
      rewardUsd: '0.40',
      targetRechargeUsd: '3.00',
      frameDays: 3,
    ),
    _CashLevelTier(
      level: 3,
      rewardUsd: '0.60',
      targetRechargeUsd: '6.00',
      frameDays: 5,
    ),
    _CashLevelTier(
      level: 4,
      rewardUsd: '0.80',
      targetRechargeUsd: '10.00',
      frameDays: 7,
    ),
    _CashLevelTier(
      level: 5,
      rewardUsd: '2.00',
      targetRechargeUsd: '25.00',
      frameDays: 15,
    ),
  ];

  static const List<_CashRankEntry> _rankings = [
    _CashRankEntry(
      rank: 1,
      maskedName: '******',
      amount: '10369.00',
      avatarAsset: 'assets/images/moments/moment_rafi.jpg',
    ),
    _CashRankEntry(
      rank: 2,
      maskedName: '******',
      amount: '10251.60',
      avatarAsset: 'assets/images/moments/moment_tanvir.jpg',
    ),
    _CashRankEntry(
      rank: 3,
      maskedName: '******',
      amount: '9510.40',
      avatarAsset: 'assets/images/moments/moment_nadia.jpg',
    ),
    _CashRankEntry(
      rank: 4,
      maskedName: '******',
      amount: '8732.20',
      avatarAsset: 'assets/images/moments/moment_mehedi.jpg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_countdownSeconds > 0) _countdownSeconds--;
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _copyInviteAndShare(InviteFriendsState inviteState) {
    final text =
        '💵 Join Fun Star with my code ${inviteState.inviteCode} and earn up to \$4000 Monthly!\n'
        'Link: ${inviteState.inviteLink}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Invite link & code (${inviteState.inviteCode}) copied!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showHowToGuide() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF331807),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: _goldBright, width: 1.3),
        ),
        title: const Text(
          'How to get cash',
          style: TextStyle(
            color: _goldBright,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: const Text(
          '1. Share your personal Fun Star invite link with friends.\n'
          '2. When your invited friends recharge, your level increases automatically.\n'
          '3. Claim cash rewards up to \$4,000/month and withdraw anytime!',
          style: TextStyle(
            color: Color(0xFFFFF3D6),
            fontSize: 13.5,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Got it',
              style: TextStyle(color: _goldBright, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  void _showWithdrawDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF331807),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: _goldBright, width: 1.3),
        ),
        title: const Text(
          'Withdraw Cash',
          style: TextStyle(
            color: _goldBright,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: const Text(
          'Your current withdrawable cash balance is 0.00 USD.\nInvite friends to reach Lv.1 and unlock instant withdrawals.',
          style: TextStyle(
            color: Color(0xFFFFF3D6),
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: _goldBright, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authControllerProvider).user;
    final numericId = authUser != null
        ? UserProfileModel.numericIdFromUserId(authUser.id)
        : '66099951';
    final inviteState = ref.watch(inviteFriendsProvider(numericId));
    final selectedTier = _levels[_selectedLevelIndex];

    final days = _countdownSeconds ~/ 86400;
    final hours = (_countdownSeconds % 86400) ~/ 3600;
    final mins = (_countdownSeconds % 3600) ~/ 60;
    final secs = _countdownSeconds % 60;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bgEspresso,
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 28,
          ),
          child: Column(
            children: [
              // 1. Top Hero Banner (Get Coins | Get Cash + INVITE FRIEND EARN UP To 4000$ Monthly)
              _buildHeroHeader(context),

              // 2. Section 1: Golden Panel — Reward Rules
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _GoldenSectionPanel(
                  title: 'Reward Rules',
                  child: Column(
                    children: [
                      const SizedBox(height: 14),
                      // Countdown Strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF39C38), Color(0xFFE67E22)],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Countdown:',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _CountdownBox(value: '$days'),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                'Days',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _CountdownBox(
                              value: hours.toString().padLeft(2, '0'),
                            ),
                            const _CountdownColon(),
                            _CountdownBox(
                              value: mins.toString().padLeft(2, '0'),
                            ),
                            const _CountdownColon(),
                            _CountdownBox(
                              value: secs.toString().padLeft(2, '0'),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Subtitle
                      const Text(
                        'Invite friends to recharge and you can get the\nfollowing rewards ⓘ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _inkBrown,
                          fontSize: 12.5,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 3-Column Level / Recharge / Reward Summary Table
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Column(
                          children: [
                            Container(
                              color: const Color(0xFFF5A946),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: const Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Current\nLevel',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _inkBrown,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Total Friend\nRecharge',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _inkBrown,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Total Cash\nReward',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _inkBrown,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              color: const Color(0xFFA66024),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: const Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Lv.0',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '0 USD',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '0 USD',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Interactive Level Selector Strip (Lv.1 $0.20 .. Lv.5 $2.00)
                      SizedBox(
                        height: 48,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _levels.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final tier = _levels[index];
                            final active = index == _selectedLevelIndex;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedLevelIndex = index),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? _crimsonPill
                                          : const Color(0xFF8B572A),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Lv.${tier.level}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? _crimsonPill
                                          : const Color(0xFFB8792E),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '\$ ${tier.rewardUsd}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Selected Level Reward Box (Lv.X Reward)
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFB86A14), Color(0xFF7A3B08)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFFE599),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          children: [
                            // Crimson "Lv.1 Reward" header ribbon
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 4,
                              ),
                              decoration: const BoxDecoration(
                                color: _crimsonPill,
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(10),
                                ),
                              ),
                              child: Text(
                                'Lv.${selectedTier.level} Reward',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _RewardSquareItem(
                                  emoji: '💵',
                                  label: '${selectedTier.rewardUsd}USD',
                                ),
                                const SizedBox(width: 18),
                                _RewardSquareItem(
                                  emoji: '👑',
                                  label: 'Frame*${selectedTier.frameDays}days',
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.28),
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(10.8),
                                ),
                              ),
                              child: Text(
                                'Friend Recharge:  0.00 USD / ${selectedTier.targetRechargeUsd} USD',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFFFF3D6),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Glossy Orange-Red CTA Button: "Invite friends to get cash"
                      GestureDetector(
                        onTap: () => _copyInviteAndShare(inviteState),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFF922B), Color(0xFFF03E1A)],
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFFFFE599),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFEA580C)
                                    .withValues(alpha: 0.45),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('💵', style: TextStyle(fontSize: 22)),
                              SizedBox(width: 8),
                              Text(
                                'Invite friends to get cash',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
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

              const SizedBox(height: 24),

              // 3. Section 2: Golden Panel — How to get cash
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _GoldenSectionPanel(
                  title: 'How to get cash',
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: GestureDetector(
                      onTap: _showHowToGuide,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 148,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/images/ui/invite_treasure_hero.jpg',
                                fit: BoxFit.cover,
                              ),
                              Container(
                                color: Colors.black.withValues(alpha: 0.35),
                              ),
                              Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'INVITE FRIEND EARN',
                                      style: TextStyle(
                                        color: _goldBright,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.6,
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: _goldBright,
                                          width: 1.6,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 32,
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
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // 4. Section 3: Dark Mahogany "My Cash" Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF421C09), Color(0xFF6B3212)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE5B54D).withValues(alpha: 0.65),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('💵', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          const Text(
                            'My Cash',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _showWithdrawDialog,
                            child: const Text(
                              'History >',
                              style: TextStyle(
                                color: Color(0xFFD6B484),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Text(
                            '0.00 USD',
                            style: TextStyle(
                              color: Color(0xFFFFF3D6),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _showWithdrawDialog,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFFFFF28A),
                                    Color(0xFFF5B82E),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF5B82E)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: const Text(
                                'Withdraw',
                                style: TextStyle(
                                  color: Color(0xFF3B1505),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 5. Section 4: Golden Panel — Invite Record
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _GoldenSectionPanel(
                  title: 'Invite Record',
                  child: Column(
                    children: [
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _BrownStatTile(
                              icon: Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDBEAFE),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Color(0xFF1E3A8A),
                                  size: 24,
                                ),
                              ),
                              value: '${inviteState.invitedFriends.length}',
                              label: 'Total Friends',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _BrownStatTile(
                              icon: const CircleAvatar(
                                radius: 19,
                                backgroundColor: Color(0xFFFACC15),
                                child: Text(
                                  '💵',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                              value: '0.00 USD',
                              label: 'Total Rewards',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF9C6924),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          '◀   12/28/2026 - 1/3/2027   ▶',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF9C6924)
                              .withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Friend Weekly Recharge:  💵 0.00 USD',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: 54,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5EEAD4), Color(0xFF14B8A6)],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.inventory_2_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'no content',
                        style: TextStyle(
                          color: _inkBrown.withValues(alpha: 0.75),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 6. Section 5: Golden Panel — Ranking
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _GoldenSectionPanel(
                  title: 'Ranking',
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      ..._rankings.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                child: Text(
                                  '${entry.rank}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: _inkBrown,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              CircleAvatar(
                                radius: 19,
                                backgroundImage: AssetImage(entry.avatarAsset),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  entry.maskedName,
                                  style: const TextStyle(
                                    color: _inkBrown,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    '💵',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  Text(
                                    entry.amount,
                                    style: const TextStyle(
                                      color: Color(0xFF78350F),
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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

  Widget _buildHeroHeader(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 235 + topPad,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/ui/invite_treasure_hero.jpg',
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.3, 0.8, 1.0],
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.transparent,
                  Colors.transparent,
                  _bgEspresso,
                ],
              ),
            ),
          ),

          // Top Nav Bar: Back Button + Get Coins | Get Cash Toggle
          Positioned(
            top: topPad + 8,
            left: 12,
            right: 12,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.42),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xCC2A1205),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: _goldBright.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () => context.push(AppRoutes.inviteFriends),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6.5,
                              ),
                              child: Text(
                                'Get Coins',
                                style: TextStyle(
                                  color: Color(0xFFE7D3B0),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 6.5,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFEA85), Color(0xFFF5A623)],
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Get Cash',
                              style: TextStyle(
                                color: Color(0xFF3B1505),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 34),
              ],
            ),
          ),

          // Ornate Black & Gold Plaque: INVITE FRIEND EARN UP To 4000$ Monthly
          Positioned(
            top: topPad + 60,
            left: 18,
            right: 18,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xEB100A05),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _goldBright, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF5A623).withValues(alpha: 0.55),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'INVITE FRIEND EARN',
                    style: TextStyle(
                      color: Color(0xFFFFE57F),
                      fontSize: 17.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'UP\nTo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          height: 1.0,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        '4000\$',
                        style: TextStyle(
                          color: Color(0xFFFFB703),
                          fontSize: 34,
                          height: 1.0,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: _crimsonPill,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: _goldBright, width: 1),
                        ),
                        child: const Text(
                          'Monthly',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldenSectionPanel extends StatelessWidget {
  const _GoldenSectionPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _DailyTasksScreenState._goldPanelTop,
                _DailyTasksScreenState._goldPanelBottom,
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFF3B0), width: 1.4),
          ),
          child: child,
        ),
        Positioned(
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 6.5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF5C240A), Color(0xFF331104)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _DailyTasksScreenState._goldBright,
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFFFFF8DC),
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CountdownBox extends StatelessWidget {
  const _CountdownBox({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF9C541A),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CountdownColon extends StatelessWidget {
  const _CountdownColon();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 3),
      child: Text(
        ':',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _RewardSquareItem extends StatelessWidget {
  const _RewardSquareItem({required this.emoji, required this.label});

  final String emoji;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFB91C1C), Color(0xFF6B0F1A)],
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFFFE57F), width: 1.5),
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: const TextStyle(fontSize: 30)),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFFFF3D6),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _BrownStatTile extends StatelessWidget {
  const _BrownStatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final Widget icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _DailyTasksScreenState._brownCard,
            _DailyTasksScreenState._brownDark,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFFFF3D6),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFD6B484),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
