import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/data/test_users_registry.dart';

/// Persisted user account security, privacy/SVIP, notification, and room/animation preferences.
class UserSettingsState {
  const UserSettingsState({
    this.phone = '',
    this.email = '',
    this.googleLinkedName,
    this.facebookLinkedName,
    this.hideVisitorRecords = false,
    this.avoidDisturbing = false,
    this.hideOnlineStatus = false,
    this.invisibleInGames = false,
    this.blockedUsers = const [],
    this.cacheSizeMb = 12.4,
    this.pushNotifications = true,
    this.roomInviteAlerts = true,
    this.giftSoundEffects = true,
    this.messageVibration = true,
    this.vehicleAnimations = true,
    this.frameAnimations = true,
    this.giftAnimations = true,
    this.lowDataAudio = false,
  });

  final String phone;
  final String email;
  final String? googleLinkedName;
  final String? facebookLinkedName;
  final bool hideVisitorRecords;
  final bool avoidDisturbing;
  final bool hideOnlineStatus;
  final bool invisibleInGames;
  final List<String> blockedUsers;
  final double cacheSizeMb;
  final bool pushNotifications;
  final bool roomInviteAlerts;
  final bool giftSoundEffects;
  final bool messageVibration;
  final bool vehicleAnimations;
  final bool frameAnimations;
  final bool giftAnimations;
  final bool lowDataAudio;

  bool get isAccountProtected => phone.trim().isNotEmpty;

  UserSettingsState copyWith({
    String? phone,
    String? email,
    String? googleLinkedName,
    bool clearGoogle = false,
    String? facebookLinkedName,
    bool clearFacebook = false,
    bool? hideVisitorRecords,
    bool? avoidDisturbing,
    bool? hideOnlineStatus,
    bool? invisibleInGames,
    List<String>? blockedUsers,
    double? cacheSizeMb,
    bool? pushNotifications,
    bool? roomInviteAlerts,
    bool? giftSoundEffects,
    bool? messageVibration,
    bool? vehicleAnimations,
    bool? frameAnimations,
    bool? giftAnimations,
    bool? lowDataAudio,
  }) {
    return UserSettingsState(
      phone: phone ?? this.phone,
      email: email ?? this.email,
      googleLinkedName:
          clearGoogle ? null : (googleLinkedName ?? this.googleLinkedName),
      facebookLinkedName: clearFacebook
          ? null
          : (facebookLinkedName ?? this.facebookLinkedName),
      hideVisitorRecords: hideVisitorRecords ?? this.hideVisitorRecords,
      avoidDisturbing: avoidDisturbing ?? this.avoidDisturbing,
      hideOnlineStatus: hideOnlineStatus ?? this.hideOnlineStatus,
      invisibleInGames: invisibleInGames ?? this.invisibleInGames,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      cacheSizeMb: cacheSizeMb ?? this.cacheSizeMb,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      roomInviteAlerts: roomInviteAlerts ?? this.roomInviteAlerts,
      giftSoundEffects: giftSoundEffects ?? this.giftSoundEffects,
      messageVibration: messageVibration ?? this.messageVibration,
      vehicleAnimations: vehicleAnimations ?? this.vehicleAnimations,
      frameAnimations: frameAnimations ?? this.frameAnimations,
      giftAnimations: giftAnimations ?? this.giftAnimations,
      lowDataAudio: lowDataAudio ?? this.lowDataAudio,
    );
  }

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'email': email,
        'googleLinkedName': googleLinkedName,
        'facebookLinkedName': facebookLinkedName,
        'hideVisitorRecords': hideVisitorRecords,
        'avoidDisturbing': avoidDisturbing,
        'hideOnlineStatus': hideOnlineStatus,
        'invisibleInGames': invisibleInGames,
        'blockedUsers': blockedUsers,
        'cacheSizeMb': cacheSizeMb,
        'pushNotifications': pushNotifications,
        'roomInviteAlerts': roomInviteAlerts,
        'giftSoundEffects': giftSoundEffects,
        'messageVibration': messageVibration,
        'vehicleAnimations': vehicleAnimations,
        'frameAnimations': frameAnimations,
        'giftAnimations': giftAnimations,
        'lowDataAudio': lowDataAudio,
      };

  factory UserSettingsState.fromJson(Map<String, dynamic> json) {
    return UserSettingsState(
      phone: (json['phone'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      googleLinkedName: json['googleLinkedName'] as String?,
      facebookLinkedName: json['facebookLinkedName'] as String?,
      hideVisitorRecords: (json['hideVisitorRecords'] as bool?) ?? false,
      avoidDisturbing: (json['avoidDisturbing'] as bool?) ?? false,
      hideOnlineStatus: (json['hideOnlineStatus'] as bool?) ?? false,
      invisibleInGames: (json['invisibleInGames'] as bool?) ?? false,
      blockedUsers: ((json['blockedUsers'] as List?) ?? const [])
          .whereType<String>()
          .toList(),
      cacheSizeMb: (json['cacheSizeMb'] as num?)?.toDouble() ?? 12.4,
      pushNotifications: (json['pushNotifications'] as bool?) ?? true,
      roomInviteAlerts: (json['roomInviteAlerts'] as bool?) ?? true,
      giftSoundEffects: (json['giftSoundEffects'] as bool?) ?? true,
      messageVibration: (json['messageVibration'] as bool?) ?? true,
      vehicleAnimations: (json['vehicleAnimations'] as bool?) ?? true,
      frameAnimations: (json['frameAnimations'] as bool?) ?? true,
      giftAnimations: (json['giftAnimations'] as bool?) ?? true,
      lowDataAudio: (json['lowDataAudio'] as bool?) ?? false,
    );
  }
}

/// Stores per-user updated login credentials (email, phone, password) so changes
/// made inside Settings -> Account persist across restarts and work on next login.
abstract final class LocalCredentialsStore {
  static const String _overridesKey = 'funmela_user_cred_overrides_v1';

  static Future<Map<String, Map<String, String>>> _loadAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_overridesKey);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      return decoded.map(
        (key, value) => MapEntry(
          key,
          (value as Map<String, dynamic>).map(
            (k, v) => MapEntry(k, v.toString()),
          ),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  static Future<void> _saveAll(Map<String, Map<String, String>> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_overridesKey, jsonEncode(data));
    } catch (_) {}
  }

  static Future<void> saveOverride({
    required String userId,
    String? email,
    String? phone,
    String? password,
  }) async {
    final all = await _loadAll();
    final current = Map<String, String>.from(all[userId] ?? {});
    if (email != null) current['email'] = email.trim().toLowerCase();
    if (phone != null) current['phone'] = phone.trim();
    if (password != null) current['password'] = password;
    all[userId] = current;
    await _saveAll(all);
  }

  static Future<Map<String, String>> getOverride(String userId) async {
    final all = await _loadAll();
    return all[userId] ?? const {};
  }

  /// Authenticates against the 5 registered test accounts while honoring any
  /// updated email, phone, or password saved from Settings -> Account.
  static Future<TestUserAccount?> authenticateWithOverrides(
    String emailOrPhone,
    String password,
  ) async {
    final clean = emailOrPhone.trim().toLowerCase();
    final overrides = await _loadAll();

    for (final account in TestUsersRegistry.accounts) {
      final ov = overrides[account.user.id];
      final effectiveEmail = (ov?['email'] ?? account.email).toLowerCase();
      final effectivePhone = (ov?['phone'] ?? account.phone).toLowerCase();
      final effectivePassword = ov?['password'] ?? account.password;

      final matchesEmail = effectiveEmail == clean;
      final matchesPhone = effectivePhone == clean ||
          (effectivePhone.endsWith(clean) && clean.length >= 10);

      if ((matchesEmail || matchesPhone) && effectivePassword == password) {
        return account;
      }
    }
    return null;
  }

  /// Verifies the user's current password before allowing a password change.
  static Future<bool> verifyCurrentPassword(
    String userId,
    String currentPassword,
  ) async {
    final ov = await getOverride(userId);
    final account = TestUsersRegistry.findByUserId(userId);
    final expected =
        ov['password'] ?? account?.password ?? TestUsersRegistry.defaultPassword;
    return currentPassword == expected;
  }
}

/// Riverpod Notifier managing all Settings, SVIP Settings, Privacy & Account state.
class UserSettingsController extends Notifier<UserSettingsState> {
  static const String _prefsPrefix = 'funmela_user_settings_v1_';
  String _activeUserId = 'guest';

  @override
  UserSettingsState build() {
    return const UserSettingsState();
  }

  Future<void> loadForUser({
    required String userId,
    required String defaultEmail,
    String? defaultPhone,
  }) async {
    _activeUserId = userId;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_prefsPrefix$userId');
      final ov = await LocalCredentialsStore.getOverride(userId);

      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final loaded = UserSettingsState.fromJson(decoded);
          state = loaded.copyWith(
            email: ov['email'] ??
                (loaded.email.isNotEmpty ? loaded.email : defaultEmail),
            phone: ov['phone'] ?? loaded.phone,
          );
          return;
        }
      }

      state = UserSettingsState(
        email: ov['email'] ?? defaultEmail,
        phone: ov['phone'] ?? (defaultPhone ?? ''),
      );
    } catch (_) {
      state = UserSettingsState(
        email: defaultEmail,
        phone: defaultPhone ?? '',
      );
    }
  }

  Future<void> _persist(UserSettingsState next) async {
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_prefsPrefix$_activeUserId',
        jsonEncode(next.toJson()),
      );
    } catch (_) {}
  }

  Future<void> updatePhone(String phone) async {
    final clean = phone.trim();
    await LocalCredentialsStore.saveOverride(
      userId: _activeUserId,
      phone: clean,
    );
    await _persist(state.copyWith(phone: clean));
  }

  Future<void> updateEmail(String email) async {
    final clean = email.trim().toLowerCase();
    await LocalCredentialsStore.saveOverride(
      userId: _activeUserId,
      email: clean,
    );
    await _persist(state.copyWith(email: clean));
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < 6) {
      return 'নতুন পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।';
    }
    final valid = await LocalCredentialsStore.verifyCurrentPassword(
      _activeUserId,
      currentPassword,
    );
    if (!valid) {
      return 'বর্তমান পাসওয়ার্ড সঠিক নয়।';
    }
    await LocalCredentialsStore.saveOverride(
      userId: _activeUserId,
      password: newPassword,
    );
    return null;
  }

  Future<void> toggleGoogleLink(String displayName) async {
    if (state.googleLinkedName != null) {
      await _persist(state.copyWith(clearGoogle: true));
    } else {
      await _persist(state.copyWith(googleLinkedName: displayName));
    }
  }

  Future<void> toggleFacebookLink(String displayName) async {
    if (state.facebookLinkedName != null) {
      await _persist(state.copyWith(clearFacebook: true));
    } else {
      await _persist(state.copyWith(facebookLinkedName: displayName));
    }
  }

  Future<void> setHideVisitorRecords(bool value) =>
      _persist(state.copyWith(hideVisitorRecords: value));

  Future<void> setAvoidDisturbing(bool value) =>
      _persist(state.copyWith(avoidDisturbing: value));

  Future<void> setHideOnlineStatus(bool value) =>
      _persist(state.copyWith(hideOnlineStatus: value));

  Future<void> setInvisibleInGames(bool value) =>
      _persist(state.copyWith(invisibleInGames: value));

  Future<void> unblockUser(String name) async {
    final updated = state.blockedUsers.where((u) => u != name).toList();
    await _persist(state.copyWith(blockedUsers: updated));
  }

  Future<void> setPushNotifications(bool value) =>
      _persist(state.copyWith(pushNotifications: value));

  Future<void> setRoomInviteAlerts(bool value) =>
      _persist(state.copyWith(roomInviteAlerts: value));

  Future<void> setGiftSoundEffects(bool value) =>
      _persist(state.copyWith(giftSoundEffects: value));

  Future<void> setMessageVibration(bool value) =>
      _persist(state.copyWith(messageVibration: value));

  Future<void> setVehicleAnimations(bool value) =>
      _persist(state.copyWith(vehicleAnimations: value));

  Future<void> setFrameAnimations(bool value) =>
      _persist(state.copyWith(frameAnimations: value));

  Future<void> setGiftAnimations(bool value) =>
      _persist(state.copyWith(giftAnimations: value));

  Future<void> setLowDataAudio(bool value) =>
      _persist(state.copyWith(lowDataAudio: value));

  Future<void> cleanCache() => _persist(state.copyWith(cacheSizeMb: 0.0));
}

final userSettingsProvider =
    NotifierProvider<UserSettingsController, UserSettingsState>(
  UserSettingsController.new,
);
