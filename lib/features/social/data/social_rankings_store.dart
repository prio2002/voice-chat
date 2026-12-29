import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final List<Color> gradientColors;
  final IconData icon;
  final String? imageUrl;
}

/// Fetches active promotional banners from Supabase `promotional_banners`
/// (controlled by the Super Admin Panel), falling back to clean Fun Star
/// system announcement slides when offline.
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
  [Color(0xFF0F766E), Color(0xFF0EA5E9), Color(0xFF6366F1)],
  [Color(0xFF9D174D), Color(0xFFEC4899), Color(0xFFF97316)],
];

const List<PromoBannerItem> defaultFunStarBanners = [
  PromoBannerItem(
    id: 'fm-banner-1',
    title: 'FUNMELA GRAND LAUNCH',
    subtitle: 'রুম তৈরি করুন • বন্ধুদের সাথে লাইভ ভয়েস আড্ডা দিন',
    tag: 'ADMIN BANNER',
    gradientColors: [Color(0xFF3B0764), Color(0xFF7C3AED), Color(0xFFF59E0B)],
    icon: Icons.auto_awesome_rounded,
  ),
  PromoBannerItem(
    id: 'fm-banner-2',
    title: 'WEEKLY FAMILY HONOR',
    subtitle: 'আপনার ফ্যামিলি তৈরি করুন এবং টপ ১ রিওয়ার্ড জিতুন',
    tag: 'FAMILY EVENT',
    gradientColors: [Color(0xFF0F172A), Color(0xFF2563EB), Color(0xFF06B6D4)],
    icon: Icons.groups_rounded,
  ),
  PromoBannerItem(
    id: 'fm-banner-3',
    title: 'FRIEND & CP STAR EVENT',
    subtitle: 'বেস্ট ফ্রেন্ড বা সিপি ইনভাইট করে স্পেশাল ব্যাজ অর্জন করুন',
    tag: 'CP STAR',
    gradientColors: [Color(0xFF701A75), Color(0xFFDB2777), Color(0xFFF59E0B)],
    icon: Icons.favorite_rounded,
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

/// Persists real user-created Families & CP/Friend pairs locally (starts empty, zero demo data).
class SocialRankingsController extends Notifier<SocialRankingsState> {
  static const String _familiesKey = 'funmela_families_v1';
  static const String _cpPairsKey = 'funmela_cp_pairs_v1';

  @override
  SocialRankingsState build() {
    Future.microtask(_load);
    return const SocialRankingsState();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final famRaw = prefs.getString(_familiesKey);
      final cpRaw = prefs.getString(_cpPairsKey);

      final families = famRaw != null && famRaw.isNotEmpty
          ? (jsonDecode(famRaw) as List)
              .whereType<Map<String, dynamic>>()
              .map(FamilyClubItem.fromJson)
              .toList()
          : const <FamilyClubItem>[];

      final cpPairs = cpRaw != null && cpRaw.isNotEmpty
          ? (jsonDecode(cpRaw) as List)
              .whereType<Map<String, dynamic>>()
              .map(CpPairItem.fromJson)
              .toList()
          : const <CpPairItem>[];

      state = SocialRankingsState(families: families, cpPairs: cpPairs);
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
