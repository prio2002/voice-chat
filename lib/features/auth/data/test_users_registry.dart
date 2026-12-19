import '../domain/auth_user.dart';

/// Built-in 5 QA test accounts so 5 testers can sign in on 5 devices and
/// join the same Agora RTC voice room simultaneously.
class TestUserAccount {
  const TestUserAccount({
    required this.email,
    required this.phone,
    required this.password,
    required this.agoraUid,
    required this.numericId,
    required this.user,
  });

  final String email;
  final String phone;
  final String password;
  final int agoraUid;
  final String numericId;
  final AuthUser user;
}

abstract final class TestUsersRegistry {
  static const String defaultPassword = 'MyVoice@123';

  static const List<TestUserAccount> accounts = [
    TestUserAccount(
      email: 'user1@myvoice.app',
      phone: '+8801711000001',
      password: defaultPassword,
      agoraUid: 10001,
      numericId: '66099951',
      user: AuthUser(
        id: 'test-user-1',
        email: 'user1@myvoice.app',
        displayName: 'Rafi Hasan (User 1)',
        username: 'user1_rafi',
        bio: 'Host & Voice Tester #1',
      ),
    ),
    TestUserAccount(
      email: 'user2@myvoice.app',
      phone: '+8801711000002',
      password: defaultPassword,
      agoraUid: 10002,
      numericId: '66099952',
      user: AuthUser(
        id: 'test-user-2',
        email: 'user2@myvoice.app',
        displayName: 'Nadia Islam (User 2)',
        username: 'user2_nadia',
        bio: 'Singer & Voice Tester #2',
      ),
    ),
    TestUserAccount(
      email: 'user3@myvoice.app',
      phone: '+8801711000003',
      password: defaultPassword,
      agoraUid: 10003,
      numericId: '66099953',
      user: AuthUser(
        id: 'test-user-3',
        email: 'user3@myvoice.app',
        displayName: 'Tanvir Ahmed (User 3)',
        username: 'user3_tanvir',
        bio: 'Gamer & Voice Tester #3',
      ),
    ),
    TestUserAccount(
      email: 'user4@myvoice.app',
      phone: '+8801711000004',
      password: defaultPassword,
      agoraUid: 10004,
      numericId: '66099954',
      user: AuthUser(
        id: 'test-user-4',
        email: 'user4@myvoice.app',
        displayName: 'Farhana Akter (User 4)',
        username: 'user4_farhana',
        bio: 'Speaker & Voice Tester #4',
      ),
    ),
    TestUserAccount(
      email: 'user5@myvoice.app',
      phone: '+8801711000005',
      password: defaultPassword,
      agoraUid: 10005,
      numericId: '66099955',
      user: AuthUser(
        id: 'test-user-5',
        email: 'user5@myvoice.app',
        displayName: 'Sakib Chowdhury (User 5)',
        username: 'user5_sakib',
        bio: 'Listener & Voice Tester #5',
      ),
    ),
  ];

  static TestUserAccount? authenticate(String emailOrPhone, String password) {
    final clean = emailOrPhone.trim().toLowerCase();
    for (final account in accounts) {
      final matchesEmail = account.email.toLowerCase() == clean;
      final matchesPhone =
          account.phone == clean || account.phone.endsWith(clean) && clean.length >= 10;
      if ((matchesEmail || matchesPhone) && account.password == password) {
        return account;
      }
    }
    return null;
  }

  static TestUserAccount? findByUserId(String userId) {
    for (final account in accounts) {
      if (account.user.id == userId) return account;
    }
    return null;
  }
}
