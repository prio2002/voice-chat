import 'package:flutter_test/flutter_test.dart';
import 'package:my_voice/features/tasks/data/daily_reward_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('tracks 7-day check-in streak and prevents duplicate same-day claims',
      () async {
    SharedPreferences.setMockInitialValues({});
    const userId = 'test-user-1';
    final day1 = DateTime(2026, 12, 26);

    // Day 1: unclaimed initially
    final initial = await DailyRewardService.load(userId);
    expect(initial.claimedDays, 0);
    expect(initial.isClaimedToday(day1), isFalse);
    expect(initial.activeDay(day1), 1);

    // Claim Day 1 -> 6000 coins
    final claim1 = await DailyRewardService.claimToday(userId, now: day1);
    expect(claim1.claimed?.day, 1);
    expect(claim1.claimed?.coins, 6000);
    expect(claim1.status.claimedDays, 1);
    expect(claim1.status.totalCoinsEarned, 6000);
    expect(claim1.status.isClaimedToday(day1), isTrue);

    // Same day duplicate claim is blocked
    final duplicate = await DailyRewardService.claimToday(userId, now: day1);
    expect(duplicate.claimed, isNull);
    expect(duplicate.status.claimedDays, 1);

    // Next day -> Day 2
    final day2 = DateTime(2026, 12, 27);
    final loadedDay2 = await DailyRewardService.load(userId);
    expect(loadedDay2.isClaimedToday(day2), isFalse);
    expect(loadedDay2.activeDay(day2), 2);

    final claim2 = await DailyRewardService.claimToday(userId, now: day2);
    expect(claim2.claimed?.day, 2);
    expect(claim2.status.totalCoinsEarned, 12000);
  });
}
