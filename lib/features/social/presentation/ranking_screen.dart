import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/test_users_registry.dart';
import '../../room/presentation/voice_room_providers.dart';

/// Original Fun Star Royal Amethyst & Gold Ranking Screen (Wealth, Charm, Rooms).
class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends ConsumerState<RankingScreen> {
  int _categoryTab = 0; // 0: Wealth, 1: Charm, 2: Rooms
  int _periodTab = 1; // 0: Daily, 1: Weekly, 2: Monthly
  late Timer _timer;
  Duration _remaining = const Duration(days: 1, hours: 23, minutes: 19, seconds: 40);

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

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(liveRoomsProvider);
    final entries = _categoryTab == 2
        ? rooms
            .map((r) => (name: r.title, sub: 'Host: ${r.hostName}', score: r.listenerCount))
            .toList()
        : TestUsersRegistry.accounts
            .map(
              (a) => (
                name: a.user.displayName,
                sub: 'ID: ${a.numericId}',
                score: 0,
              ),
            )
            .toList();

    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final mins = _remaining.inMinutes % 60;
    final secs = _remaining.inSeconds % 60;

    return Scaffold(
      backgroundColor: const Color(0xFF0E0926),
      body: Stack(
        children: [
          // Royal Emerald-Amethyst Gradient Backdrop
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0B4F4A),
                  Color(0xFF1A1047),
                  Color(0xFF0E0926),
                ],
                stops: [0.0, 0.36, 1.0],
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
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'FUNMELA RANKING',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFFFE082),
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),

                // Category Tabs: Wealth | Charm | Rooms
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        for (final (idx, label) in [
                          (0, 'Wealth'),
                          (1, 'Charm'),
                          (2, 'Rooms'),
                        ])
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _categoryTab = idx),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  gradient: _categoryTab == idx
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFF14D9A2),
                                            Color(0xFF0EA5E9),
                                          ],
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _categoryTab == idx
                                        ? const Color(0xFF0A192F)
                                        : Colors.white70,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Period Pills: Daily | Weekly | Monthly
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (idx, label) in [
                      (0, 'Daily'),
                      (1, 'Weekly'),
                      (2, 'Monthly'),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _periodTab == idx,
                          onSelected: (_) => setState(() => _periodTab = idx),
                          selectedColor: const Color(0xFFF59E0B),
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          labelStyle: TextStyle(
                            color: _periodTab == idx
                                ? const Color(0xFF2B1C06)
                                : Colors.white70,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                          side: BorderSide.none,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 8),

                // Live Countdown Strip
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF14D9A2).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'CountDown  ',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _TimeBox(_two(days)),
                      const Text(' Days | ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      _TimeBox(_two(hours)),
                      const Text(' : ', style: TextStyle(color: Colors.white)),
                      _TimeBox(_two(mins)),
                      const Text(' : ', style: TextStyle(color: Colors.white)),
                      _TimeBox(_two(secs)),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Top-3 Podium
                if (entries.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: _PodiumColumn(
                            rank: 2,
                            name: entries.length > 1 ? entries[1].name : '—',
                            score: entries.length > 1 ? '${entries[1].score}' : '0',
                            colors: const [Color(0xFF38BDF8), Color(0xFF2563EB)],
                            height: 108,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PodiumColumn(
                            rank: 1,
                            name: entries[0].name,
                            score: '${entries[0].score}',
                            colors: const [Color(0xFFFDE047), Color(0xFFF59E0B)],
                            height: 132,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PodiumColumn(
                            rank: 3,
                            name: entries.length > 2 ? entries[2].name : '—',
                            score: entries.length > 2 ? '${entries[2].score}' : '0',
                            colors: const [Color(0xFFC084FC), Color(0xFF7C3AED)],
                            height: 98,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 14),

                // Full Ranking List
                Expanded(
                  child: entries.isEmpty
                      ? const Center(
                          child: Text(
                            'এখনো কোনো র‍্যাঙ্কিং ডাটা তৈরি হয়নি।',
                            style: TextStyle(color: Colors.white60),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: entries.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = entries[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: index == 0
                                      ? const Color(0xFFF59E0B).withValues(alpha: 0.5)
                                      : Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 44,
                                    child: Text(
                                      'TOP${index + 1}',
                                      style: TextStyle(
                                        color: index == 0
                                            ? const Color(0xFFFDE047)
                                            : index == 1
                                                ? const Color(0xFF38BDF8)
                                                : index == 2
                                                    ? const Color(0xFFC084FC)
                                                    : Colors.white70,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: const Color(0xFF3B1E78),
                                    child: Text(
                                      item.name.isNotEmpty
                                          ? item.name[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14.5,
                                          ),
                                        ),
                                        Text(
                                          item.sub,
                                          style: const TextStyle(
                                            color: Colors.white60,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.diamond_rounded,
                                        color: Color(0xFF38BDF8),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${item.score}',
                                        style: const TextStyle(
                                          color: Color(0xFFFFE082),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.rank,
    required this.name,
    required this.score,
    required this.colors,
    required this.height,
  });

  final int rank;
  final String name;
  final String score;
  final List<Color> colors;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.first.withValues(alpha: 0.34),
            colors.last.withValues(alpha: 0.14),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.first.withValues(alpha: 0.65), width: 1.4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'TOP$rank',
              style: const TextStyle(
                color: Color(0xFF14082E),
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '💎 $score',
            style: const TextStyle(
              color: Color(0xFFFFE082),
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF23185E),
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
