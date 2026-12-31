import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'profile_customization_provider.dart';

class _LevelTierRow {
  const _LevelTierRow({
    required this.range,
    required this.badgeNumber,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
  });

  final String range;
  final String badgeNumber;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData icon;
}

/// Fun Star "Level" Screen matching the exact Wealth & Charm reference design:
/// Soft mint-aqua header, segmented pill tabs (Wealth | Charm),
/// Golden (Wealth) / Pink (Charm) hero progress card with Current & Next Level Experience,
/// 10-tier Level table (1-20 through 181-200) with Medals + Mount entry banners (Wealth),
/// and bottom experience rule note card.
class LevelScreen extends ConsumerStatefulWidget {
  const LevelScreen({super.key, this.initialTab = 0});

  final int initialTab; // 0 = Wealth, 1 = Charm

  @override
  ConsumerState<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends ConsumerState<LevelScreen> {
  late int _selectedTab;

  static const List<_LevelTierRow> _tiers = [
    _LevelTierRow(
      range: '1-20',
      badgeNumber: '20',
      primaryColor: Color(0xFF94A3B8),
      secondaryColor: Color(0xFF64748B),
      icon: Icons.change_history_rounded,
    ),
    _LevelTierRow(
      range: '21-40',
      badgeNumber: '40',
      primaryColor: Color(0xFFFDBA74),
      secondaryColor: Color(0xFFD97706),
      icon: Icons.favorite_rounded,
    ),
    _LevelTierRow(
      range: '41-60',
      badgeNumber: '60',
      primaryColor: Color(0xFF34D399),
      secondaryColor: Color(0xFF059669),
      icon: Icons.shield_rounded,
    ),
    _LevelTierRow(
      range: '61-80',
      badgeNumber: '80',
      primaryColor: Color(0xFF60A5FA),
      secondaryColor: Color(0xFF0284C7),
      icon: Icons.diamond_rounded,
    ),
    _LevelTierRow(
      range: '81-100',
      badgeNumber: '100',
      primaryColor: Color(0xFF818CF8),
      secondaryColor: Color(0xFF4338CA),
      icon: Icons.star_rounded,
    ),
    _LevelTierRow(
      range: '101-120',
      badgeNumber: '120',
      primaryColor: Color(0xFFC084FC),
      secondaryColor: Color(0xFF7E22CE),
      icon: Icons.auto_awesome_rounded,
    ),
    _LevelTierRow(
      range: '121-140',
      badgeNumber: '140',
      primaryColor: Color(0xFFE879F9),
      secondaryColor: Color(0xFFA21CAF),
      icon: Icons.flare_rounded,
    ),
    _LevelTierRow(
      range: '141-160',
      badgeNumber: '160',
      primaryColor: Color(0xFFFB7185),
      secondaryColor: Color(0xFFBE123C),
      icon: Icons.local_florist_rounded,
    ),
    _LevelTierRow(
      range: '161-180',
      badgeNumber: '180',
      primaryColor: Color(0xFFF97316),
      secondaryColor: Color(0xFFDC2626),
      icon: Icons.whatshot_rounded,
    ),
    _LevelTierRow(
      range: '181-200',
      badgeNumber: '200',
      primaryColor: Color(0xFFFACC15),
      secondaryColor: Color(0xFFD97706),
      icon: Icons.workspace_premium_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final custom = ref.watch(profileCustomizationProvider);
    final topPad = MediaQuery.paddingOf(context).top;
    final isWealth = _selectedTab == 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8FA),
        body: Stack(
          children: [
            // Soft Mint-Aqua Top Gradient Backdrop
            Container(
              height: 220 + topPad,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.56, 1.0],
                  colors: [
                    Color(0xFFB3EEE0),
                    Color(0xFFE5F9F4),
                    Color(0xFFF6F8FA),
                  ],
                ),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // 1. Top Bar (<   Level)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF1E293B),
                            size: 20,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'Level',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF1E293B),
                              fontSize: 18.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  // 2. Segmented Pill Tabs (Wealth | Charm)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 0),
                            behavior: HitTestBehavior.opaque,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 40,
                              decoration: BoxDecoration(
                                color: isWealth
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: isWealth
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.04,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Wealth',
                                style: TextStyle(
                                  color: isWealth
                                      ? const Color(0xFF1E293B)
                                      : const Color(0xFF8AA8B8),
                                  fontSize: 15.5,
                                  fontWeight: isWealth
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 1),
                            behavior: HitTestBehavior.opaque,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 40,
                              decoration: BoxDecoration(
                                color: !isWealth
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: !isWealth
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.04,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Charm',
                                style: TextStyle(
                                  color: !isWealth
                                      ? const Color(0xFF1E293B)
                                      : const Color(0xFF8AA8B8),
                                  fontSize: 15.5,
                                  fontWeight: !isWealth
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 3. Scrollable Body
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        2,
                        16,
                        MediaQuery.paddingOf(context).bottom + 24,
                      ),
                      children: [
                        // Hero Progress Card (Colored Top Banner + White Experience Split)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Column(
                              children: [
                                // Colored Top Banner (Gold for Wealth, Pink for Charm)
                                Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    18,
                                    18,
                                    18,
                                    18,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: isWealth
                                          ? const [
                                              Color(0xFFFFC233),
                                              Color(0xFFFFDF73),
                                            ]
                                          : const [
                                              Color(0xFFFF92CC),
                                              Color(0xFFFFBFE2),
                                            ],
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      // Circular Avatar
                                      Container(
                                        width: 68,
                                        height: 68,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.75,
                                            ),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: ClipOval(
                                          child: custom.avatarBytes != null
                                              ? Image.memory(
                                                  custom.avatarBytes!,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.asset(
                                                  'assets/images/moments/moment_rafi.jpg',
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),

                                      // LV.X + Progress Bar + Next LV
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isWealth ? 'LV.2' : 'LV.1',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 22,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            // Progress Bar
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              child: SizedBox(
                                                height: 8,
                                                child: Stack(
                                                  children: [
                                                    Container(
                                                      color: Colors.white,
                                                    ),
                                                    if (isWealth)
                                                      FractionallySizedBox(
                                                        widthFactor: 0.08,
                                                        child: Container(
                                                          decoration: BoxDecoration(
                                                            color: const Color(
                                                              0xFFFF7A2F,
                                                            ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  999,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  isWealth ? 'LV.2' : 'LV.1',
                                                  style: TextStyle(
                                                    color: isWealth
                                                        ? const Color(
                                                            0xFF7A4A10,
                                                          )
                                                        : const Color(
                                                            0xFF8C3B66,
                                                          ),
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Text(
                                                  isWealth ? 'LV.3' : 'LV.2',
                                                  style: TextStyle(
                                                    color: isWealth
                                                        ? const Color(
                                                            0xFF7A4A10,
                                                          )
                                                        : const Color(
                                                            0xFF8C3B66,
                                                          ),
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Bottom White Experience Split
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 18,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          children: [
                                            Text(
                                              isWealth ? '480' : '0',
                                              style: const TextStyle(
                                                color: Color(0xFF0F172A),
                                                fontSize: 19,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Current Experience',
                                              style: TextStyle(
                                                color: Color(0xFF94A3B8),
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        width: 0.8,
                                        height: 36,
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                      Expanded(
                                        child: Column(
                                          children: [
                                            Text(
                                              isWealth ? '5520' : '300',
                                              style: const TextStyle(
                                                color: Color(0xFF0F172A),
                                                fontSize: 19,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Next Level Experience',
                                              style: TextStyle(
                                                color: Color(0xFF94A3B8),
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w500,
                                              ),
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

                        const SizedBox(height: 18),

                        // Table Column Headers (Level | Medals | Mount on Wealth; Level | Medals on Charm)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: isWealth
                              ? const Row(
                                  children: [
                                    SizedBox(
                                      width: 72,
                                      child: Text(
                                        'Level',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF1E293B),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 82,
                                      child: Text(
                                        'Medals',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF1E293B),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        'Mount',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF1E293B),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : const Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Level',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF1E293B),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        'Medals',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF1E293B),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),

                        // White Level Table Card (10 rows: 1-20 through 181-200)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            children: _tiers.map((tier) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                child: isWealth
                                    ? Row(
                                        children: [
                                          SizedBox(
                                            width: 68,
                                            child: Text(
                                              tier.range,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Color(0xFF94A3B8),
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 78,
                                            child: Center(
                                              child: _LevelMedalPill(
                                                tier: tier,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 6,
                                              ),
                                              child: _MountEntryBanner(
                                                tier: tier,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              tier.range,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Color(0xFF94A3B8),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: _LevelMedalPill(
                                                tier: tier,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Bottom White Note Card
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isWealth
                                ? 'Note: You need to spend coins purchasing or sending to increase experience value, 1 coin = 1 experience value'
                                : 'Note: You need to get diamonds to increase experience value, 1 diamond = 1 experience value',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12.5,
                              height: 1.45,
                            ),
                          ),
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
    );
  }
}

class _LevelMedalPill extends StatelessWidget {
  const _LevelMedalPill({required this.tier});

  final _LevelTierRow tier;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(3, 2, 10, 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [tier.secondaryColor, tier.primaryColor],
        ),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: tier.primaryColor.withValues(alpha: 0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.28),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.8),
                width: 1,
              ),
            ),
            child: Icon(tier.icon, color: Colors.white, size: 11),
          ),
          const SizedBox(width: 5),
          Text(
            tier.badgeNumber,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MountEntryBanner extends StatelessWidget {
  const _MountEntryBanner({required this.tier});

  final _LevelTierRow tier;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            tier.secondaryColor.withValues(alpha: 0.88),
            tier.primaryColor.withValues(alpha: 0.55),
            tier.primaryColor.withValues(alpha: 0.16),
          ],
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 9,
            backgroundImage: AssetImage(
              'assets/images/moments/moment_nadia.jpg',
            ),
          ),
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: tier.secondaryColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              tier.badgeNumber,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text(
              'Valentina Enter the room',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [tier.primaryColor, tier.secondaryColor],
              ),
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: Icon(tier.icon, color: Colors.white, size: 11),
          ),
        ],
      ),
    );
  }
}
