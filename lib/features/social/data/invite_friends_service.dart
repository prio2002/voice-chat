import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InviteMilestone {
  const InviteMilestone({
    required this.id,
    required this.requiredInvites,
    required this.rewardDiamonds,
    required this.titleBn,
    required this.bonusTag,
  });

  final String id;
  final int requiredInvites;
  final int rewardDiamonds;
  final String titleBn;
  final String bonusTag;
}

const List<InviteMilestone> kInviteMilestones = [
  InviteMilestone(
    id: 'm1',
    requiredInvites: 1,
    rewardDiamonds: 200,
    titleBn: '১ জন বন্ধু ইনভাইট',
    bonusTag: '+200 💎',
  ),
  InviteMilestone(
    id: 'm3',
    requiredInvites: 3,
    rewardDiamonds: 800,
    titleBn: '৩ জন বন্ধু ইনভাইট',
    bonusTag: '+800 💎',
  ),
  InviteMilestone(
    id: 'm5',
    requiredInvites: 5,
    rewardDiamonds: 1500,
    titleBn: '৫ জন বন্ধু ইনভাইট',
    bonusTag: '+1,500 💎 + Frame',
  ),
  InviteMilestone(
    id: 'm10',
    requiredInvites: 10,
    rewardDiamonds: 5000,
    titleBn: '১০ জন বন্ধু ইনভাইট',
    bonusTag: '+5,000 💎 + VIP Badge',
  ),
];

class InviteRecord {
  const InviteRecord({
    required this.friendName,
    required this.joinedDate,
    required this.rewardDiamonds,
  });

  final String friendName;
  final String joinedDate;
  final int rewardDiamonds;

  Map<String, dynamic> toJson() => {
        'friendName': friendName,
        'joinedDate': joinedDate,
        'rewardDiamonds': rewardDiamonds,
      };

  factory InviteRecord.fromJson(Map<String, dynamic> json) => InviteRecord(
        friendName: (json['friendName'] ?? '') as String,
        joinedDate: (json['joinedDate'] ?? '') as String,
        rewardDiamonds: (json['rewardDiamonds'] ?? 0) as int,
      );
}

class InviteFriendsState {
  const InviteFriendsState({
    required this.inviteCode,
    required this.inviteLink,
    this.invitedFriends = const [],
    this.earnedDiamonds = 0,
    this.claimedMilestoneIds = const [],
    this.appliedReferrerCode,
  });

  final String inviteCode;
  final String inviteLink;
  final List<InviteRecord> invitedFriends;
  final int earnedDiamonds;
  final List<String> claimedMilestoneIds;
  final String? appliedReferrerCode;

  int get invitedCount => invitedFriends.length;

  InviteFriendsState copyWith({
    String? inviteCode,
    String? inviteLink,
    List<InviteRecord>? invitedFriends,
    int? earnedDiamonds,
    List<String>? claimedMilestoneIds,
    String? appliedReferrerCode,
  }) {
    return InviteFriendsState(
      inviteCode: inviteCode ?? this.inviteCode,
      inviteLink: inviteLink ?? this.inviteLink,
      invitedFriends: invitedFriends ?? this.invitedFriends,
      earnedDiamonds: earnedDiamonds ?? this.earnedDiamonds,
      claimedMilestoneIds: claimedMilestoneIds ?? this.claimedMilestoneIds,
      appliedReferrerCode: appliedReferrerCode ?? this.appliedReferrerCode,
    );
  }
}

class InviteFriendsNotifier extends Notifier<InviteFriendsState> {
  InviteFriendsNotifier({this.overrideNumericId});

  final String? overrideNumericId;
  late String _storageKey;

  static String buildCode(String numericId) {
    final cleaned = numericId.replaceAll(RegExp(r'[^0-9A-Za-z]'), '');
    final suffix = cleaned.isEmpty ? '1001' : cleaned;
    return 'FM$suffix';
  }

  @override
  InviteFriendsState build() {
    final numericId = overrideNumericId ?? '66099951';
    _storageKey = 'funmela_invite_friends_$numericId';
    final code = buildCode(numericId);
    Future<void>.microtask(_load);
    return InviteFriendsState(
      inviteCode: code,
      inviteLink: 'https://funmela.app/invite/$code',
    );
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final listRaw = (map['invitedFriends'] as List<dynamic>? ?? []);
      final friends = listRaw
          .whereType<Map<String, dynamic>>()
          .map(InviteRecord.fromJson)
          .toList();
      final claimed = (map['claimedMilestoneIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
      state = state.copyWith(
        invitedFriends: friends,
        earnedDiamonds: (map['earnedDiamonds'] ?? 0) as int,
        claimedMilestoneIds: claimed,
        appliedReferrerCode: map['appliedReferrerCode'] as String?,
      );
    } catch (_) {
      // Ignore corrupt cache
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'invitedFriends': state.invitedFriends.map((e) => e.toJson()).toList(),
        'earnedDiamonds': state.earnedDiamonds,
        'claimedMilestoneIds': state.claimedMilestoneIds,
        'appliedReferrerCode': state.appliedReferrerCode,
      }),
    );
  }

  /// Apply a friend's referral code once to receive +200 Diamonds welcome bonus.
  Future<({bool ok, String message, int bonusDiamonds})> applyReferrerCode(
    String rawCode,
  ) async {
    final code = rawCode.trim().toUpperCase();
    if (code.length < 4) {
      return (
        ok: false,
        message: 'সঠিক ইনভাইট কোড লিখুন (যেমন: FM1001)',
        bonusDiamonds: 0,
      );
    }
    if (state.appliedReferrerCode != null) {
      return (
        ok: false,
        message: 'আপনি ইতিমধ্যেই একটি ইনভাইট কোড ব্যবহার করেছেন!',
        bonusDiamonds: 0,
      );
    }
    if (code == state.inviteCode.toUpperCase()) {
      return (
        ok: false,
        message: 'নিজের ইনভাইট কোড নিজে ব্যবহার করা যাবে না।',
        bonusDiamonds: 0,
      );
    }

    const bonus = 200;
    state = state.copyWith(
      appliedReferrerCode: code,
      earnedDiamonds: state.earnedDiamonds + bonus,
    );
    await _save();
    return (
      ok: true,
      message: 'অভিনন্দন! $code কোড সফলভাবে যুক্ত হয়েছে (+200 💎 বোনাস)!',
      bonusDiamonds: bonus,
    );
  }

  /// Claim an unlocked milestone bonus once.
  Future<({bool ok, String message, int rewardDiamonds})> claimMilestone(
    InviteMilestone milestone,
  ) async {
    if (state.claimedMilestoneIds.contains(milestone.id)) {
      return (
        ok: false,
        message: 'এই রিওয়ার্ডটি ইতিমধ্যেই ক্লেইম করা হয়েছে।',
        rewardDiamonds: 0,
      );
    }
    if (state.invitedCount < milestone.requiredInvites) {
      return (
        ok: false,
        message: 'আরও ${milestone.requiredInvites - state.invitedCount} জন বন্ধু ইনভাইট করুন।',
        rewardDiamonds: 0,
      );
    }

    state = state.copyWith(
      claimedMilestoneIds: [...state.claimedMilestoneIds, milestone.id],
      earnedDiamonds: state.earnedDiamonds + milestone.rewardDiamonds,
    );
    await _save();
    return (
      ok: true,
      message: '${milestone.titleBn} রিওয়ার্ড ক্লেইম হয়েছে (+${milestone.rewardDiamonds} 💎)!',
      rewardDiamonds: milestone.rewardDiamonds,
    );
  }
}

final inviteFriendsProvider = NotifierProvider.family<
    InviteFriendsNotifier, InviteFriendsState, String>(
  (numericId) => InviteFriendsNotifier(overrideNumericId: numericId),
);
