import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Immutable snapshot of a user's 7-day Daily Reward check-in progress.
class DailyRewardStatus {
  const DailyRewardStatus({
    required this.claimedDays,
    required this.lastClaimDate,
    required this.totalCoinsEarned,
  });

  /// Number of days claimed in the current 7-day cycle (0..7).
  final int claimedDays;

  /// ISO calendar date string `YYYY-MM-DD` of the most recent claim, or null.
  final String? lastClaimDate;

  /// Cumulative bonus coins earned from daily check-ins.
  final int totalCoinsEarned;

  bool isClaimedToday(DateTime now) {
    return lastClaimDate == DailyRewardService.dateKey(now);
  }

  /// The 1-indexed day (1..7) that is currently active/next to claim.
  int activeDay(DateTime now) {
    if (isClaimedToday(now)) {
      return claimedDays.clamp(1, 7);
    }
    return (claimedDays % 7) + 1;
  }

  Map<String, dynamic> toJson() => {
        'claimedDays': claimedDays,
        'lastClaimDate': lastClaimDate,
        'totalCoinsEarned': totalCoinsEarned,
      };

  factory DailyRewardStatus.fromJson(Map<String, dynamic> json) {
    return DailyRewardStatus(
      claimedDays: (json['claimedDays'] as int?) ?? 0,
      lastClaimDate: json['lastClaimDate'] as String?,
      totalCoinsEarned: (json['totalCoinsEarned'] as int?) ?? 0,
    );
  }
}

/// Reward definition for each of the 7 daily check-in days.
class DailyRewardItem {
  const DailyRewardItem({
    required this.day,
    required this.coins,
    this.bonusLabel,
    this.rewardSummary,
  });

  final int day;
  final int coins;
  final String? bonusLabel;
  final String? rewardSummary;
}

/// Persists 7-day Daily Reward check-in progress per user in [SharedPreferences].
abstract final class DailyRewardService {
  static const String _keyPrefix = 'funmela_daily_reward_v1_';

  static const List<DailyRewardItem> schedule = [
    DailyRewardItem(
      day: 1,
      coins: 6000,
      rewardSummary: '6,000 Coins',
    ),
    DailyRewardItem(
      day: 2,
      coins: 6000,
      rewardSummary: '6,000 Coins',
    ),
    DailyRewardItem(
      day: 3,
      coins: 0,
      bonusLabel: 'x1 Day',
      rewardSummary: 'Royal Gold Avatar Frame (1 Day)',
    ),
    DailyRewardItem(
      day: 4,
      coins: 12000,
      rewardSummary: '12,000 Coins',
    ),
    DailyRewardItem(
      day: 5,
      coins: 12000,
      bonusLabel: 'x1 Day',
      rewardSummary: '12,000 Coins + Neon Superbike (1 Day)',
    ),
    DailyRewardItem(
      day: 6,
      coins: 12000,
      bonusLabel: 'x3 Days',
      rewardSummary: '12,000 Coins + Sunset Room Wallpaper (3 Days)',
    ),
    DailyRewardItem(
      day: 7,
      coins: 18000,
      bonusLabel: 'x3 Days',
      rewardSummary:
          '18,000 Coins + Super Fans Frame + Supercar Ride (3 Days)',
    ),
  ];

  static String dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static Future<DailyRewardStatus> load(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_keyPrefix$userId');
      if (raw == null || raw.isEmpty) {
        return const DailyRewardStatus(
          claimedDays: 0,
          lastClaimDate: null,
          totalCoinsEarned: 0,
        );
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const DailyRewardStatus(
          claimedDays: 0,
          lastClaimDate: null,
          totalCoinsEarned: 0,
        );
      }
      return DailyRewardStatus.fromJson(decoded);
    } catch (_) {
      return const DailyRewardStatus(
        claimedDays: 0,
        lastClaimDate: null,
        totalCoinsEarned: 0,
      );
    }
  }

  /// Claims today's reward if not already claimed today and persists the new streak.
  static Future<({DailyRewardStatus status, DailyRewardItem? claimed})>
      claimToday(String userId, {DateTime? now}) async {
    final currentNow = now ?? DateTime.now();
    final current = await load(userId);
    if (current.isClaimedToday(currentNow)) {
      return (status: current, claimed: null);
    }

    final nextDay = (current.claimedDays % 7) + 1;
    final item = schedule[nextDay - 1];
    final updated = DailyRewardStatus(
      claimedDays: nextDay,
      lastClaimDate: dateKey(currentNow),
      totalCoinsEarned: current.totalCoinsEarned + item.coins,
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_keyPrefix$userId', jsonEncode(updated.toJson()));
    } catch (_) {
      // Safely ignore in headless test environments.
    }

    return (status: updated, claimed: item);
  }
}
