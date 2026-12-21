import 'package:material_ui/material_ui.dart';

import 'animated_ludo_dashboard_screen.dart';

/// Neon Royal Ludo Multiplayer Lobby Screen (বহুজন).
class LudoMultiplayerLobbyScreen extends StatefulWidget {
  const LudoMultiplayerLobbyScreen({
    super.key,
    this.initialCoins = 10000,
    this.initialBet = '100',
  });

  final int initialCoins;
  final String initialBet;

  @override
  State<LudoMultiplayerLobbyScreen> createState() =>
      _LudoMultiplayerLobbyScreenState();
}

class _LudoMultiplayerLobbyScreenState
    extends State<LudoMultiplayerLobbyScreen> {
  static const _popularRooms = [
    (
      name: 'Fun Ludo Room',
      code: '#Ludo78452',
      online: 892,
      players: '4 Players',
      avatar: 'assets/images/moments/moment_rafi.jpg',
    ),
    (
      name: 'Pro Ludo Club',
      code: '#Ludo91204',
      online: 657,
      players: '4 Players',
      avatar: 'assets/images/moments/moment_nadia.jpg',
    ),
    (
      name: 'Ludo King',
      code: '#Ludo44519',
      online: 720,
      players: '4 Players',
      avatar: 'assets/images/moments/moment_tanvir.jpg',
    ),
  ];

  int _selectedMode = 0; // 0: Quick Join, 1: Create Room, 2: Join with Code

  void _openDashboard({
    required String roomName,
    required String roomCode,
    required int playerCount,
    required String betAmount,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnimatedLudoDashboardScreen(
          roomName: roomName,
          roomCode: roomCode,
          playerCount: playerCount,
          betAmount: betAmount,
          initialCoins: widget.initialCoins,
        ),
      ),
    );
  }

  void _showJoinCodeDialog() {
    final ctrl = TextEditingController(text: 'Ludo78452');
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1245),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Join with Room Code',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter code (e.g. Ludo78452)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final code = ctrl.text.trim().isEmpty
                  ? '#Ludo78452'
                  : '#${ctrl.text.trim().replaceAll('#', '')}';
              Navigator.of(dialogCtx).pop();
              _openDashboard(
                roomName: 'Private Ludo Room',
                roomCode: code,
                playerCount: 4,
                betAmount: widget.initialBet,
              );
            },
            child: const Text('Join Now'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF220A6B),
              Color(0xFF130B44),
              Color(0xFF0B0726),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  // Top Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: Row(
                      children: [
                        _NeonBackButton(
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const Spacer(),
                        _CoinPill(coins: widget.initialCoins),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        // Crown + LUDO Multiplayer Hero
                        Column(
                          children: [
                            const Text('👑', style: TextStyle(fontSize: 34)),
                            ShaderMask(
                              shaderCallback: (r) => const LinearGradient(
                                colors: [Color(0xFFFFF176), Color(0xFFFF9800)],
                              ).createShader(r),
                              child: const Text(
                                'LUDO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            const Text(
                              'Multiplayer',
                              style: TextStyle(
                                color: Color(0xFFFFE082),
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Play with friends & players worldwide',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // 3 Mode Pills: Quick Join | Create Room | Join with Code
                        Row(
                          children: [
                            Expanded(
                              child: _ModeActionChip(
                                icon: Icons.bolt_rounded,
                                label: 'Quick Join',
                                selected: _selectedMode == 0,
                                onTap: () => setState(() => _selectedMode = 0),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ModeActionChip(
                                icon: Icons.add_rounded,
                                label: 'Create Room',
                                selected: _selectedMode == 1,
                                onTap: () {
                                  setState(() => _selectedMode = 1);
                                  _openDashboard(
                                    roomName: 'My Ludo Room',
                                    roomCode: '#Ludo88210',
                                    playerCount: 4,
                                    betAmount: widget.initialBet,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ModeActionChip(
                                icon: Icons.qr_code_rounded,
                                label: 'Join Code',
                                selected: _selectedMode == 2,
                                onTap: () {
                                  setState(() => _selectedMode = 2);
                                  _showJoinCodeDialog();
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Glowing Quick Join Room Hero Card
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF3E1C96), Color(0xFF1A2980)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFF00D4FF)
                                  .withValues(alpha: 0.65),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00D4FF)
                                    .withValues(alpha: 0.22),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const RadialGradient(
                                    colors: [
                                      Color(0xFF00D4FF),
                                      Color(0xFF4F46E5),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00D4FF)
                                          .withValues(alpha: 0.45),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.public_rounded,
                                  color: Colors.white,
                                  size: 46,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Quick Join Room',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Join a live 4-player room and start rolling instantly',
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.8),
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () => _openDashboard(
                                          roomName: 'Fun Ludo Room',
                                          roomCode: '#Ludo78452',
                                          playerCount: 4,
                                          betAmount: widget.initialBet,
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF7C4DFF),
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                        ),
                                        child: const Text(
                                          'Join Now →',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Popular Rooms Section
                        const Row(
                          children: [
                            Icon(
                              Icons.groups_rounded,
                              color: Color(0xFFFFD54F),
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Popular Rooms',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: _popularRooms.map((r) {
                            return Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1D1352),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFF7C4DFF)
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundImage: AssetImage(r.avatar),
                                        ),
                                        Text(
                                          '● ${r.online}',
                                          style: const TextStyle(
                                            color: Color(0xFF4ADE80),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      r.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      r.players,
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.65),
                                        fontSize: 10.5,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () => _openDashboard(
                                          roomName: r.name,
                                          roomCode: r.code,
                                          playerCount: 4,
                                          betAmount: widget.initialBet,
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF7C4DFF),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 6,
                                          ),
                                          minimumSize: Size.zero,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                        ),
                                        child: const Text(
                                          'Join',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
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
    );
  }
}

/// Neon Royal Ludo 1 vs 1 Lobby Screen.
class Ludo1v1LobbyScreen extends StatefulWidget {
  const Ludo1v1LobbyScreen({
    super.key,
    this.initialCoins = 10000,
    this.initialBet = '100',
  });

  final int initialCoins;
  final String initialBet;

  @override
  State<Ludo1v1LobbyScreen> createState() => _Ludo1v1LobbyScreenState();
}

class _Ludo1v1LobbyScreenState extends State<Ludo1v1LobbyScreen> {
  bool _vsFriend = false;
  String _timeLimit = '5 Min';
  late String _betAmount;

  @override
  void initState() {
    super.initState();
    _betAmount = widget.initialBet == 'Free' ? '100' : widget.initialBet;
  }

  void _start1v1() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnimatedLudoDashboardScreen(
          roomName: _vsFriend ? '1 vs 1 Friend Duel' : '1 vs 1 Quick Duel',
          roomCode: '#Duel${_vsFriend ? '99201' : '55412'}',
          playerCount: 2,
          betAmount: _betAmount,
          initialCoins: widget.initialCoins,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF280C78),
              Color(0xFF140B48),
              Color(0xFF0A0624),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: Row(
                      children: [
                        _NeonBackButton(
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const Spacer(),
                        _CoinPill(coins: widget.initialCoins),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        // Hero Title
                        Column(
                          children: [
                            const Text('👑', style: TextStyle(fontSize: 34)),
                            ShaderMask(
                              shaderCallback: (r) => const LinearGradient(
                                colors: [Color(0xFFFFF176), Color(0xFFFF9800)],
                              ).createShader(r),
                              child: const Text(
                                'LUDO\n1 vs 1',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                  height: 1.05,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Challenge Your Friend',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Select Opponent Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D1352),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFF00D4FF)
                                  .withValues(alpha: 0.55),
                              width: 1.4,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                '⚔️ Select Opponent',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _OpponentChoiceCard(
                                      icon: Icons.public_rounded,
                                      title: 'Random Player',
                                      subtitle: 'Play with random player',
                                      cta: '⚡ Find Match',
                                      selected: !_vsFriend,
                                      accent: const Color(0xFF00D4FF),
                                      onTap: () =>
                                          setState(() => _vsFriend = false),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _OpponentChoiceCard(
                                      icon: Icons.people_alt_rounded,
                                      title: 'Friend',
                                      subtitle: 'Play with your friend',
                                      cta: 'Invite Friend',
                                      selected: _vsFriend,
                                      accent: const Color(0xFF9333EA),
                                      onTap: () =>
                                          setState(() => _vsFriend = true),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Game Settings Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF191147),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.settings_rounded,
                                    color: Color(0xFF93C5FD),
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Game Settings',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _SettingDropdown(
                                      label: '⏱ Time',
                                      value: _timeLimit,
                                      items: const ['5 Min', '10 Min', '15 Min'],
                                      onChanged: (v) =>
                                          setState(() => _timeLimit = v),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _SettingDropdown(
                                      label: '🪙 Bet',
                                      value: _betAmount,
                                      items: const ['Free', '100', '500', '1000'],
                                      onChanged: (v) =>
                                          setState(() => _betAmount = v),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Glowing Gold Start Game CTA
                        GestureDetector(
                          onTap: _start1v1,
                          child: Container(
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
                              ),
                              borderRadius: BorderRadius.circular(99),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB300)
                                      .withValues(alpha: 0.45),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Start Game',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NeonBackButton extends StatelessWidget {
  const _NeonBackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF7C4DFF), Color(0xFF4F46E5)],
          ),
          border: Border.all(color: Colors.white30),
        ),
        child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
      ),
    );
  }
}

class _CoinPill extends StatelessWidget {
  const _CoinPill({required this.coins});
  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFFFFD54F).withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🪙', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            '$coins',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeActionChip extends StatelessWidget {
  const _ModeActionChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF2563EB)],
                )
              : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? const Color(0xFF00D4FF) : Colors.white24,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: selected ? const Color(0xFFFFD54F) : Colors.white70),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpponentChoiceCard extends StatelessWidget {
  const _OpponentChoiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String cta;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accent : Colors.white24,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: accent, size: 36),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 10.5,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                cta,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingDropdown extends StatelessWidget {
  const _SettingDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: const Color(0xFF1D1352),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}
