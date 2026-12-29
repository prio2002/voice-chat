/// Full social profile data for each Fun Star user.
class UserProfileModel {
  const UserProfileModel({
    required this.userId,
    required this.numericId,
    required this.displayName,
    required this.username,
    this.bio = '',
    this.countryCode = 'BD',
    this.followingCount = 0,
    this.followersCount = 0,
    this.likesCount = 0,
    this.visitorsCount = 0,
    this.wealthLevel = 0,
    this.charmLevel = 0,
    this.beansBalance = 0,
    this.diamondsBalance = 0,
    this.svipRechargeTarget = 100000,
  });

  final String userId;
  final String numericId;
  final String displayName;
  final String username;
  final String bio;
  final String countryCode;
  final int followingCount;
  final int followersCount;
  final int likesCount;
  final int visitorsCount;
  final int wealthLevel;
  final int charmLevel;
  final int beansBalance;
  final int diamondsBalance;
  final int svipRechargeTarget;

  /// Calculates profile completion percentage (e.g. 50%, 75%, 100%).
  int get completionPercent {
    var score = 25; // Account created
    if (displayName.trim().isNotEmpty) score += 25;
    if (bio.trim().isNotEmpty) score += 25;
    if (countryCode.trim().isNotEmpty) score += 25;
    return score.clamp(0, 100);
  }

  /// Deterministically generates an 8-digit numeric ID from a user UUID.
  static String numericIdFromUserId(String userId) {
    final hash = userId.codeUnits.fold<int>(0, (acc, c) => (acc * 31 + c) & 0x7fffffff);
    final eightDigits = 10000000 + (hash % 89999999);
    return eightDigits.toString();
  }

  UserProfileModel copyWith({
    String? displayName,
    String? bio,
    String? countryCode,
    int? followingCount,
    int? followersCount,
    int? likesCount,
    int? visitorsCount,
    int? wealthLevel,
    int? charmLevel,
    int? beansBalance,
    int? diamondsBalance,
  }) {
    return UserProfileModel(
      userId: userId,
      numericId: numericId,
      displayName: displayName ?? this.displayName,
      username: username,
      bio: bio ?? this.bio,
      countryCode: countryCode ?? this.countryCode,
      followingCount: followingCount ?? this.followingCount,
      followersCount: followersCount ?? this.followersCount,
      likesCount: likesCount ?? this.likesCount,
      visitorsCount: visitorsCount ?? this.visitorsCount,
      wealthLevel: wealthLevel ?? this.wealthLevel,
      charmLevel: charmLevel ?? this.charmLevel,
      beansBalance: beansBalance ?? this.beansBalance,
      diamondsBalance: diamondsBalance ?? this.diamondsBalance,
      svipRechargeTarget: svipRechargeTarget,
    );
  }
}
