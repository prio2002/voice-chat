import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Playable Ludo Board Arena (supports 1 vs 1 and 4-Player Multiplayer).
class PlayableLudoDialog extends StatefulWidget {
  const PlayableLudoDialog({
    super.key,
    required this.modeTitle,
    required this.playerCount,
    required this.entryFee,
    required this.onWinCoins,
  });

  final String modeTitle;
  final int playerCount;
  final int entryFee;
  final ValueChanged<int> onWinCoins;

  @override
  State<PlayableLudoDialog> createState() => _PlayableLudoDialogState();
}

class _PlayableLudoDialogState extends State<PlayableLudoDialog> {
  static const int _trackLength = 28;
  final Random _rng = Random();

  late List<int> _positions; // 0.._trackLength
  late List<String> _playerNames;
  late List<Color> _playerColors;

  int _currentTurn = 0;
  int _lastRoll = 1;
  bool _isRolling = false;
  String? _winnerName;
  String _statusMessage = 'Tap the dice to roll your first turn!';

  @override
  void initState() {
    super.initState();
    final is4P = widget.playerCount >= 4;
    _positions = List.filled(is4P ? 4 : 2, 0);
    _playerNames = is4P
        ? ['You (Cyan)', 'Nadia (Coral)', 'Tanvir (Green)', 'Sadia (Gold)']
        : ['You (Red)', 'Opponent (Green)'];
    _playerColors = is4P
        ? const [
            Color(0xFF00B8D9),
            Color(0xFFFF4D67),
            Color(0xFF22C55E),
            Color(0xFFF5A623),
          ]
        : const [Color(0xFFEF4444), Color(0xFF22C55E)];
  }

  Future<void> _rollDice() async {
    if (_isRolling || _winnerName != null) return;
    setState(() => _isRolling = true);

    for (var i = 0; i < 4; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 65));
      if (!mounted) return;
      setState(() => _lastRoll = _rng.nextInt(6) + 1);
    }

    final roll = _rng.nextInt(6) + 1;
    final currentPlayer = _currentTurn;
    final nextPos = min(_trackLength, _positions[currentPlayer] + roll);

    setState(() {
      _lastRoll = roll;
      _positions[currentPlayer] = nextPos;
      _isRolling = false;

      if (nextPos >= _trackLength) {
        _winnerName = _playerNames[currentPlayer];
        final reward = widget.entryFee == 0 ? 250 : widget.entryFee * 2;
        if (currentPlayer == 0) {
          widget.onWinCoins(reward);
          _statusMessage = '🎉 You won! +$reward Coins added!';
        } else {
          _statusMessage = '${_playerNames[currentPlayer]} reached Home first!';
        }
      } else {
        final extraTurn = roll == 6;
        _statusMessage =
            '${_playerNames[currentPlayer]} rolled $roll → Tile $nextPos/$_trackLength'
            '${extraTurn ? " (Bonus Turn!)" : ""}';
        if (!extraTurn) {
          _currentTurn = (_currentTurn + 1) % _positions.length;
        }
      }
    });

    // Auto-play AI opponents smoothly
    if (_winnerName == null && _currentTurn != 0 && mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (mounted) _rollDice();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF14112B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.casino_rounded,
                    color: Color(0xFFFFC107),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.modeTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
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
              const SizedBox(height: 10),

              // Visual Ludo Race Board
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1A3D),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  children: List.generate(_positions.length, (i) {
                    final progress = _positions[i] / _trackLength;
                    final isActive = _currentTurn == i && _winnerName == null;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _playerColors[i],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _playerNames[i],
                                  style: TextStyle(
                                    color: isActive
                                        ? Colors.white
                                        : Colors.white70,
                                    fontWeight: isActive
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Text(
                                '${_positions[i]} / $_trackLength',
                                style: const TextStyle(
                                  color: Color(0xFFFFD54F),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 10,
                              backgroundColor: Colors.white12,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _playerColors[i],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),

              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),

              // Dice & Roll CTA
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFC107).withValues(alpha: 0.45),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Text(
                      '$_lastRoll',
                      style: const TextStyle(
                        color: Color(0xFF18113A),
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: (_currentTurn == 0 && !_isRolling)
                          ? _rollDice
                          : _winnerName != null
                              ? () => Navigator.of(context).pop()
                              : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9800),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: Icon(
                        _winnerName != null
                            ? Icons.emoji_events_rounded
                            : Icons.casino_rounded,
                      ),
                      label: Text(
                        _winnerName != null
                            ? 'Play Again'
                            : _currentTurn == 0
                                ? 'Roll Dice'
                                : 'Opponent Turn...',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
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
    );
  }
}
