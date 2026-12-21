import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen Unique Neon Multiplayer Ludo Dashboard with smoothly animated
/// tokens (all 16 pieces), animated 3D rolling dice, room info, ready players,
/// live room chat, and playable 4-player / 1v1 AI Ludo rules.
class AnimatedLudoDashboardScreen extends StatefulWidget {
  const AnimatedLudoDashboardScreen({
    super.key,
    required this.roomName,
    required this.roomCode,
    required this.playerCount,
    required this.betAmount,
    this.initialCoins = 10000,
  });

  final String roomName;
  final String roomCode;
  final int playerCount; // 2 or 4
  final String betAmount;
  final int initialCoins;

  @override
  State<AnimatedLudoDashboardScreen> createState() =>
      _AnimatedLudoDashboardScreenState();
}

class _LudoPlayerInfo {
  const _LudoPlayerInfo({
    required this.id,
    required this.name,
    required this.color,
    required this.avatar,
    required this.isHost,
    required this.isHuman,
    required this.startTrackIndex,
  });

  final int id; // 0: Green (TL), 1: Yellow (TR), 2: Blue (BR), 3: Red (BL)
  final String name;
  final Color color;
  final String avatar;
  final bool isHost;
  final bool isHuman;
  final int startTrackIndex;
}

class _LudoChatMessage {
  const _LudoChatMessage(this.sender, this.text, this.time);
  final String sender;
  final String text;
  final String time;
}

class _AnimatedLudoDashboardScreenState
    extends State<AnimatedLudoDashboardScreen>
    with SingleTickerProviderStateMixin {
  static const List<(int, int)> _outerTrack = [
    // Green start (0) -> top-left going right then up
    (1, 6), (2, 6), (3, 6), (4, 6), (5, 6),
    (6, 5), (6, 4), (6, 3), (6, 2), (6, 1), (6, 0),
    (7, 0), (8, 0),
    // Yellow start (13) -> going down then right
    (8, 1), (8, 2), (8, 3), (8, 4), (8, 5),
    (9, 6), (10, 6), (11, 6), (12, 6), (13, 6), (14, 6),
    (14, 7), (14, 8),
    // Blue start (26) -> going left then down
    (13, 8), (12, 8), (11, 8), (10, 8), (9, 8),
    (8, 9), (8, 10), (8, 11), (8, 12), (8, 13), (8, 14),
    (7, 14), (6, 14),
    // Red start (39) -> going up then left
    (6, 13), (6, 12), (6, 11), (6, 10), (6, 9),
    (5, 8), (4, 8), (3, 8), (2, 8), (1, 8), (0, 8),
    (0, 7), (0, 6),
  ];

  static const Set<int> _safeTrackIndices = {0, 8, 13, 21, 26, 34, 39, 47};

  static const Map<int, List<(double, double)>> _baseCoords = {
    0: [(1.6, 1.6), (3.4, 1.6), (1.6, 3.4), (3.4, 3.4)], // Green TL
    1: [(10.6, 1.6), (12.4, 1.6), (10.6, 3.4), (12.4, 3.4)], // Yellow TR
    2: [(10.6, 10.6), (12.4, 10.6), (10.6, 12.4), (12.4, 12.4)], // Blue BR
    3: [(1.6, 10.6), (3.4, 10.6), (1.6, 12.4), (3.4, 12.4)], // Red BL
  };

  static const Map<int, List<(int, int)>> _homeStretch = {
    0: [(1, 7), (2, 7), (3, 7), (4, 7), (5, 7), (6, 7)], // Green -> center
    1: [(7, 1), (7, 2), (7, 3), (7, 4), (7, 5), (7, 6)], // Yellow -> center
    2: [(13, 7), (12, 7), (11, 7), (10, 7), (9, 7), (8, 7)], // Blue -> center
    3: [(7, 13), (7, 12), (7, 11), (7, 10), (7, 9), (7, 8)], // Red -> center
  };

  final _rng = Random();
  final _chatCtrl = TextEditingController();
  late final AnimationController _pulseCtrl;

  late final List<_LudoPlayerInfo> _players;
  // Progress per player -> 4 tokens: -1 = base, 0..50 = outer track, 51..56 = home stretch (56 = finished)
  late final Map<int, List<int>> _tokens;

  bool _gameStarted = false;
  bool _roomLocked = false;
  bool _isRolling = false;
  bool _isMoving = false;
  int _activePlayerIdx = 0; // index into _players
  int _diceValue = 6;
  bool _awaitingTokenPick = false;
  String _statusBanner = 'All Players Ready — Tap Start Game!';
  int? _winnerPlayerId;

  final List<_LudoChatMessage> _chatMessages = [
    const _LudoChatMessage('Riya_Khan', 'Good Luck! 🎉', '10:24 PM'),
    const _LudoChatMessage('Gaming_Boy', "Let's Play!", '10:24 PM'),
    const _LudoChatMessage('Mim_Queen', 'Ready 👍', '10:25 PM'),
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    const all4 = [
      _LudoPlayerInfo(
        id: 0,
        name: 'Riya_Khan',
        color: Color(0xFF22C55E),
        avatar: 'assets/images/moments/moment_nadia.jpg',
        isHost: true,
        isHuman: true,
        startTrackIndex: 0,
      ),
      _LudoPlayerInfo(
        id: 1,
        name: 'Mim_Queen',
        color: Color(0xFFFACC15),
        avatar: 'assets/images/moments/moment_sadia.jpg',
        isHost: false,
        isHuman: false,
        startTrackIndex: 13,
      ),
      _LudoPlayerInfo(
        id: 2,
        name: 'Gaming_Boy',
        color: Color(0xFF3B82F6),
        avatar: 'assets/images/moments/moment_rafi.jpg',
        isHost: false,
        isHuman: false,
        startTrackIndex: 26,
      ),
      _LudoPlayerInfo(
        id: 3,
        name: 'Sweet_Dream',
        color: Color(0xFFEF4444),
        avatar: 'assets/images/moments/moment_tanvir.jpg',
        isHost: false,
        isHuman: false,
        startTrackIndex: 39,
      ),
    ];

    _players = widget.playerCount == 2 ? [all4[0], all4[2]] : all4;
    _tokens = {
      for (final p in _players) p.id: [-1, -1, -1, -1],
    };
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  _LudoPlayerInfo get _currentPlayer => _players[_activePlayerIdx];

  bool _canMoveToken(int playerId, int tokenIdx, int dice) {
    final pos = _tokens[playerId]![tokenIdx];
    if (pos == 56) return false;
    if (pos == -1) return dice == 6;
    return pos + dice <= 56;
  }

  List<int> _movableTokens(int playerId, int dice) {
    return [
      for (var i = 0; i < 4; i++)
        if (_canMoveToken(playerId, i, dice)) i,
    ];
  }

  void _startGame() {
    setState(() {
      _gameStarted = true;
      _winnerPlayerId = null;
      _activePlayerIdx = 0;
      _awaitingTokenPick = false;
      for (final p in _players) {
        _tokens[p.id] = [-1, -1, -1, -1];
      }
      _statusBanner = "${_currentPlayer.name}'s turn — Tap Roll Dice!";
    });
  }

  Future<void> _rollDice() async {
    if (!_gameStarted || _isRolling || _isMoving || _awaitingTokenPick || _winnerPlayerId != null) {
      return;
    }
    setState(() => _isRolling = true);

    // Animated dice tumble
    for (var i = 0; i < 7; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 65));
      if (!mounted) return;
      setState(() => _diceValue = _rng.nextInt(6) + 1);
    }

    final rolled = _rng.nextInt(6) + 1;
    if (!mounted) return;
    setState(() {
      _diceValue = rolled;
      _isRolling = false;
    });

    final player = _currentPlayer;
    final movable = _movableTokens(player.id, rolled);

    if (movable.isEmpty) {
      setState(() {
        _statusBanner = '${player.name} rolled $rolled — No moves!';
      });
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) _advanceTurn();
      return;
    }

    if (player.isHuman) {
      if (movable.length == 1) {
        await _animateMoveToken(player, movable.first, rolled);
      } else {
        setState(() {
          _awaitingTokenPick = true;
          _statusBanner = 'You rolled $rolled! Tap a glowing piece to move.';
        });
      }
    } else {
      // Bot chooses best token (prefer exiting base on 6, or furthest token)
      int pick = movable.first;
      for (final idx in movable) {
        if (_tokens[player.id]![idx] == -1 && rolled == 6) {
          pick = idx;
          break;
        }
        if (_tokens[player.id]![idx] > _tokens[player.id]![pick]) {
          pick = idx;
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (mounted) await _animateMoveToken(player, pick, rolled);
    }
  }

  Future<void> _animateMoveToken(
    _LudoPlayerInfo player,
    int tokenIdx,
    int dice,
  ) async {
    setState(() {
      _awaitingTokenPick = false;
      _isMoving = true;
      _statusBanner = '${player.name} moving piece...';
    });

    final current = _tokens[player.id]![tokenIdx];
    if (current == -1) {
      // Hop out of base to start square
      setState(() => _tokens[player.id]![tokenIdx] = 0);
      await Future<void>.delayed(const Duration(milliseconds: 280));
    } else {
      // Step-by-step animated hop!
      for (var step = 1; step <= dice; step++) {
        await Future<void>.delayed(const Duration(milliseconds: 170));
        if (!mounted) return;
        setState(() => _tokens[player.id]![tokenIdx] = current + step);
      }
    }

    if (!mounted) return;
    final landed = _tokens[player.id]![tokenIdx];

    // Check capture on outer track (0..50)
    bool captured = false;
    if (landed >= 0 && landed <= 50) {
      final globalSq = (player.startTrackIndex + landed) % 52;
      if (!_safeTrackIndices.contains(globalSq)) {
        for (final other in _players) {
          if (other.id == player.id) continue;
          for (var i = 0; i < 4; i++) {
            final otherPos = _tokens[other.id]![i];
            if (otherPos >= 0 && otherPos <= 50) {
              final otherSq = (other.startTrackIndex + otherPos) % 52;
              if (otherSq == globalSq) {
                setState(() => _tokens[other.id]![i] = -1);
                captured = true;
              }
            }
          }
        }
      }
    }

    // Check win (all 4 tokens at 56)
    final won = _tokens[player.id]!.every((p) => p == 56);
    setState(() => _isMoving = false);

    if (won) {
      setState(() {
        _winnerPlayerId = player.id;
        _statusBanner = '🏆 ${player.name} wins the Ludo match!';
      });
      return;
    }

    if (dice == 6 || captured || landed == 56) {
      setState(() {
        _statusBanner = captured
            ? '💥 ${player.name} captured a piece! Bonus roll!'
            : '🎉 ${player.name} gets a bonus roll!';
      });
      if (!player.isHuman) {
        await Future<void>.delayed(const Duration(milliseconds: 650));
        if (mounted) _rollDice();
      }
    } else {
      _advanceTurn();
    }
  }

  void _advanceTurn() {
    setState(() {
      _activePlayerIdx = (_activePlayerIdx + 1) % _players.length;
      _statusBanner = _currentPlayer.isHuman
          ? "Your turn (${_currentPlayer.name}) — Tap Roll Dice!"
          : "${_currentPlayer.name} is rolling...";
    });
    if (!_currentPlayer.isHuman) {
      Future<void>.delayed(const Duration(milliseconds: 650), () {
        if (mounted && _gameStarted && _winnerPlayerId == null) {
          _rollDice();
        }
      });
    }
  }

  (double, double) _tokenGridPosition(_LudoPlayerInfo player, int tokenIdx) {
    final pos = _tokens[player.id]![tokenIdx];
    if (pos == -1) return _baseCoords[player.id]![tokenIdx];
    if (pos <= 50) {
      final idx = (player.startTrackIndex + pos) % 52;
      final (gx, gy) = _outerTrack[idx];
      return (gx.toDouble(), gy.toDouble());
    }
    final stretchIdx = (pos - 51).clamp(0, 5);
    final (gx, gy) = _homeStretch[player.id]![stretchIdx];
    return (gx.toDouble(), gy.toDouble());
  }

  void _sendChat() {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _chatMessages.add(_LudoChatMessage('You', text, 'Now'));
    });
    _chatCtrl.clear();
  }

  void _openChatSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF170F42),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 14,
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
        ),
        child: SizedBox(
          height: 320,
          child: _buildChatPanel(),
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
              Color(0xFF230A6E),
              Color(0xFF120A42),
              Color(0xFF0A0624),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar: Back + Crown Ludo + Coins + Diamonds
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('👑', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.roomName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${widget.roomCode} • Bet ${widget.betAmount}',
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _MiniCurrencyBadge(emoji: '🪙', value: '${widget.initialCoins}'),
                    const SizedBox(width: 6),
                    const _MiniCurrencyBadge(emoji: '💎', value: '250'),
                  ],
                ),
              ),

              // Players Ready Strip (compact 4-player neon cards)
              SizedBox(
                height: 54,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: _players.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final p = _players[idx];
                    final active = _gameStarted && idx == _activePlayerIdx;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? p.color.withValues(alpha: 0.25)
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: active ? p.color : Colors.white24,
                          width: active ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: p.color,
                            backgroundImage: AssetImage(p.avatar),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                active ? '🎲 Rolling' : '✓ Ready',
                                style: TextStyle(
                                  color: active
                                      ? const Color(0xFFFFD54F)
                                      : const Color(0xFF4ADE80),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),

              // Status Banner
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  _statusBanner,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Main Animated Ludo Board + Neon Pedestal Dice
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 380),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: _buildAnimatedBoard(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Animated 3D Dice on Glowing Neon Ring Pedestal
                        GestureDetector(
                          onTap: _gameStarted ? _rollDice : _startGame,
                          child: Column(
                            children: [
                              AnimatedRotation(
                                turns: _isRolling ? 1.5 : 0,
                                duration: const Duration(milliseconds: 380),
                                child: AnimatedScale(
                                  scale: _isRolling ? 1.18 : 1.0,
                                  duration: const Duration(milliseconds: 180),
                                  child: _DiceFaceWidget(value: _diceValue),
                                ),
                              ),
                              Container(
                                width: 90,
                                height: 12,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(99),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00D4FF),
                                      Color(0xFF7C4DFF),
                                      Color(0xFFFF4D8D),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF7C4DFF)
                                          .withValues(alpha: 0.65),
                                      blurRadius: 14,
                                    ),
                                  ],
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

              // Bottom Action Bar: Room Info, Share, Lock, Start/Roll, Chat
              Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  border: const Border(top: BorderSide(color: Colors.white12)),
                ),
                child: Row(
                  children: [
                    _BottomToolBtn(
                      icon: Icons.share_rounded,
                      label: 'Share',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: widget.roomCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Room ${widget.roomCode} copied!'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    _BottomToolBtn(
                      icon: _roomLocked
                          ? Icons.lock_rounded
                          : Icons.lock_open_rounded,
                      label: _roomLocked ? 'Locked' : 'Public',
                      onTap: () => setState(() => _roomLocked = !_roomLocked),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: _gameStarted ? _rollDice : _startGame,
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _gameStarted
                                  ? const [Color(0xFF7C4DFF), Color(0xFF00D4FF)]
                                  : const [Color(0xFF22C55E), Color(0xFF16A34A)],
                            ),
                            borderRadius: BorderRadius.circular(99),
                            boxShadow: [
                              BoxShadow(
                                color: (_gameStarted
                                        ? const Color(0xFF7C4DFF)
                                        : const Color(0xFF22C55E))
                                    .withValues(alpha: 0.45),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _gameStarted
                                    ? Icons.casino_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _gameStarted ? 'Roll Dice' : 'Start Game',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _BottomToolBtn(
                      icon: Icons.chat_bubble_rounded,
                      label: 'Chat',
                      onTap: _openChatSheet,
                    ),
                    const SizedBox(width: 6),
                    _BottomToolBtn(
                      icon: Icons.exit_to_app_rounded,
                      label: 'Leave',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedBoard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardSize = constraints.maxWidth;
        final cell = boardSize / 15.0;
        final movable = _awaitingTokenPick
            ? _movableTokens(_currentPlayer.id, _diceValue).toSet()
            : <int>{};

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF00D4FF).withValues(alpha: 0.7),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.4),
                blurRadius: 20,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // Static Crisp 15x15 Ludo Board Painter
                CustomPaint(
                  size: Size(boardSize, boardSize),
                  painter: _LudoBoardPainter(),
                ),

                // All Animated Tokens!
                for (final player in _players)
                  for (var tIdx = 0; tIdx < 4; tIdx++)
                    Builder(
                      builder: (context) {
                        final (gx, gy) = _tokenGridPosition(player, tIdx);
                        final canTap = _awaitingTokenPick &&
                            player.id == _currentPlayer.id &&
                            movable.contains(tIdx);
                        final tokenSize = cell * 0.88;

                        return AnimatedPositioned(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutBack,
                          left: gx * cell + (cell - tokenSize) / 2,
                          top: gy * cell + (cell - tokenSize) / 2,
                          width: tokenSize,
                          height: tokenSize,
                          child: GestureDetector(
                            onTap: canTap
                                ? () => _animateMoveToken(
                                      player,
                                      tIdx,
                                      _diceValue,
                                    )
                                : null,
                            child: AnimatedBuilder(
                              animation: _pulseCtrl,
                              builder: (context, child) {
                                final scale = canTap
                                    ? 1.0 + (_pulseCtrl.value * 0.22)
                                    : 1.0;
                                return Transform.scale(
                                  scale: scale,
                                  child: child,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: player.color,
                                  border: Border.all(
                                    color: canTap
                                        ? const Color(0xFFFFF176)
                                        : Colors.white,
                                    width: canTap ? 2.5 : 1.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: canTap
                                          ? const Color(0xFFFFF176)
                                              .withValues(alpha: 0.85)
                                          : Colors.black.withValues(alpha: 0.45),
                                      blurRadius: canTap ? 10 : 4,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Container(
                                    width: tokenSize * 0.36,
                                    height: tokenSize * 0.36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Room Chat',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.separated(
            itemCount: _chatMessages.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final m = _chatMessages[i];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${m.sender}: ',
                              style: const TextStyle(
                                color: Color(0xFF7DF9FF),
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                            TextSpan(
                              text: m.text,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(
                      m.time,
                      style: const TextStyle(color: Colors.white54, fontSize: 10),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _chatCtrl,
                onSubmitted: (_) => _sendChat(),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _sendChat,
              icon: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

class _LudoBoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.width / 15.0;
    final bg = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    // 4 Colored Yards (6x6)
    void drawYard(int x, int y, Color color) {
      final rect = Rect.fromLTWH(x * c, y * c, 6 * c, 6 * c);
      canvas.drawRect(rect, Paint()..color = color);
      final inner = Rect.fromLTWH((x + 0.9) * c, (y + 0.9) * c, 4.2 * c, 4.2 * c);
      canvas.drawRRect(
        RRect.fromRectAndRadius(inner, Radius.circular(c * 0.7)),
        Paint()..color = Colors.white,
      );
      for (final dx in [1.9, 3.7]) {
        for (final dy in [1.9, 3.7]) {
          canvas.drawCircle(
            Offset((x + dx + 0.2) * c, (y + dy + 0.2) * c),
            c * 0.55,
            Paint()..color = color.withValues(alpha: 0.22),
          );
        }
      }
    }

    drawYard(0, 0, const Color(0xFF22C55E)); // Green
    drawYard(9, 0, const Color(0xFFFACC15)); // Yellow
    drawYard(9, 9, const Color(0xFF3B82F6)); // Blue
    drawYard(0, 9, const Color(0xFFEF4444)); // Red

    // Colored Home Stretches
    void fillCell(int x, int y, Color color) {
      canvas.drawRect(Rect.fromLTWH(x * c, y * c, c, c), Paint()..color = color);
    }

    for (var i = 1; i <= 5; i++) {
      fillCell(i, 7, const Color(0xFF22C55E));
      fillCell(7, i, const Color(0xFFFACC15));
      fillCell(14 - i, 7, const Color(0xFF3B82F6));
      fillCell(7, 14 - i, const Color(0xFFEF4444));
    }
    // Start Squares
    fillCell(1, 6, const Color(0xFF22C55E));
    fillCell(8, 1, const Color(0xFFFACC15));
    fillCell(13, 8, const Color(0xFF3B82F6));
    fillCell(6, 13, const Color(0xFFEF4444));

    // Grid lines
    final line = Paint()
      ..color = const Color(0xFFD6D8E4)
      ..strokeWidth = 0.8;
    for (var i = 0; i <= 15; i++) {
      canvas.drawLine(Offset(i * c, 0), Offset(i * c, size.height), line);
      canvas.drawLine(Offset(0, i * c), Offset(size.width, i * c), line);
    }

    // Center 4 Triangles
    final center = Offset(7.5 * c, 7.5 * c);
    void tri(Offset a, Offset b, Color color) {
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    tri(Offset(6 * c, 6 * c), Offset(6 * c, 9 * c), const Color(0xFF22C55E));
    tri(Offset(6 * c, 6 * c), Offset(9 * c, 6 * c), const Color(0xFFFACC15));
    tri(Offset(9 * c, 6 * c), Offset(9 * c, 9 * c), const Color(0xFF3B82F6));
    tri(Offset(6 * c, 9 * c), Offset(9 * c, 9 * c), const Color(0xFFEF4444));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DiceFaceWidget extends StatelessWidget {
  const _DiceFaceWidget({required this.value});
  final int value;

  @override
  Widget build(BuildContext context) {
    final dots = switch (value) {
      1 => [4],
      2 => [0, 8],
      3 => [0, 4, 8],
      4 => [0, 2, 6, 8],
      5 => [0, 2, 4, 6, 8],
      _ => [0, 2, 3, 5, 6, 8],
    };

    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 9,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 3,
          crossAxisSpacing: 3,
        ),
        itemBuilder: (_, i) => Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dots.contains(i)
                ? const Color(0xFF1E1B4B)
                : Colors.transparent,
          ),
        ),
      ),
    );
  }
}

class _MiniCurrencyBadge extends StatelessWidget {
  const _MiniCurrencyBadge({required this.emoji, required this.value});
  final String emoji;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomToolBtn extends StatelessWidget {
  const _BottomToolBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 52,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF3B1D8F).withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
