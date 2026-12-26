import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_voice/features/social/data/invite_friends_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('InviteFriendsNotifier generates unique code and prevents self-referral',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final provider = inviteFriendsProvider('1001');
    final notifier = container.read(provider.notifier);

    expect(container.read(provider).inviteCode, 'FM1001');
    expect(container.read(provider).inviteLink,
        'https://funmela.app/invite/FM1001');

    final selfRes = await notifier.applyReferrerCode('FM1001');
    expect(selfRes.ok, isFalse);
    expect(container.read(provider).earnedDiamonds, 0);

    final validRes = await notifier.applyReferrerCode('FM1002');
    expect(validRes.ok, isTrue);
    expect(validRes.bonusDiamonds, 200);
    expect(container.read(provider).earnedDiamonds, 200);
    expect(container.read(provider).appliedReferrerCode, 'FM1002');

    // Duplicate claim should be blocked
    final dupRes = await notifier.applyReferrerCode('FM1003');
    expect(dupRes.ok, isFalse);
  });
}
