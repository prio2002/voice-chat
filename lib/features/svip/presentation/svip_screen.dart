import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../auth/presentation/auth_providers.dart';

class _SvipTier {
  const _SvipTier({
    required this.code,
    required this.title,
    required this.emblem,
    required this.requiredPoints,
    required this.unlockedCount,
    required this.gradient,
    required this.accent,
  });

  final String code;
  final String title;
  final String emblem;
  final int requiredPoints;
  final int unlockedCount;
  final List<Color> gradient;
  final Color accent;
}

class _SvipPerk {
  const _SvipPerk({
    required this.title,
    required this.description,
    required this.minTier,
    required this.minIndex,
    required this.icon,
    required this.category, // 0: ব্যক্তিগত, 1: রুমের সুবিধা, 2: GIF ও DIY
  });

  final String title;
  final String description;
  final String minTier;
  final int minIndex;
  final IconData icon;
  final int category;
}

class _DressUpItem {
  const _DressUpItem({
    required this.title,
    required this.emoji,
    required this.detail,
    required this.minIndex,
  });

  final String title;
  final String emoji;
  final String detail;
  final int minIndex;
}

/// Original Fun Star Royal Obsidian-Gold SVIP Center.
class SvipScreen extends ConsumerStatefulWidget {
  const SvipScreen({super.key});

  @override
  ConsumerState<SvipScreen> createState() => _SvipScreenState();
}

class _SvipScreenState extends ConsumerState<SvipScreen> {
  static const Color _gold = Color(0xFFFFD580);
  static const Color _goldDeep = Color(0xFFD99B26);

  static const List<_SvipTier> _tiers = [
    _SvipTier(
      code: 'VIP+',
      title: 'Aurora VIP+',
      emblem: '🛡️',
      requiredPoints: 100000,
      unlockedCount: 4,
      gradient: [Color(0xFF2B1F4D), Color(0xFF1A1333)],
      accent: Color(0xFF93C5FD),
    ),
    _SvipTier(
      code: 'SVIP1',
      title: 'Royal SVIP 1',
      emblem: '👑',
      requiredPoints: 300000,
      unlockedCount: 6,
      gradient: [Color(0xFF3E1E4A), Color(0xFF210F2B)],
      accent: Color(0xFFF472B6),
    ),
    _SvipTier(
      code: 'SVIP2',
      title: 'Imperial SVIP 2',
      emblem: '💎',
      requiredPoints: 600000,
      unlockedCount: 9,
      gradient: [Color(0xFF1F2D54), Color(0xFF0E1730)],
      accent: Color(0xFF38BDF8),
    ),
    _SvipTier(
      code: 'SVIP3',
      title: 'Sovereign SVIP 3',
      emblem: '🦅',
      requiredPoints: 1200000,
      unlockedCount: 11,
      gradient: [Color(0xFF472515), Color(0xFF24110A)],
      accent: Color(0xFFFBBF24),
    ),
    _SvipTier(
      code: 'SVIP4',
      title: 'Legend SVIP 4',
      emblem: '🔥',
      requiredPoints: 2000000,
      unlockedCount: 13,
      gradient: [Color(0xFF4F1326), Color(0xFF260912)],
      accent: Color(0xFFFF6B8B),
    ),
    _SvipTier(
      code: 'SVIP5',
      title: 'Emperor SVIP 5',
      emblem: '🐉',
      requiredPoints: 2600000,
      unlockedCount: 15,
      gradient: [Color(0xFF4A180D), Color(0xFF220A05)],
      accent: Color(0xFFFFD580),
    ),
  ];

  static const List<_DressUpItem> _dressUps = [
    _DressUpItem(
      title: 'টেইলাইট',
      emoji: '🏷️',
      detail: 'চ্যাট ও রুমে এক্সক্লুসিভ গ্লোয়িং SVIP ট্যাগ ব্যাজ।',
      minIndex: 0,
    ),
    _DressUpItem(
      title: 'ফ্রেম',
      emoji: '💠',
      detail: 'অ্যানিমেটেড রয়্যাল গোল্ডেন অবতার ফ্রেম।',
      minIndex: 0,
    ),
    _DressUpItem(
      title: 'বাবল',
      emoji: '💬',
      detail: 'ভয়েস রুম চ্যাটে স্পেশাল SVIP চ্যাট বাবল।',
      minIndex: 0,
    ),
    _DressUpItem(
      title: 'প্রবেশপথ',
      emoji: '✨',
      detail: 'যেকোনো রুমে ঢুকলেই রয়্যাল এন্ট্রি ব্যানার অ্যানিমেশন।',
      minIndex: 1,
    ),
    _DressUpItem(
      title: 'যাত্রা',
      emoji: '🏎️',
      detail: 'সুপার কার ও গোল্ডেন জেট রাইড এন্ট্রি ইফেক্ট।',
      minIndex: 2,
    ),
    _DressUpItem(
      title: 'পটভূমি',
      emoji: '🌌',
      detail: 'এক্সক্লুসিভ রয়্যাল রুম থিম ও প্রোফাইল ব্যাকগ্রাউন্ড।',
      minIndex: 3,
    ),
  ];

  static const List<_SvipPerk> _perks = [
    // ব্যক্তিগত (0)
    _SvipPerk(
      title: 'এক্সক্লুসিভ SVIP ইমোজি',
      description: 'রুম এবং ব্যক্তিগত চ্যাটে প্রিমিয়াম অ্যানিমেটেড ইমোজি ব্যবহার করুন।',
      minTier: '≥VIP+',
      minIndex: 0,
      icon: Icons.emoji_emotions_rounded,
      category: 0,
    ),
    _SvipPerk(
      title: 'সোনালী নাম',
      description: 'রুম লিস্ট ও চ্যাটে আপনার নাম উজ্জ্বল সোনালী রঙে দেখাবে।',
      minTier: '≥VIP+',
      minIndex: 0,
      icon: Icons.badge_rounded,
      category: 0,
    ),
    _SvipPerk(
      title: 'SVIP মল',
      description: 'শুধুমাত্র SVIP সদস্যদের জন্য বিশেষ ডিসকাউন্ট ও এক্সক্লুসিভ আইটেম।',
      minTier: '≥SVIP1',
      minIndex: 1,
      icon: Icons.storefront_rounded,
      category: 0,
    ),
    _SvipPerk(
      title: 'সাউন্ডওয়েভ',
      description: 'মাইকে কথা বলার সময় প্রিমিয়াম নিওন সাউন্ডওয়েভ ইফেক্ট।',
      minTier: '≥SVIP2',
      minIndex: 2,
      icon: Icons.graphic_eq_rounded,
      category: 0,
    ),
    _SvipPerk(
      title: 'অ্যান্টি-কিক',
      description: 'রুম থেকে অকারণে কিক বা মিউট হওয়া থেকে বিশেষ সুরক্ষা।',
      minTier: '≥SVIP2',
      minIndex: 2,
      icon: Icons.shield_rounded,
      category: 0,
    ),
    _SvipPerk(
      title: 'ব্যক্তিগত চ্যাটে ছবি',
      description: 'SVIP2+ সদস্যরা ব্যক্তিগত চ্যাটে সরাসরি ছবি পাঠাতে পারবেন!',
      minTier: '≥SVIP2',
      minIndex: 2,
      icon: Icons.image_rounded,
      category: 0,
    ),
    // রুমের সুবিধা (1)
    _SvipPerk(
      title: 'স্পেশাল রুম এন্ট্রি',
      description: 'রুমে প্রবেশ করলে সবার স্ক্রিনে গোল্ডেন ওয়েলকাম ব্যানার দেখাবে।',
      minTier: '≥VIP+',
      minIndex: 0,
      icon: Icons.meeting_room_rounded,
      category: 1,
    ),
    _SvipPerk(
      title: 'রুম লক করুন',
      description: 'পাসওয়ার্ড দিয়ে নিজের প্রাইভেট ভয়েস রুম সুরক্ষিত রাখুন।',
      minTier: '≥SVIP3',
      minIndex: 3,
      icon: Icons.lock_rounded,
      category: 1,
    ),
    _SvipPerk(
      title: 'অদৃশ্যতা (Invisible)',
      description: 'ভিজিটর লিস্টে নাম না দেখিয়েই যেকোনো রুম ও প্রোফাইল দেখুন।',
      minTier: '≥SVIP4',
      minIndex: 4,
      icon: Icons.visibility_off_rounded,
      category: 1,
    ),
    // GIF ও DIY (2)
    _SvipPerk(
      title: 'GIF অবতার',
      description: 'প্রোফাইলে অ্যানিমেটেড GIF ছবি সেট করার সুবিধা।',
      minTier: '≥SVIP2',
      minIndex: 2,
      icon: Icons.gif_box_rounded,
      category: 2,
    ),
    _SvipPerk(
      title: 'GIF ছবির অ্যালবাম',
      description: 'প্রোফাইল অ্যালবামে অ্যানিমেটেড GIF আপলোড করুন।',
      minTier: '≥SVIP4',
      minIndex: 4,
      icon: Icons.photo_library_rounded,
      category: 2,
    ),
    _SvipPerk(
      title: 'DIY রুম ব্যাকগ্রাউন্ড',
      description: 'নিজের পছন্দের ছবি দিয়ে কাস্টম ভয়েস রুম ব্যাকগ্রাউন্ড তৈরি করুন।',
      minTier: '≥SVIP5',
      minIndex: 5,
      icon: Icons.wallpaper_rounded,
      category: 2,
    ),
  ];

  int _selectedTierIdx = 0;
  int _perkCategory = 0; // 0: ব্যক্তিগত, 1: রুমের সুবিধা, 2: GIF ও DIY

  void _showPerkDialog(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: const Color(0xFFFFF8E8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('👑', style: TextStyle(fontSize: 34)),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF23180C),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF5C4B37),
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE0A106),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  child: const Text(
                    'নিশ্চিত',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final authUser = ref.watch(authControllerProvider).user;
    final tier = _tiers[_selectedTierIdx];
    final displayName = authUser?.displayName ?? 'Fun Star User';
    final filteredPerks =
        _perks.where((p) => p.category == _perkCategory).toList();

    return Directionality(
      textDirection: strings.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFF100A18),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF211330),
                Color(0xFF140C1F),
                Color(0xFF0C0714),
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  children: [
                    // 1. Top App Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 6, 12, 4),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: _gold,
                              size: 20,
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'SVIP',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _gold,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'SVIP Rules',
                            onPressed: () => _showPerkDialog(
                              'SVIP নিয়মাবলী',
                              'প্রতি মাসে রিচার্জ ও গিফট অ্যাক্টিভিটির মাধ্যমে SVIP লেভেল আপগ্রেড হয় এবং ৩০ দিন পর্যন্ত সকল এক্সক্লুসিভ সুবিধা সক্রিয় থাকে।',
                            ),
                            icon: const Icon(
                              Icons.help_outline_rounded,
                              color: _gold,
                            ),
                          ),
                          IconButton(
                            tooltip: 'SVIP Store',
                            onPressed: () => context.push(AppRoutes.store),
                            icon: const Icon(
                              Icons.storefront_rounded,
                              color: _gold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 2. Tier Tabs (VIP+ .. SVIP5)
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        scrollDirection: Axis.horizontal,
                        itemCount: _tiers.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final t = _tiers[idx];
                          final selected = idx == _selectedTierIdx;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedTierIdx = idx),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: selected
                                    ? const LinearGradient(
                                        colors: [_gold, _goldDeep],
                                      )
                                    : null,
                                color: selected
                                    ? null
                                    : Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: selected
                                      ? _gold
                                      : _gold.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Text(
                                t.code,
                                style: TextStyle(
                                  color: selected
                                      ? const Color(0xFF1F1406)
                                      : _gold.withValues(alpha: 0.8),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 3. Scrollable Main Content
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                        children: [
                          // Royal SVIP Hero Crest Card
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: tier.gradient,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: _gold.withValues(alpha: 0.65),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: tier.accent.withValues(alpha: 0.25),
                                  blurRadius: 22,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    _Animated3dSvipEmblem(
                                      emblem: tier.emblem,
                                      accent: tier.accent,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tier.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: _gold,
                                              fontSize: 21,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '$displayName • এখনও পাওয়া যায়নি',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.8),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          GestureDetector(
                                            onTap: () =>
                                                context.push(AppRoutes.diamondStore),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [_gold, _goldDeep],
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: _gold.withValues(alpha: 0.4),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: const Text(
                                                '✨ আপগ্রেড করুন',
                                                style: TextStyle(
                                                  color: Color(0xFF1F1406),
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: 0.08,
                                    minHeight: 6,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.14),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      _gold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '0 / ${tier.requiredPoints}',
                                      style: TextStyle(
                                        color: _gold.withValues(alpha: 0.9),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      'SVIP-তে আপগ্রেড করে এক্সক্লুসিভ সুবিধা নিন',
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.68),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Exclusive Dress-Up Section
                          const _GoldSectionTitle(title: 'এক্সক্লুসিভ ড্রেস-আপ'),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _dressUps.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.96,
                            ),
                            itemBuilder: (_, idx) {
                              final item = _dressUps[idx];
                              final unlocked =
                                  _selectedTierIdx >= item.minIndex;
                              return InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => _showPerkDialog(
                                  '${item.emoji} ${item.title}',
                                  item.detail,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1D122E),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: unlocked
                                          ? _gold.withValues(alpha: 0.55)
                                          : Colors.white12,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        unlocked ? item.emoji : '🔒',
                                        style: const TextStyle(fontSize: 28),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          color: unlocked
                                              ? _gold
                                              : Colors.white54,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 22),

                          // SVIP Privileges Section
                          _GoldSectionTitle(
                            title: 'SVIP সুবিধা (${tier.unlockedCount}/15)',
                          ),
                          const SizedBox(height: 12),

                          // Category Pills: ব্যক্তিগত | রুমের সুবিধা | GIF ও DIY
                          Row(
                            children: [
                              for (final (i, label) in [
                                (0, 'ব্যক্তিগত'),
                                (1, 'রুমের সুবিধা'),
                                (2, 'GIF ও DIY'),
                              ])
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _perkCategory = i),
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: _perkCategory == i
                                            ? const LinearGradient(
                                                colors: [_gold, _goldDeep],
                                              )
                                            : null,
                                        color: _perkCategory == i
                                            ? null
                                            : Colors.white
                                                .withValues(alpha: 0.06),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        label,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _perkCategory == i
                                              ? const Color(0xFF1F1406)
                                              : Colors.white70,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Privileges Grid
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF191029),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: _gold.withValues(alpha: 0.3),
                              ),
                            ),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredPerks.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 10,
                                childAspectRatio: 0.85,
                              ),
                              itemBuilder: (_, idx) {
                                final perk = filteredPerks[idx];
                                final unlocked =
                                    _selectedTierIdx >= perk.minIndex;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => _showPerkDialog(
                                    perk.title,
                                    perk.description,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 54,
                                        height: 54,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: unlocked
                                              ? const LinearGradient(
                                                  colors: [
                                                    Color(0xFF4A2B6B),
                                                    Color(0xFF28163D),
                                                  ],
                                                )
                                              : null,
                                          color: unlocked
                                              ? null
                                              : Colors.white
                                                  .withValues(alpha: 0.05),
                                          border: Border.all(
                                            color: unlocked
                                                ? _gold
                                                : Colors.white24,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Icon(
                                          perk.icon,
                                          color: unlocked
                                              ? _gold
                                              : Colors.white38,
                                          size: 26,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        perk.title,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: unlocked
                                              ? Colors.white
                                              : Colors.white54,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        perk.minTier,
                                        style: TextStyle(
                                          color: unlocked
                                              ? _gold
                                              : Colors.white38,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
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

                    // 4. Sticky Bottom Upgrade Bar
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A102B),
                        border: Border(
                          top: BorderSide(color: _gold.withValues(alpha: 0.35)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '⏱ ${tier.code} আপগ্রেড টার্গেট',
                                  style: const TextStyle(
                                    color: _gold,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'প্রয়োজন: 💎 ${tier.requiredPoints}',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push(AppRoutes.wallet),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFFE082), Color(0xFFE0A106)],
                                ),
                                borderRadius: BorderRadius.circular(99),
                                boxShadow: [
                                  BoxShadow(
                                    color: _gold.withValues(alpha: 0.35),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: const Text(
                                'রিচার্জ করুন',
                                style: TextStyle(
                                  color: Color(0xFF231604),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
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
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldSectionTitle extends StatelessWidget {
  const _GoldSectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 1.5,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Color(0xFFFFD580)],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFFFD580),
            fontSize: 15.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 32,
          height: 1.5,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFD580), Colors.transparent],
            ),
          ),
        ),
      ],
    );
  }
}

/// 3D Dynamic Floating Metallic Gold Medallion Emblem for SVIP Tiers.
class _Animated3dSvipEmblem extends StatefulWidget {
  const _Animated3dSvipEmblem({
    required this.emblem,
    required this.accent,
  });

  final String emblem;
  final Color accent;

  @override
  State<_Animated3dSvipEmblem> createState() => _Animated3dSvipEmblemState();
}

class _Animated3dSvipEmblemState extends State<_Animated3dSvipEmblem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final v = Curves.easeInOut.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, -3 + v * 6),
          child: Transform.scale(
            scale: 0.96 + v * 0.08,
            child: child,
          ),
        );
      },
      child: Container(
        width: 68,
        height: 68,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF3C4),
              Color(0xFFF59E0B),
              Color(0xFF92400E),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: widget.accent.withValues(alpha: 0.5),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.35),
              colors: [
                widget.accent.withValues(alpha: 0.55),
                const Color(0xFF1A0B3B),
              ],
            ),
          ),
          child: Text(
            widget.emblem,
            style: const TextStyle(fontSize: 32),
          ),
        ),
      ),
    );
  }
}

