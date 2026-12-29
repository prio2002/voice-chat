import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Top-level background FCM message handler (required by firebase_messaging).
@pragma('vm:entry-point')
Future<void> myVoiceFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {
    // Firebase config file (google-services.json / GoogleService-Info.plist)
    // not yet present; ignore safely in pre-config builds.
  }
}

/// Manages Firebase Cloud Messaging (FCM) push notifications for Fun Star.
///
/// Initializes safely: if `google-services.json` (Android) or Firebase web
/// config is not yet added, the app continues running normally without crashing.
class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  bool _initialized = false;
  String? _fcmToken;

  bool get isInitialized => _initialized;
  String? get fcmToken => _fcmToken;

  Future<void> initializeSafely() async {
    if (_initialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      FirebaseMessaging.onBackgroundMessage(
        myVoiceFirebaseMessagingBackgroundHandler,
      );

      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        // ignore: deprecated_member_use
        _fcmToken = await messaging.getToken();
        if (_fcmToken != null) {
          await _syncTokenToSupabase(_fcmToken!);
        }

        // ignore: deprecated_member_use
        messaging.onTokenRefresh.listen((newToken) {
          _fcmToken = newToken;
          _syncTokenToSupabase(newToken);
        });

        if (!kIsWeb) {
          await messaging.subscribeToTopic('global_announcements');
        }
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint(
          '[Fun Star FCM] Foreground message: ${message.notification?.title}',
        );
      });

      _initialized = true;
    } catch (e) {
      debugPrint(
        '[Fun Star FCM] Firebase not configured yet (add google-services.json): $e',
      );
    }
  }

  Future<void> _syncTokenToSupabase(String token) async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) return;
      await client.from('user_device_tokens').upsert({
        'user_id': user.id,
        'fcm_token': token,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'fcm_token');
    } catch (_) {
      // Supabase not configured or user not signed in yet.
    }
  }
}
