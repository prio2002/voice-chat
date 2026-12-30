import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/demo_showcase_config.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/domain/user_profile_model.dart';
import '../data/invite_friends_service.dart';

/// Fun Star "Invite Friends To Get Coins" screen matching the exact
/// Royal Crimson & Gold Treasure Chest reference design.
class InviteFriendsScreen extends ConsumerStatefulWidget {
  const InviteFriendsScreen({super.key});

  @override
  ConsumerState<InviteFriendsScreen> createState() =>
      _InviteFriendsScreenState();
}

class _InviteFriendsScreenState extends ConsumerState<InviteFriendsScreen> {
  static const Color _bgDark = Color(0xFF1A0A04);
  static const Color _panelBg = Color(0xFF311608);
  static const Color _cardInner = Color(0xFF47210D);
  static const Color _goldBright = Color(0xFFFFE066);
  static const Color _goldMid = Color(0xFFE5A835);
  static const Color _crimsonDeep = Color(0xFF7A0A12);
  static const Color _crimsonBright = Color(0xFFB91C1C);
  static const Color _creamText = Color(0xFFFFF3D6);
  static const Color _mutedGold = Color(0xFFD6B484);

  int _modeTab = 0; // 0 = Get Coins, 1 = Get Cash
  int _gainsTab = 0; // 0 = Invitation gains, 1 = Invited Level Rewards
  int _tickerIndex = 0;
  Timer? _tickerTimer;
  final TextEditingController _codeController = TextEditingController();

  static const List<String> _tickerMessages = [
    'Congratulations! Fikile Sibeko has won 1260160 coins',
    'Congratulations! Nadia Islam has won 840000 coins',
    'Congratulations! Rafi Ahmed has won 540000 coins',
    'Congratulations! Tanvir Hasan has won 920000 coins',
  ];

  @override
  void initState() {
    super.initState();
    _tickerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() {
        _tickerIndex = (_tickerIndex + 1) % _tickerMessages.length;
      });
    });
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _copyText(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied!'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openShareAndCodeSheet(
    InviteFriendsState inviteState,
    InviteFriendsNotifier notifier,
  ) {
    final shareText =
        '🎉 Join Fun Star with my invite code ${inviteState.inviteCode} and earn bonus coins!\n'
        'Link: ${inviteState.inviteLink}';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF281106),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 26,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _goldMid.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Invite Friends & Share Code',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _goldBright,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _cardInner,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _goldMid, width: 1.2),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'My Invite Code',
                            style: TextStyle(
                              color: _mutedGold,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            inviteState.inviteCode,
                            style: const TextStyle(
                              color: _goldBright,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        _copyText(inviteState.inviteCode, 'Invite code');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFE066), Color(0xFFF59E0B)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Copy',
                          style: TextStyle(
                            color: Color(0xFF281106),
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        _copyText(inviteState.inviteLink, 'Invite link');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _goldBright,
                        side: const BorderSide(color: _goldMid),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.link_rounded, size: 18),
                      label: const Text(
                        'Copy Link',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        _copyText(shareText, 'Share message');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text(
                        'Share Now',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Have a friend\'s invite code?',
                style: TextStyle(
                  color: _creamText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codeController,
                      style: const TextStyle(color: _creamText),
                      decoration: InputDecoration(
                        hintText: 'Enter code (e.g. FM123456)',
                        hintStyle: TextStyle(
                          color: _mutedGold.withValues(alpha: 0.65),
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: _cardInner,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: _goldMid),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: _goldMid.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final code = _codeController.text.trim();
                      if (code.isEmpty) return;
                      notifier.applyReferrerCode(code);
                      _codeController.clear();
                      Navigator.of(sheetCtx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Invite code applied! Bonus credited.'),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _goldBright,
                      foregroundColor: const Color(0xFF281106),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Claim',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showInfoDialog(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2B1307),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: _goldMid, width: 1.2),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: _goldBright,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          body,
          style: const TextStyle(
            color: _creamText,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'OK',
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
    final notifier = ref.read(inviteFriendsProvider(numericId).notifier);

    final isCashMode = _modeTab == 1;
    final displayInvites = inviteState.invitedFriends.isNotEmpty
        ? inviteState.invitedFriends.length
        : (kEnableShowcaseDemoData ? 3 : 0);
    final displayRewarded = inviteState.earnedDiamonds > 0
        ? inviteState.earnedDiamonds * 100
        : (kEnableShowcaseDemoData ? 540000 : 0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bgDark,
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 28,
          ),
          child: Column(
            children: [
              // 1. Royal Treasure Chest Hero Header
              _buildHeroHeader(context, isCashMode),

              // 2. Live Winner Ticker Pill
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6B0B11), Color(0xFF420609)],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _goldMid.withValues(alpha: 0.7),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.volume_up_rounded,
                        color: _goldBright,
                        size: 16,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: Text(
                            _tickerMessages[_tickerIndex],
                            key: ValueKey(_tickerIndex),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _creamText,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Ornate Section 1: Reward Rules
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _OrnateGoldPanel(
                  headerWidget: const _CrimsonScrollPlaque(
                    title: 'Reward Rules',
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _RuleRewardRow(
                        leftText: 'Invite 1 friend',
                        rewardPrefix: 'Get ',
                        rewardValue: isCashMode ? '\$2' : '300000',
                        showCoin: !isCashMode,
                        onTap: () =>
                            _openShareAndCodeSheet(inviteState, notifier),
                      ),
                      const SizedBox(height: 10),
                      _RuleRewardRow(
                        leftText: "Friend's\nrecharge≥\n600,000 coins",
                        rewardPrefix: 'Get ',
                        rewardValue: isCashMode ? '\$5' : '300000',
                        showCoin: !isCashMode,
                        onTap: () =>
                            _openShareAndCodeSheet(inviteState, notifier),
                      ),
                      const SizedBox(height: 10),
                      _RuleRewardRow(
                        leftText: 'Friends send\ngifts',
                        rewardPrefix: 'Get   ',
                        rewardValue: '5%',
                        showCoin: true,
                        onTap: () =>
                            _openShareAndCodeSheet(inviteState, notifier),
                      ),
                      const SizedBox(height: 18),

                      // Glossy 3D Orange-Gold CTA Button
                      GestureDetector(
                        onTap: () =>
                            _openShareAndCodeSheet(inviteState, notifier),
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFFFFB830),
                                Color(0xFFF97316),
                                Color(0xFFEA580C),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFFFFE599),
                              width: 1.6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFF97316)
                                    .withValues(alpha: 0.48),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('🧰', style: TextStyle(fontSize: 22)),
                              const SizedBox(width: 8),
                              Text(
                                isCashMode
                                    ? 'Invite friends to get cash'
                                    : 'Invite friends to get coins',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black38,
                                      blurRadius: 4,
                                      offset: Offset(0, 1),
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

              const SizedBox(height: 28),

              // 4. Ornate Section 2: Invitation gains | Invited Level Rewards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _OrnateGoldPanel(
                  headerWidget: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _BeveledRoyalTab(
                        title: 'Invitation gains',
                        active: _gainsTab == 0,
                        onTap: () => setState(() => _gainsTab = 0),
                      ),
                      const SizedBox(width: 10),
                      _BeveledRoyalTab(
                        title: 'Invited Level\nRewards',
                        active: _gainsTab == 1,
                        onTap: () => setState(() => _gainsTab = 1),
                      ),
                    ],
                  ),
                  child: _gainsTab == 0
                      ? _buildInvitationGainsBody(
                          isCashMode: isCashMode,
                          displayInvites: displayInvites,
                          displayRewarded: displayRewarded,
                        )
                      : _buildLevelRewardsBody(),
                ),
              ),

              const SizedBox(height: 28),

              // 5. Ornate Section 3: Invited Friend's Record
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _OrnateGoldPanel(
                  headerWidget: _CrimsonScrollPlaque(
                    title: "Invited Friend's Record",
                    showHelp: true,
                    onHelpTap: () => _showInfoDialog(
                      "Invited Friend's Record",
                      'Friends who register with your invite code or link appear here along with their recharge and gift reward contributions.',
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 18),
                      if (inviteState.invitedFriends.isEmpty) ...[
                        // Cute empty-box illustration matching reference
                        SizedBox(
                          height: 82,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                top: 6,
                                right: 98,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF1F5F9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Text(
                                      '• •',
                                      style: TextStyle(
                                        color: Color(0xFF1E293B),
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 12,
                                child: Container(
                                  width: 58,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE2E8F0),
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 6,
                                child: Container(
                                  width: 60,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF5EEAD4),
                                        Color(0xFF14B8A6),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF14B8A6)
                                            .withValues(alpha: 0.35),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.inventory_2_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "You haven't invited your friends yet. Go and invite them!",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _mutedGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ] else ...[
                        ...inviteState.invitedFriends.map(
                          (rec) => Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _cardInner,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _goldMid.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    rec.friendName,
                                    style: const TextStyle(
                                      color: _creamText,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '+${rec.rewardDiamonds * 100} 🪙',
                                  style: const TextStyle(
                                    color: _goldBright,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),

                      // 5-Column Record Table Header matching reference
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF3E1C0A),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _goldMid.withValues(alpha: 0.38),
                            width: 0.9,
                          ),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            children: [
                              _buildTableHeaderCell('NickName'),
                              _tableVertLine(),
                              _buildTableHeaderCell('ID'),
                              _tableVertLine(),
                              _buildTableHeaderCell('Recharge\n≥600,000'),
                              _tableVertLine(),
                              _buildTableHeaderCell('Send\nGifts'),
                              _tableVertLine(),
                              _buildTableHeaderCell('Total coins\nrewarded'),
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

  Widget _buildHeroHeader(BuildContext context, bool isCashMode) {
    final topPad = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 256 + topPad,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Treasure chest overflowing with gold coins artwork
          Image.asset(
            'assets/images/ui/invite_treasure_hero.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            errorBuilder: (_, _, _) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF5C0A0E), Color(0xFF1A0A04)],
                ),
              ),
            ),
          ),

          // Subtle top & bottom fade into the crimson-mahogany page
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.28, 0.80, 1.0],
                colors: [
                  Colors.black.withValues(alpha: 0.38),
                  Colors.transparent,
                  Colors.transparent,
                  _bgDark,
                ],
              ),
            ),
          ),

          // Top Nav Bar: Back Button + Get Coins / Get Cash Toggle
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
                      color: Colors.black.withValues(alpha: 0.38),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _goldMid.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: _creamText,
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
                          color: _goldMid.withValues(alpha: 0.65),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _HeroModePill(
                            label: 'Get Coins',
                            active: _modeTab == 0,
                            onTap: () => setState(() => _modeTab = 0),
                          ),
                          _HeroModePill(
                            label: 'Get Cash',
                            active: _modeTab == 1,
                            onTap: () => setState(() => _modeTab = 1),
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

          // Ornate Crimson-Gold Title Plaque: "Invite Friends To Get Coins"
          Positioned(
            top: topPad + 54,
            left: 26,
            right: 26,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF991B1B), Color(0xFF5C070C)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _goldBright, width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: _goldMid.withValues(alpha: 0.45),
                    blurRadius: 16,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.55),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                isCashMode
                    ? 'Invite Friends\nTo Get Cash'
                    : 'Invite Friends\nTo Get Coins',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _goldBright,
                  fontSize: 22,
                  height: 1.12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.3,
                  shadows: [
                    Shadow(
                      color: Color(0xFF3B0707),
                      blurRadius: 6,
                      offset: Offset(0, 2),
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

  Widget _buildInvitationGainsBody({
    required bool isCashMode,
    required int displayInvites,
    required int displayRewarded,
  }) {
    return Column(
      children: [
        const SizedBox(height: 18),
        // Withdraw Sub-panel
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(
            color: const Color(0xFF421E0C),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 0.8,
                    color: _goldMid.withValues(alpha: 0.5),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      isCashMode
                          ? '• Cash to withdraw •'
                          : '• Coins to withdraw •',
                      style: const TextStyle(
                        color: _mutedGold,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 0.8,
                    color: _goldMid.withValues(alpha: 0.5),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _GoldCoinBadge(size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    '0',
                    style: TextStyle(
                      color: _goldBright,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => _showInfoDialog(
                      'Coins to withdraw',
                      'Coins earned from invited friends can be withdrawn directly into your Fun Star Wallet balance.',
                    ),
                    child: Icon(
                      Icons.help_outline_rounded,
                      color: _mutedGold.withValues(alpha: 0.85),
                      size: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Metallic 3D Silver Pill Button ("Withdraw") matching reference
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Invite friends first to earn withdrawable coins!',
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 170,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFF1F5F9),
                        Color(0xFFCBD5E1),
                        Color(0xFF94A3B8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Withdraw',
                    style: TextStyle(
                      color: Color(0xFF334155),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Two Ornate Golden-Framed Stat Boxes
        Row(
          children: [
            Expanded(
              child: _GoldFramedStatBox(
                iconWidget: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    shape: BoxShape.circle,
                    border: Border.all(color: _goldBright, width: 1.6),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Color(0xFF1E3A8A),
                    size: 28,
                  ),
                ),
                value: '$displayInvites',
                label: 'Number of invitations',
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _GoldFramedStatBox(
                iconWidget: const _GoldCoinBadge(size: 44),
                value: '$displayRewarded',
                label: isCashMode
                    ? 'Total cash rewarded'
                    : 'Total coins rewarded',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLevelRewardsBody() {
    const tiers = [
      ('Invite 1 Friend', '300,000 Coins'),
      ('Invite 3 Friends', '900,000 Coins'),
      ('Invite 5 Friends', '1,800,000 Coins'),
      ('Invite 10 Friends', '4,500,000 Coins'),
    ];
    return Column(
      children: [
        const SizedBox(height: 16),
        ...tiers.map(
          (row) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _cardInner,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _goldMid.withValues(alpha: 0.55)),
            ),
            child: Row(
              children: [
                const _GoldCoinBadge(size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    row.$1,
                    style: const TextStyle(
                      color: _creamText,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  row.$2,
                  style: const TextStyle(
                    color: _goldBright,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeaderCell(String text) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _mutedGold,
            fontSize: 10,
            height: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _tableVertLine() {
    return Container(width: 0.7, color: _goldMid.withValues(alpha: 0.26));
  }
}

class _HeroModePill extends StatelessWidget {
  const _HeroModePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFEA85), Color(0xFFF5A623)],
                )
              : null,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF3B1505) : const Color(0xFFE7D3B0),
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _OrnateGoldPanel extends StatelessWidget {
  const _OrnateGoldPanel({required this.headerWidget, required this.child});

  final Widget headerWidget;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 18),
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
          decoration: BoxDecoration(
            color: _InviteFriendsScreenState._panelBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5B54D), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                blurRadius: 16,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
        Positioned(top: 0, child: headerWidget),
      ],
    );
  }
}

class _CrimsonScrollPlaque extends StatelessWidget {
  const _CrimsonScrollPlaque({
    required this.title,
    this.showHelp = false,
    this.onHelpTap,
  });

  final String title;
  final bool showHelp;
  final VoidCallback? onHelpTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 7),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _InviteFriendsScreenState._crimsonBright,
            _InviteFriendsScreenState._crimsonDeep,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFE066), width: 2.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFF8DC),
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
            ),
          ),
          if (showHelp) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onHelpTap,
              child: const Icon(
                Icons.help_outline_rounded,
                color: Color(0xFFFFE066),
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BeveledRoyalTab extends StatelessWidget {
  const _BeveledRoyalTab({
    required this.title,
    required this.active,
    required this.onTap,
  });

  final String title;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 132, minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFB91C1C), Color(0xFF7F1D1D)],
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF5C4B42), Color(0xFF3E312A)],
                ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? const Color(0xFFFFE066) : const Color(0xFF9E8A78),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? const Color(0xFFFFF8DC) : const Color(0xFFD6C3A5),
            fontSize: 12.5,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _RuleRewardRow extends StatelessWidget {
  const _RuleRewardRow({
    required this.leftText,
    required this.rewardPrefix,
    required this.rewardValue,
    required this.showCoin,
    required this.onTap,
  });

  final String leftText;
  final String rewardPrefix;
  final String rewardValue;
  final bool showCoin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5E2F14), Color(0xFF3D1C0B)],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD9A441), width: 1.2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                leftText,
                style: const TextStyle(
                  color: Color(0xFFFFF3D6),
                  fontSize: 13.5,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              rewardPrefix,
              style: const TextStyle(
                color: Color(0xFFFFF3D6),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              rewardValue,
              style: const TextStyle(
                color: Color(0xFFFFE066),
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (showCoin) ...[
              const SizedBox(width: 5),
              const _GoldCoinBadge(size: 18),
            ],
            const SizedBox(width: 10),
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFFFE066), Color(0xFFD99B26)],
                ),
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF3B1505),
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldFramedStatBox extends StatelessWidget {
  const _GoldFramedStatBox({
    required this.iconWidget,
    required this.value,
    required this.label,
  });

  final Widget iconWidget;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF47210D), Color(0xFF2B1206)],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF5C84C), width: 1.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          iconWidget,
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFFFE066),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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

class _GoldCoinBadge extends StatelessWidget {
  const _GoldCoinBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF399), Color(0xFFF59E0B)],
        ),
        border: Border.all(color: const Color(0xFFFFE57F), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
            blurRadius: 6,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '\$',
        style: TextStyle(
          color: const Color(0xFF78350F),
          fontSize: size * 0.56,
          fontWeight: FontWeight.w900,
          height: 1.0,
        ),
      ),
    );
  }
}
