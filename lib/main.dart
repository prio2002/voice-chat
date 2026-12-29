import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/l10n/app_languages.dart';
import 'core/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore the user's chosen language & currency before the first frame renders.
  await AppLanguageNotifier.preloadSavedLanguage();
  await AppCurrencyNotifier.preloadSavedCurrency();

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  await PushNotificationService.instance.initializeSafely();

  runApp(
    const ProviderScope(
      child: FunMelaApp(),
    ),
  );
}
