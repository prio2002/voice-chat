import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_voice/features/settings/data/user_settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('updates email, phone, password and SVIP/Privacy toggles persistently',
      () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final ctrl = container.read(userSettingsProvider.notifier);
    await ctrl.loadForUser(
      userId: 'test-user-1',
      defaultEmail: 'user1@myvoice.app',
      defaultPhone: '+8801711000001',
    );

    // Change email, phone & password
    await ctrl.updateEmail('newuser1@funmela.app');
    await ctrl.updatePhone('+8801999888777');
    final err = await ctrl.changePassword(
      currentPassword: 'FunMela@123',
      newPassword: 'NewPass@2026',
    );
    expect(err, isNull);

    // Old password should fail; new email/phone + new password should succeed
    final oldLogin = await LocalCredentialsStore.authenticateWithOverrides(
      'newuser1@funmela.app',
      'FunMela@123',
    );
    expect(oldLogin, isNull);

    final newEmailLogin = await LocalCredentialsStore.authenticateWithOverrides(
      'newuser1@funmela.app',
      'NewPass@2026',
    );
    expect(newEmailLogin?.user.id, 'test-user-1');

    final newPhoneLogin = await LocalCredentialsStore.authenticateWithOverrides(
      '+8801999888777',
      'NewPass@2026',
    );
    expect(newPhoneLogin?.user.id, 'test-user-1');

    // Toggle SVIP/Privacy settings & Clean Cache
    await ctrl.setHideVisitorRecords(true);
    await ctrl.setAvoidDisturbing(true);
    await ctrl.cleanCache();

    final state = container.read(userSettingsProvider);
    expect(state.hideVisitorRecords, isTrue);
    expect(state.avoidDisturbing, isTrue);
    expect(state.cacheSizeMb, 0.0);
  });
}
