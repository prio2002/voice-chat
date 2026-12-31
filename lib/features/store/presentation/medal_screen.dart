import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class _MedalItem {
  const _MedalItem({
    required this.id,
    required this.title,
    required this.ribbonLabel,
    required this.stars,
    required this.category, // 0: Achievement, 1: Gift, 2: Activity
    required this.description,
    this.imageAsset,
    this.primaryColor = const Color(0xFFF59E0B),
    this.secondaryColor = const Color(0xFF3B82F6),
    this.emoji = '🏅',
    this.rankNum,
  });

  final String id;
  final String title;
  final String ribbonLabel;
  final int stars;
  final int category;
  final String description;
  final String? imageAsset;
  final Color primaryColor;
  final Color secondaryColor;
  final String emoji;
  final String? rankNum;
}

/// Fun Star "Medal" Screen matching the exact Royal Indigo & Glowing Blue Shelf
/// reference design:
/// - Top "Current Medal" 2x5 showcase grid on a 3D glowing royal-blue shelf
/// - "Obtained Medal(s): 13  Check >" interactive shelf banner
/// - Rounded indigo body with "Achievement | Gift | Activity" tabs (gold smile-arc)
/// - 2-column ornate 3D medal grid with golden star ratings & detail/equip modal.
class MedalScreen extends StatefulWidget {
  const MedalScreen({super.key});

  @override
  State<MedalScreen> createState() => _MedalScreenState();
}

class _MedalScreenState extends State<MedalScreen> {
  static const Color _bgTop = Color(0xFF141D44);
  static const Color _bgDeep = Color(0xFF0E1535);
  static const Color _panelBg = Color(0xFF1A2245);
  static const Color _goldActive = Color(0xFFF7D56F);
  static const Color _tabMuted = Color(0xFF8C98BE);

  int _selectedTab = 0; // 0: Achievement, 1: Gift, 2: Activity
  final Set<String> _equippedIds = {
    'duck',
    'checkin',
    'millionaire',
    'charm_master',
    'lv40',
    'greedy_king',
    'charm_star',
    'crazy_fruit',
    'multi_millionaire',
    'charm_idol',
  };

  static const List<_MedalItem> _currentShelfMedals = [
    _MedalItem(
      id: 'duck',
      title: 'Happy Duck',
      ribbonLabel: 'Lucky',
      stars: 3,
      category: 2,
      description: 'Awarded for joining Fun Star community events.',
      primaryColor: Color(0xFF4ADE80),
      secondaryColor: Color(0xFFFACC15),
      emoji: '🐥',
    ),
    _MedalItem(
      id: 'checkin',
      title: 'Daily Check-in',
      ribbonLabel: '3',
      stars: 3,
      category: 2,
      description: 'Awarded for consecutive daily check-in streaks.',
      primaryColor: Color(0xFF22C55E),
      secondaryColor: Color(0xFF86EFAC),
      emoji: '📋',
      rankNum: '3',
    ),
    _MedalItem(
      id: 'millionaire',
      title: 'Millionaire',
      ribbonLabel: 'Millionaire',
      stars: 4,
      category: 0,
      description: 'Reach Wealth Millionaire tier 9.',
      primaryColor: Color(0xFFDC2626),
      secondaryColor: Color(0xFFFACC15),
      emoji: '👑',
      rankNum: '9',
    ),
    _MedalItem(
      id: 'charm_master',
      title: 'Charm Master',
      ribbonLabel: 'Charm Master',
      stars: 4,
      category: 0,
      description: 'Reach Charm Master tier 9 through room gifts.',
      primaryColor: Color(0xFFEC4899),
      secondaryColor: Color(0xFFFDE047),
      emoji: '❤️',
      rankNum: '9',
    ),
    _MedalItem(
      id: 'lv40',
      title: 'Lv 40 Medal',
      ribbonLabel: '40',
      stars: 3,
      category: 0,
      description: 'Unlock Level 40 to claim this royal purple winged crest.',
      imageAsset: 'assets/images/ui/medal_lv40.jpg',
      primaryColor: Color(0xFF9333EA),
      secondaryColor: Color(0xFFFACC15),
    ),
    _MedalItem(
      id: 'greedy_king',
      title: 'Greedy King',
      ribbonLabel: 'Greedy King',
      stars: 4,
      category: 2,
      description: 'Win top streaks in Greedy Party games.',
      primaryColor: Color(0xFFF59E0B),
      secondaryColor: Color(0xFF2563EB),
      emoji: '🏆',
      rankNum: '4',
    ),
    _MedalItem(
      id: 'charm_star',
      title: 'Charm Star',
      ribbonLabel: 'Charm Star',
      stars: 4,
      category: 0,
      description:
          'Shining sapphire crystal star awarded to top Charm legends.',
      imageAsset: 'assets/images/ui/medal_charm_star.jpg',
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFF1D4ED8),
    ),
    _MedalItem(
      id: 'crazy_fruit',
      title: 'Crazy Fruit King',
      ribbonLabel: 'Crazy Fruit',
      stars: 4,
      category: 0,
      description: 'Grand champion of Crazy Fruit Party events.',
      imageAsset: 'assets/images/ui/medal_crazy_fruit.jpg',
      primaryColor: Color(0xFFEF4444),
      secondaryColor: Color(0xFFF59E0B),
    ),
    _MedalItem(
      id: 'multi_millionaire',
      title: 'Multi Millionaire',
      ribbonLabel: 'Multi-Millionaire',
      stars: 4,
      category: 0,
      description:
          'Ultimate royal treasure shield for elite Multi-Millionaires.',
      imageAsset: 'assets/images/ui/medal_multi_millionaire.jpg',
      primaryColor: Color(0xFFFACC15),
      secondaryColor: Color(0xFF2563EB),
    ),
    _MedalItem(
      id: 'charm_idol',
      title: 'Charm Idol',
      ribbonLabel: 'Charm Idol',
      stars: 4,
      category: 1,
      description: 'Receive top weekly fan idol votes in voice rooms.',
      primaryColor: Color(0xFFA855F7),
      secondaryColor: Color(0xFFF59E0B),
      emoji: '👑',
      rankNum: '4',
    ),
  ];

  static const List<_MedalItem> _catalogMedals = [
    // Tab 0: Achievement (exact top 4 from screenshot + 2 more)
    _MedalItem(
      id: 'multi_millionaire',
      title: 'Multi Millionaire',
      ribbonLabel: 'Multi-Millionaire',
      stars: 4,
      category: 0,
      description:
          'Ultimate royal treasure shield for elite Multi-Millionaires.',
      imageAsset: 'assets/images/ui/medal_multi_millionaire.jpg',
    ),
    _MedalItem(
      id: 'charm_star',
      title: 'Charm Star',
      ribbonLabel: 'Charm Star',
      stars: 4,
      category: 0,
      description:
          'Shining sapphire crystal star awarded to top Charm legends.',
      imageAsset: 'assets/images/ui/medal_charm_star.jpg',
    ),
    _MedalItem(
      id: 'crazy_fruit',
      title: 'Crazy Fruit King',
      ribbonLabel: 'Crazy Fruit',
      stars: 4,
      category: 0,
      description: 'Grand champion of Crazy Fruit Party events.',
      imageAsset: 'assets/images/ui/medal_crazy_fruit.jpg',
    ),
    _MedalItem(
      id: 'lv40',
      title: 'Lv 40 Medal',
      ribbonLabel: '40',
      stars: 3,
      category: 0,
      description: 'Unlock Level 40 to claim this royal purple winged crest.',
      imageAsset: 'assets/images/ui/medal_lv40.jpg',
    ),
    _MedalItem(
      id: 'millionaire',
      title: 'Millionaire',
      ribbonLabel: 'Millionaire',
      stars: 4,
      category: 0,
      description: 'Reach Wealth Millionaire tier 9.',
      primaryColor: Color(0xFFDC2626),
      secondaryColor: Color(0xFFFACC15),
      emoji: '👑',
      rankNum: '9',
    ),
    _MedalItem(
      id: 'charm_master',
      title: 'Charm Master',
      ribbonLabel: 'Charm Master',
      stars: 4,
      category: 0,
      description: 'Reach Charm Master tier 9 through room gifts.',
      primaryColor: Color(0xFFEC4899),
      secondaryColor: Color(0xFFFDE047),
      emoji: '❤️',
      rankNum: '9',
    ),

    // Tab 1: Gift
    _MedalItem(
      id: 'charm_idol',
      title: 'Charm Idol',
      ribbonLabel: 'Charm Idol',
      stars: 4,
      category: 1,
      description: 'Receive 500,000+ gift diamonds in a single week.',
      imageAsset: 'assets/images/ui/medal_charm_star.jpg',
    ),
    _MedalItem(
      id: 'gift_tycoon',
      title: 'Gift Tycoon',
      ribbonLabel: 'Gift Tycoon',
      stars: 4,
      category: 1,
      description: 'Send luxury SVIP gifts across Fun Star voice rooms.',
      imageAsset: 'assets/images/ui/medal_multi_millionaire.jpg',
    ),
    _MedalItem(
      id: 'rose_guardian',
      title: 'Rose Guardian',
      ribbonLabel: 'Guardian',
      stars: 3,
      category: 1,
      description: 'Send 1,000+ romantic roses to friends and couples.',
      primaryColor: Color(0xFFF43F5E),
      secondaryColor: Color(0xFFFDE047),
      emoji: '🌹',
      rankNum: '5',
    ),
    _MedalItem(
      id: 'royal_patron',
      title: 'Royal Patron',
      ribbonLabel: 'Patron',
      stars: 4,
      category: 1,
      description: 'Sponsor top family honor rooms and weekly events.',
      imageAsset: 'assets/images/ui/medal_lv40.jpg',
    ),

    // Tab 2: Activity
    _MedalItem(
      id: 'greedy_king',
      title: 'Greedy King',
      ribbonLabel: 'Greedy King',
      stars: 4,
      category: 2,
      description: 'Top winner on the Greedy Party leaderboard.',
      imageAsset: 'assets/images/ui/medal_crazy_fruit.jpg',
    ),
    _MedalItem(
      id: 'checkin',
      title: 'Daily Check-in',
      ribbonLabel: 'Streak 3',
      stars: 3,
      category: 2,
      description: 'Complete consecutive daily check-ins.',
      primaryColor: Color(0xFF22C55E),
      secondaryColor: Color(0xFFFACC15),
      emoji: '📋',
      rankNum: '3',
    ),
    _MedalItem(
      id: 'duck',
      title: 'Happy Party Duck',
      ribbonLabel: 'Party',
      stars: 3,
      category: 2,
      description: 'Join weekend voice room parties and carnivals.',
      primaryColor: Color(0xFF4ADE80),
      secondaryColor: Color(0xFFFACC15),
      emoji: '🐥',
      rankNum: '1',
    ),
    _MedalItem(
      id: 'ludo_champ',
      title: 'Ludo Champion',
      ribbonLabel: 'Ludo',
      stars: 4,
      category: 2,
      description: 'Win 50+ Ludo matches in Fun Star Games.',
      imageAsset: 'assets/images/ui/medal_lv40.jpg',
    ),
  ];

  List<_MedalItem> get _filteredCatalog =>
      _catalogMedals.where((m) => m.category == _selectedTab).toList();

  void _openMedalDetail(_MedalItem medal) {
    final equipped = _equippedIds.contains(medal.id);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF172042),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 120,
              height: 120,
              child: _MedalArtwork(medal: medal, size: 120),
            ),
            const SizedBox(height: 8),
            _StarRatingRow(stars: medal.stars),
            const SizedBox(height: 8),
            Text(
              medal.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              medal.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  setState(() {
                    if (equipped) {
                      _equippedIds.remove(medal.id);
                    } else {
                      _equippedIds.add(medal.id);
                    }
                  });
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        equipped
                            ? '${medal.title} removed from Current Medals'
                            : '${medal.title} equipped to your profile!',
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: equipped
                      ? const Color(0xFF334155)
                      : _goldActive,
                  foregroundColor: equipped
                      ? Colors.white
                      : const Color(0xFF1A1405),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  equipped ? 'Unequip Medal' : 'Wear Medal',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openObtainedList() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF172042),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Obtained Medals (${_equippedIds.length + 3})',
              style: const TextStyle(
                color: _goldActive,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: _currentShelfMedals
                  .map(
                    (m) => GestureDetector(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _openMedalDetail(m);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _MedalArtwork(medal: m, size: 54),
                          const SizedBox(height: 4),
                          Text(
                            m.title,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredCatalog;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bgDeep,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgTop, _bgDeep],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // 1. Top App Bar (<   Medal)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Medal',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                // 2. "──── Current Medal ────" Header
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 28,
                        height: 0.8,
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'Current Medal',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        width: 28,
                        height: 0.8,
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ],
                  ),
                ),

                // 3. 2x5 Current Medals Showcase + 3D Glowing Royal Blue Pedestal Shelf
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      // 3D Glowing Royal Blue Trapezoid Pedestal Shelf
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 52,
                        child: CustomPaint(
                          painter: _BluePedestalShelfPainter(),
                        ),
                      ),

                      Column(
                        children: [
                          // Row 1 (5 medals)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: _currentShelfMedals
                                .sublist(0, 5)
                                .map(
                                  (m) => GestureDetector(
                                    onTap: () => _openMedalDetail(m),
                                    child: _MedalArtwork(medal: m, size: 58),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          // Row 2 (5 medals)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: _currentShelfMedals
                                .sublist(5, 10)
                                .map(
                                  (m) => GestureDetector(
                                    onTap: () => _openMedalDetail(m),
                                    child: _MedalArtwork(medal: m, size: 58),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          // Shelf Front Label: "Obtained Medal(s): 13 Check >"
                          GestureDetector(
                            onTap: _openObtainedList,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Obtained Medal(s): ${_equippedIds.length + 3} ',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const Text(
                                    'Check',
                                    style: TextStyle(
                                      color: _goldActive,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // 4. Rounded Bottom Indigo Sheet (Achievement | Gift | Activity + 2-Col Medal Grid)
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: _panelBg,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      children: [
                        // 3 Tabs
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _MedalTab(
                                label: 'Achievement',
                                active: _selectedTab == 0,
                                activeColor: _goldActive,
                                mutedColor: _tabMuted,
                                onTap: () => setState(() => _selectedTab = 0),
                              ),
                              _MedalTab(
                                label: 'Gift',
                                active: _selectedTab == 1,
                                activeColor: _goldActive,
                                mutedColor: _tabMuted,
                                onTap: () => setState(() => _selectedTab = 1),
                              ),
                              _MedalTab(
                                label: 'Activity',
                                active: _selectedTab == 2,
                                activeColor: _goldActive,
                                mutedColor: _tabMuted,
                                onTap: () => setState(() => _selectedTab = 2),
                              ),
                            ],
                          ),
                        ),

                        // 2-Column Large Medal Grid
                        Expanded(
                          child: GridView.builder(
                            padding: EdgeInsets.fromLTRB(
                              16,
                              8,
                              16,
                              MediaQuery.paddingOf(context).bottom + 24,
                            ),
                            itemCount: items.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 22,
                                  crossAxisSpacing: 16,
                                  childAspectRatio: 0.78,
                                ),
                            itemBuilder: (context, index) {
                              final medal = items[index];
                              return GestureDetector(
                                onTap: () => _openMedalDetail(medal),
                                behavior: HitTestBehavior.opaque,
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: Center(
                                        child: _MedalArtwork(
                                          medal: medal,
                                          size: 138,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    _StarRatingRow(stars: medal.stars),
                                    const SizedBox(height: 6),
                                    Text(
                                      medal.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MedalTab extends StatelessWidget {
  const _MedalTab({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.mutedColor,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color activeColor;
  final Color mutedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: active ? activeColor : mutedColor,
              fontSize: 16.5,
              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            width: 18,
            height: 6,
            child: active
                ? CustomPaint(painter: _GoldSmileArcPainter(color: activeColor))
                : null,
          ),
        ],
      ),
    );
  }
}

class _StarRatingRow extends StatelessWidget {
  const _StarRatingRow({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        stars,
        (_) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 1.2),
          child: Icon(Icons.star_rounded, color: Color(0xFFFFC933), size: 16),
        ),
      ),
    );
  }
}

class _MedalArtwork extends StatelessWidget {
  const _MedalArtwork({required this.medal, required this.size});

  final _MedalItem medal;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (medal.imageAsset != null) {
      return SizedBox(
        width: size,
        height: size,
        child: ShaderMask(
          shaderCallback: (rect) => const RadialGradient(
            radius: 0.50,
            stops: [0.72, 1.0],
            colors: [Colors.white, Colors.transparent],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: Image.asset(
            medal.imageAsset!,
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    // Ornate winged crest fallback for secondary medals
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.80,
            height: size * 0.80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  medal.primaryColor,
                  medal.secondaryColor.withValues(alpha: 0.85),
                ],
              ),
              border: Border.all(
                color: const Color(0xFFFFE57F),
                width: size > 80 ? 3.2 : 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: medal.primaryColor.withValues(alpha: 0.45),
                  blurRadius: size > 80 ? 14 : 6,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(medal.emoji, style: TextStyle(fontSize: size * 0.36)),
          ),
          if (medal.rankNum != null)
            Positioned(
              bottom: size * 0.14,
              child: Text(
                medal.rankNum!,
                style: TextStyle(
                  color: const Color(0xFFFFF7DB),
                  fontSize: size * 0.24,
                  fontWeight: FontWeight.w900,
                  shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: size * 0.12,
                vertical: size > 80 ? 2.5 : 1,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [medal.secondaryColor, medal.primaryColor],
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFFFE57F), width: 0.9),
              ),
              child: Text(
                medal.ribbonLabel,
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size > 80 ? 10 : 6.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BluePedestalShelfPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Top bevel trapezoid surface
    final topFace = Path()
      ..moveTo(w * 0.08, 0)
      ..lineTo(w * 0.92, 0)
      ..lineTo(w, h * 0.45)
      ..lineTo(0, h * 0.45)
      ..close();

    canvas.drawPath(
      topFace,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF285CEB), Color(0xFF1A3EA8)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.45)),
    );

    // Front glowing bevel face
    final frontFace = Path()
      ..moveTo(0, h * 0.45)
      ..lineTo(w, h * 0.45)
      ..lineTo(w * 0.94, h)
      ..lineTo(w * 0.06, h)
      ..close();

    canvas.drawPath(
      frontFace,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E4AD4), Color(0xFF0E2575)],
        ).createShader(Rect.fromLTWH(0, h * 0.45, w, h * 0.55)),
    );

    // Glowing cyan-blue edge highlight line
    canvas.drawLine(
      Offset(2, h * 0.45),
      Offset(w - 2, h * 0.45),
      Paint()
        ..color = const Color(0xFF60A5FA).withValues(alpha: 0.75)
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GoldSmileArcPainter extends CustomPainter {
  const _GoldSmileArcPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(1, 1)
      ..quadraticBezierTo(size.width / 2, size.height + 1, size.width - 1, 1);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _GoldSmileArcPainter oldDelegate) =>
      oldDelegate.color != color;
}
