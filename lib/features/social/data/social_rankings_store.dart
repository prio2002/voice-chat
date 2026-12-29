import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/demo_showcase_config.dart';
import '../../../core/services/supabase_service.dart';

/// Promotional banner model controlled from the Fun Star Admin Panel
/// (`promotional_banners` table in Supabase when connected).
class PromoBannerItem {
  const PromoBannerItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.gradientColors,
    required this.icon,
    this.imageUrl,
    this.assetImage,
    this.scheduleText,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final List<Color> gradientColors;
  final IconData icon;
  final String? imageUrl;
  final String? assetImage;
  final String? scheduleText;
}

/// Fetches active promotional banners from Supabase `promotional_banners`
/// (controlled by the Super Admin Panel), falling back to 6 illustrated
/// Fun Star promotional event banners.
final homePromoBannersProvider =
    FutureProvider<List<PromoBannerItem>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) {
    try {
      final rows = await client
          .from('promotional_banners')
          .select('id, title, subtitle, tag, image_url')
          .eq('is_active', true)
          .order('display_order', ascending: true)
          .limit(8);
      final list = (rows as List).whereType<Map<String, dynamic>>().toList();
      if (list.isNotEmpty) {
        return [
          for (var i = 0; i < list.length; i++)
            PromoBannerItem(
              id: list[i]['id']?.toString() ?? 'banner-$i',
              title: (list[i]['title'] as String?) ?? 'Fun Star Event',
              subtitle: (list[i]['subtitle'] as String?) ?? '',
              tag: (list[i]['tag'] as String?) ?? 'EVENT',
              imageUrl: list[i]['image_url'] as String?,
              gradientColors: _defaultGradients[i % _defaultGradients.length],
              icon: Icons.campaign_rounded,
            ),
        ];
      }
    } catch (_) {
      // Fallback to default Fun Star system banners when table not configured yet.
    }
  }
  return defaultFunStarBanners;
});

const List<List<Color>> _defaultGradients = [
  [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFF59E0B)],
  [Color(0xFF064E3B), Color(0xFF059669), Color(0xFFF59E0B)],
  [Color(0xFF701A75), Color(0xFFDB2777), Color(0xFFF472B6)],
  [Color(0xFF0F172A), Color(0xFF2563EB), Color(0xFF06B6D4)],
  [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFF06B6D4)],
  [Color(0xFF3B0764), Color(0xFF6D28D9), Color(0xFF0EA5E9)],
];

const List<PromoBannerItem> defaultFunStarBanners = [
  PromoBannerItem(
    id: 'fs-banner-1',
    title: 'HUGE CASH\nREWARDS!',
    subtitle: 'টপ র‍্যাঙ্ক ও গিফট ইভেন্টে জিতুন মেগা রিওয়ার্ড',
    tag: 'GRAND EVENT',
    scheduleText: '28/12 20:00 - 31/12 19:59',
    assetImage: 'assets/images/ui/banner_cash_rewards.jpg',
    gradientColors: [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFD946EF)],
    icon: Icons.auto_awesome_rounded,
  ),
  PromoBannerItem(
    id: 'fs-banner-2',
    title: 'ROYAL VIP\nCROWN CLUB',
    subtitle: 'এক্সক্লুসিভ গোল্ডেন লায়ন ফ্রেম ও ডায়মন্ড বোনাস',
    tag: 'VIP EVENT',
    scheduleText: 'LIVE NOW • FUN STAR VIP',
    assetImage: 'assets/images/ui/banner_vip_royal.jpg',
    gradientColors: [Color(0xFF064E3B), Color(0xFF0F766E), Color(0xFFF59E0B)],
    icon: Icons.workspace_premium_rounded,
  ),
  PromoBannerItem(
    id: 'fs-banner-3',
    title: 'COUPLE STARS\nCARNIVAL',
    subtitle: 'জিতুন পিঙ্ক অ্যাঞ্জেল উইংস ও গোল্ডেন সিপি রিং',
    tag: 'COUPLE STARS',
    scheduleText: 'WEEKLY TOP 1-3 REWARDS',
    assetImage: 'assets/images/ui/banner_couple_stars.jpg',
    gradientColors: [Color(0xFF701A75), Color(0xFFDB2777), Color(0xFFF472B6)],
    icon: Icons.favorite_rounded,
  ),
  PromoBannerItem(
    id: 'fs-banner-4',
    title: 'WEEKLY\nFAMILY HONOR',
    subtitle: 'আপনার ফ্যামিলি তৈরি করুন এবং টপ ১ শিল্ড জিতুন',
    tag: 'FAMILY HONOR',
    scheduleText: 'EVERY MONDAY RESET',
    assetImage: 'assets/images/ui/banner_family_honor.jpg',
    gradientColors: [Color(0xFF0F172A), Color(0xFF2563EB), Color(0xFF06B6D4)],
    icon: Icons.groups_rounded,
  ),
  PromoBannerItem(
    id: 'fs-banner-5',
    title: 'LUDO MEGA\nTOURNAMENT',
    subtitle: '৪ প্লেয়ার লুডু খেলুন ও ডায়মন্ড ট্রফি জিতুন',
    tag: 'LUDO CUP',
    scheduleText: 'DAILY PRIZE POOL 500K',
    assetImage: 'assets/images/ui/banner_ludo_tournament.jpg',
    gradientColors: [Color(0xFF1E1B4B), Color(0xFF4F46E5), Color(0xFF06B6D4)],
    icon: Icons.casino_rounded,
  ),
  PromoBannerItem(
    id: 'fs-banner-6',
    title: 'LIVE MUSIC\n& PARTY NIGHT',
    subtitle: 'নন-স্টপ ভয়েস আড্ডা, গান ও ডিজে লাইভ রুম',
    tag: 'LIVE PARTY',
    scheduleText: 'TONIGHT 21:00 BD TIME',
    assetImage: 'assets/images/ui/banner_music_party.jpg',
    gradientColors: [Color(0xFF3B0764), Color(0xFF6D28D9), Color(0xFF0EA5E9)],
    icon: Icons.headphones_rounded,
  ),
];

/// A real user-created Family in Family Honor.
class FamilyClubItem {
  const FamilyClubItem({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.motto,
    required this.score,
    required this.memberCount,
  });

  final String id;
  final String name;
  final String ownerName;
  final String motto;
  final int score;
  final int memberCount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ownerName': ownerName,
        'motto': motto,
        'score': score,
        'memberCount': memberCount,
      };

  factory FamilyClubItem.fromJson(Map<String, dynamic> json) {
    return FamilyClubItem(
      id: (json['id'] as String?) ?? 'fam-1',
      name: (json['name'] as String?) ?? 'Family',
      ownerName: (json['ownerName'] as String?) ?? 'Host',
      motto: (json['motto'] as String?) ?? '',
      score: (json['score'] as int?) ?? 0,
      memberCount: (json['memberCount'] as int?) ?? 1,
    );
  }
}

/// A real user-created CP / Friend Star pair.
class CpPairItem {
  const CpPairItem({
    required this.id,
    required this.userA,
    required this.userB,
    required this.score,
  });

  final String id;
  final String userA;
  final String userB;
  final int score;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userA': userA,
        'userB': userB,
        'score': score,
      };

  factory CpPairItem.fromJson(Map<String, dynamic> json) {
    return CpPairItem(
      id: (json['id'] as String?) ?? 'cp-1',
      userA: (json['userA'] as String?) ?? 'User A',
      userB: (json['userB'] as String?) ?? 'User B',
      score: (json['score'] as int?) ?? 0,
    );
  }
}

class SocialRankingsState {
  const SocialRankingsState({
    this.families = const [],
    this.cpPairs = const [],
  });

  final List<FamilyClubItem> families;
  final List<CpPairItem> cpPairs;

  SocialRankingsState copyWith({
    List<FamilyClubItem>? families,
    List<CpPairItem>? cpPairs,
  }) {
    return SocialRankingsState(
      families: families ?? this.families,
      cpPairs: cpPairs ?? this.cpPairs,
    );
  }
}

/// Showcase families for Family Honor when [kEnableShowcaseDemoData] is enabled.
const List<FamilyClubItem> showcaseDemoFamilies = [
  FamilyClubItem(
    id: 'demo-fam-1',
    name: 'ROYAL BENGAL',
    ownerName: 'Rafi Hasan',
    motto: 'Fun Star No.1 Royal Esports & Voice Squad',
    score: 982400,
    memberCount: 48,
  ),
  FamilyClubItem(
    id: 'demo-fam-2',
    name: 'FUN STAR LEGENDS',
    ownerName: 'Nadia Islam',
    motto: 'Music, Party & Non-Stop Crown Battles',
    score: 745200,
    memberCount: 44,
  ),
  FamilyClubItem(
    id: 'demo-fam-3',
    name: 'DHAKA WARRIORS',
    ownerName: 'Tanvir Ahmed',
    motto: 'United Voice • Unstoppable Honor',
    score: 618900,
    memberCount: 39,
  ),
  FamilyClubItem(
    id: 'demo-fam-4',
    name: 'GOLDEN EAGLES',
    ownerName: 'Sadia Noor',
    motto: 'Soaring High Every Weekly Reset',
    score: 490500,
    memberCount: 35,
  ),
  FamilyClubItem(
    id: 'demo-fam-5',
    name: 'NIGHT OWLS BD',
    ownerName: 'Mehedi Hasan',
    motto: 'Late Night Adda & Ludo Champions',
    score: 384000,
    memberCount: 31,
  ),
  FamilyClubItem(
    id: 'demo-fam-6',
    name: 'STARLIGHT SQUAD',
    ownerName: 'Zara Khan',
    motto: 'Shine Bright Together',
    score: 295600,
    memberCount: 28,
  ),
  FamilyClubItem(
    id: 'demo-fam-7',
    name: 'CROWN DYNASTY',
    ownerName: 'Arif Chowdhury',
    motto: 'Legacy of Kings & Queens',
    score: 210400,
    memberCount: 24,
  ),
  FamilyClubItem(
    id: 'demo-fam-8',
    name: 'PHOENIX CLUB',
    ownerName: 'Siam Rahman',
    motto: 'Rising Stronger Every Week',
    score: 158900,
    memberCount: 19,
  ),
];

/// Showcase couples for Couple Stars when [kEnableShowcaseDemoData] is enabled.
const List<CpPairItem> showcaseDemoCouples = [
  CpPairItem(
    id: 'demo-cp-1',
    userA: '🇧🇩KING',
    userB: 'QUEEN🇧🇩',
    score: 81320,
  ),
  CpPairItem(
    id: 'demo-cp-2',
    userA: 'Rafi Hasan',
    userB: 'Nadia Islam',
    score: 34160,
  ),
  CpPairItem(
    id: 'demo-cp-3',
    userA: 'Tanvir',
    userB: 'Sadia 🌸',
    score: 11990,
  ),
  CpPairItem(
    id: 'demo-cp-4',
    userA: 'The Boss',
    userB: 'Zara Queen',
    score: 3160,
  ),
  CpPairItem(
    id: 'demo-cp-5',
    userA: 'Mehedi',
    userB: 'Tisha',
    score: 1256,
  ),
  CpPairItem(
    id: 'demo-cp-6',
    userA: 'Arif',
    userB: 'Meher',
    score: 840,
  ),
];

/// Persists real user-created Families & Couple Stars pairs locally,
/// optionally seeded with showcase demo data when [kEnableShowcaseDemoData] is true.
class SocialRankingsController extends Notifier<SocialRankingsState> {
  static const String _familiesKey = 'funmela_families_v1';
  static const String _cpPairsKey = 'funmela_cp_pairs_v1';

  @override
  SocialRankingsState build() {
    Future.microtask(_load);
    if (kEnableShowcaseDemoData) {
      return const SocialRankingsState(
        families: showcaseDemoFamilies,
        cpPairs: showcaseDemoCouples,
      );
    }
    return const SocialRankingsState();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final famRaw = prefs.getString(_familiesKey);
      final cpRaw = prefs.getString(_cpPairsKey);

      final savedFamilies = famRaw != null && famRaw.isNotEmpty
          ? (jsonDecode(famRaw) as List)
              .whereType<Map<String, dynamic>>()
              .map(FamilyClubItem.fromJson)
              .toList()
          : const <FamilyClubItem>[];

      final savedPairs = cpRaw != null && cpRaw.isNotEmpty
          ? (jsonDecode(cpRaw) as List)
              .whereType<Map<String, dynamic>>()
              .map(CpPairItem.fromJson)
              .toList()
          : const <CpPairItem>[];

      if (kEnableShowcaseDemoData) {
        final famIds = savedFamilies.map((f) => f.id).toSet();
        final cpIds = savedPairs.map((c) => c.id).toSet();
        state = SocialRankingsState(
          families: [
            ...savedFamilies,
            ...showcaseDemoFamilies.where((f) => !famIds.contains(f.id)),
          ],
          cpPairs: [
            ...savedPairs,
            ...showcaseDemoCouples.where((c) => !cpIds.contains(c.id)),
          ],
        );
      } else {
        state = SocialRankingsState(families: savedFamilies, cpPairs: savedPairs);
      }
    } catch (_) {}
  }

  Future<void> createFamily({
    required String name,
    required String ownerName,
    String motto = '',
  }) async {
    final item = FamilyClubItem(
      id: 'fam-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      ownerName: ownerName,
      motto: motto.trim(),
      score: 0,
      memberCount: 1,
    );
    final updated = [item, ...state.families];
    state = state.copyWith(families: updated);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _familiesKey,
        jsonEncode(updated.map((f) => f.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> addCpPair({
    required String userA,
    required String userB,
  }) async {
    final item = CpPairItem(
      id: 'cp-${DateTime.now().millisecondsSinceEpoch}',
      userA: userA,
      userB: userB,
      score: 0,
    );
    final updated = [item, ...state.cpPairs];
    state = state.copyWith(cpPairs: updated);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _cpPairsKey,
        jsonEncode(updated.map((p) => p.toJson()).toList()),
      );
    } catch (_) {}
  }
}

final socialRankingsProvider =
    NotifierProvider<SocialRankingsController, SocialRankingsState>(
  SocialRankingsController.new,
);
