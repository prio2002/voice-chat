import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../home/presentation/home_screen.dart';
import 'playable_ludo_sheet.dart';

/// Original MyVoice 3D-Illustrated Games & Ludo Lobby (লুডু / খেলা).
/// Features custom 3D artwork, interactive entry fee selector, playable Ludo
/// (1 vs 1 & 4-Player), playable Lucky Spin & Tic-Tac-Toe, and live 17-language support.
class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key});

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen> {
  static const List<int> _entryFeeOptions = [0, 500, 2000, 10000];

  int _selectedSubTab = 0; // 0 = Ludo, 1 = Games Arcade
  int _coins = 1000;
  int _entryFeeIndex = 0;
  bool _dailyTaskClaimed = false;

  int get _currentFee => _entryFeeOptions[_entryFeeIndex];
  String get _currentFeeLabel => _currentFee == 0 ? 'Free' : '$_currentFee';

  void _cycleEntryFee() {
    setState(() {
      _entryFeeIndex = (_entryFeeIndex + 1) % _entryFeeOptions.length;
    });
  }

  void _launchPlayableLudo({
    required String title,
    required int playerCount,
  }) {
    if (_currentFee > _coins) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Need $_currentFee coins (you have $_coins).'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    if (_currentFee > 0) {
      setState(() => _coins -= _currentFee);
    }
    showDialog<void>(
      context: context,
      builder: (_) => PlayableLudoDialog(
        modeTitle: title,
        playerCount: playerCount,
        entryFee: _currentFee,
        onWinCoins: (reward) {
          if (mounted) {
            setState(() => _coins += reward);
          }
        },
      ),
    );
  }

  void _openDailyTasksSheet(AppStrings strings) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.t('daily_tasks'),
                style: const TextStyle(
                  color: Color(0xFF18113A),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF3CD),
                  child: Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFFF9800),
                  ),
                ),
                title: const Text(
                  'Daily Login Bonus (+500 Coins)',
                  style: TextStyle(
                    color: Color(0xFF1E2230),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                trailing: FilledButton(
                  onPressed: _dailyTaskClaimed
                      ? null
                      : () {
                          setState(() {
                            _coins += 500;
                            _dailyTaskClaimed = true;
                          });
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('+500 Coins claimed!'),
                            ),
                          );
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9800),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(_dailyTaskClaimed ? 'Claimed' : 'Claim'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _spinLuckyWheel() {
    const prizes = [50, 100, 200, 350, 500, 1000];
    final won = prizes[Random().nextInt(prizes.length)];
    setState(() => _coins += won);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎡 Lucky Wheel: You won +$won Coins!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openTicTacToeDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => _MiniTicTacToeDialog(
        onWin: () {
          setState(() => _coins += 150);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🏆 Tic-Tac-Toe Win! +150 Coins!')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFEEF1FA),
      body: Stack(
        children: [
          // Subtle Diamond-Lattice Game Arena Backdrop
          const Positioned.fill(
            child: CustomPaint(painter: _ArenaPatternPainter()),
          ),

          // Main Scrollable Content
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: CustomScrollView(
                slivers: [
                  // 1. Aurora Indigo-Cyan Header with Ludo / Games Tabs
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
                            Color(0xFF18113A),
                            Color(0xFF3E1E94),
                            Color(0xFF0E7490),
                          ],
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _HeaderSubTab(
                            label: strings.t('ludo'),
                            selected: _selectedSubTab == 0,
                            onTap: () => setState(() => _selectedSubTab = 0),
                          ),
                          const SizedBox(width: 32),
                          _HeaderSubTab(
                            label: strings.t('games'),
                            selected: _selectedSubTab == 1,
                            onTap: () => setState(() => _selectedSubTab = 1),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Top Coin Pill + Store & Tasks Action Badges
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => context.push(AppRoutes.wallet),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF18113A)
                                        .withValues(alpha: 0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFFFFD54F),
                                          Color(0xFFFF8F00),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.workspace_premium_rounded,
                                      color: Colors.white,
                                      size: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$_coins',
                                    style: const TextStyle(
                                      color: Color(0xFF18113A),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.add_circle_rounded,
                                    color: Color(0xFFFFB300),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          _MiniActionIcon(
                            icon: Icons.storefront_rounded,
                            label: strings.t('store'),
                            colors: const [
                              Color(0xFFFF7043),
                              Color(0xFFE64A19),
                            ],
                            onTap: () => context.push(AppRoutes.store),
                          ),
                          const SizedBox(width: 14),
                          _MiniActionIcon(
                            icon: Icons.checklist_rtl_rounded,
                            label: strings.t('tasks'),
                            colors: const [
                              Color(0xFFFFB300),
                              Color(0xFFEF6C00),
                            ],
                            onTap: () => _openDailyTasksSheet(strings),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 3. Active Sub-Tab Body
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 150),
                    sliver: SliverToBoxAdapter(
                      child: _selectedSubTab == 0
                          ? _buildLudoLobby(strings)
                          : _buildGamesArcade(strings),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Right-Docked Floating Quick Pills (On Live + Create Game Room)
          Positioned(
            right: 0,
            bottom: 92,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Live Voice Room Shortcut Pill
                InkWell(
                  onTap: () => context.push(
                    '/room/${fiveUserTestRoom.id}',
                    extra: fiveUserTestRoom,
                  ),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(999),
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
                    decoration: BoxDecoration(
                      color: const Color(0xEE18113A),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(999),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 15,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.mic_rounded,
                            color: Color(0xFF3E1E94),
                            size: 18,
                          ),
                        ),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '5 Voice Live',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'On Live',
                              style: TextStyle(
                                color: Color(0xFFFFB74D),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Create Game Room Golden Pill
                InkWell(
                  onTap: () => _launchPlayableLudo(
                    title: strings.t('create_game_room'),
                    playerCount: 4,
                  ),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(999),
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(999),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF9800).withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.sports_esports_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          strings.t('create_game_room'),
                          style: const TextStyle(
                            color: Color(0xFFE65100),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLudoLobby(AppStrings strings) {
    return Column(
      children: [
        // Studio 3D LUDO Hero Emblem
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset(
            'assets/images/games/ludo_hero.jpg',
            height: 196,
            width: double.infinity,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 14),

        // Interactive Entry Fee Selector Row (প্রবেশ ফি [ 🪙 Free ▾ ])
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              strings.t('entry_fee'),
              style: const TextStyle(
                color: Color(0xFF18113A),
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 14),
            InkWell(
              onTap: _cycleEntryFee,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFDCE1F5),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF18113A).withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _currentFeeLabel,
                      style: const TextStyle(
                        color: Color(0xFF18113A),
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.swap_vert_rounded,
                      color: Color(0xFF7B8196),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 2 Illustrated 3D Game Mode Cards: Multiplayer (বহুজন) & 1 vs 1
        Row(
          children: [
            Expanded(
              child: _IllustratedModeCard(
                assetPath: 'assets/images/games/ludo_multiplayer.jpg',
                title: strings.t('multiplayer'),
                onTap: () => _launchPlayableLudo(
                  title: '${strings.t('multiplayer')} ${strings.t('ludo')}',
                  playerCount: 4,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _IllustratedModeCard(
                assetPath: 'assets/images/games/ludo_1v1.jpg',
                title: '1 vs 1',
                onTap: () => _launchPlayableLudo(
                  title: '1 vs 1 ${strings.t('ludo')}',
                  playerCount: 2,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGamesArcade(AppStrings strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        _ArcadeGameBanner(
          title: 'Lucky Coin Wheel',
          subtitle: 'Tap to spin & win 50 – 1,000 free Coins instantly!',
          icon: Icons.autorenew_rounded,
          colors: const [Color(0xFF7C4DFF), Color(0xFF00B8D9)],
          ctaLabel: 'Spin Now',
          onTap: _spinLuckyWheel,
        ),
        const SizedBox(height: 14),
        _ArcadeGameBanner(
          title: 'Tic-Tac-Toe Arena',
          subtitle: 'Play quick X vs O match against MyVoice AI (+150 Coins)',
          icon: Icons.grid_3x3_rounded,
          colors: const [Color(0xFFEC4899), Color(0xFF8B5CF6)],
          ctaLabel: 'Play',
          onTap: _openTicTacToeDialog,
        ),
        const SizedBox(height: 14),
        _ArcadeGameBanner(
          title: 'Ludo Party 4P',
          subtitle: 'Classic 4-Player Ludo board with live voice room',
          icon: Icons.casino_rounded,
          colors: const [Color(0xFFFF9800), Color(0xFFE65100)],
          ctaLabel: strings.t('join'),
          onTap: () => _launchPlayableLudo(
            title: '${strings.t('multiplayer')} ${strings.t('ludo')}',
            playerCount: 4,
          ),
        ),
      ],
    );
  }
}

class _IllustratedModeCard extends StatelessWidget {
  const _IllustratedModeCard({
    required this.assetPath,
    required this.title,
    required this.onTap,
  });

  final String assetPath;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 148,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3E1E94).withValues(alpha: 0.24),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(assetPath, fit: BoxFit.cover),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF120C2E).withValues(alpha: 0.72),
                      ],
                      stops: const [0.55, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 6,
                        offset: Offset(0, 2),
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

class _ArcadeGameBanner extends StatelessWidget {
  const _ArcadeGameBanner({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.ctaLabel,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                ctaLabel,
                style: TextStyle(
                  color: colors.first,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSubTab extends StatelessWidget {
  const _HeaderSubTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.68),
              fontSize: selected ? 19 : 16,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          if (selected)
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 20,
              height: 3,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniActionIcon extends StatelessWidget {
  const _MiniActionIcon({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFD54F), width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: colors.last.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 21),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF18113A),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArenaPatternPainter extends CustomPainter {
  const _ArenaPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF7C4DFF).withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const spacing = 42.0;
    for (double y = 0; y < size.height + spacing; y += spacing) {
      for (double x = 0; x < size.width + spacing; x += spacing) {
        final cx = x + ((y ~/ spacing).isOdd ? spacing / 2 : 0);
        final path = Path()
          ..moveTo(cx, y - 9)
          ..lineTo(cx + 9, y)
          ..lineTo(cx, y + 9)
          ..lineTo(cx - 9, y)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniTicTacToeDialog extends StatefulWidget {
  const _MiniTicTacToeDialog({required this.onWin});

  final VoidCallback onWin;

  @override
  State<_MiniTicTacToeDialog> createState() => _MiniTicTacToeDialogState();
}

class _MiniTicTacToeDialogState extends State<_MiniTicTacToeDialog> {
  final List<String> _board = List.filled(9, '');
  String? _result;

  static const _wins = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  String? _checkWinner() {
    for (final line in _wins) {
      final a = _board[line[0]];
      if (a.isNotEmpty && a == _board[line[1]] && a == _board[line[2]]) {
        return a;
      }
    }
    if (!_board.contains('')) return 'Draw';
    return null;
  }

  void _tapCell(int index) {
    if (_board[index].isNotEmpty || _result != null) return;
    setState(() {
      _board[index] = 'X';
      final w = _checkWinner();
      if (w == 'X') {
        _result = 'You Win!';
        widget.onWin();
        return;
      } else if (w == 'Draw') {
        _result = 'Draw!';
        return;
      }

      // Simple AI move
      final empty = <int>[];
      for (var i = 0; i < 9; i++) {
        if (_board[i].isEmpty) empty.add(i);
      }
      if (empty.isNotEmpty) {
        _board[empty[Random().nextInt(empty.length)]] = 'O';
        final aiW = _checkWinner();
        if (aiW == 'O') {
          _result = 'AI Wins!';
        } else if (aiW == 'Draw') {
          _result = 'Draw!';
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF14112B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tic-Tac-Toe (You = X)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 240,
              height: 240,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 9,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  final v = _board[index];
                  return InkWell(
                    onTap: () => _tapCell(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF231D4B),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        v,
                        style: TextStyle(
                          color: v == 'X'
                              ? const Color(0xFF00E5FF)
                              : const Color(0xFFFF4D8D),
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 12),
              Text(
                _result!,
                style: const TextStyle(
                  color: Color(0xFFFFD54F),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
