import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Supported language metadata covering Bangladesh, India, Saudi Arabia,
/// Singapore, Philippines, Nigeria, and Global English.
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.region,
    this.isRtl = false,
  });

  final String code;
  final String name;
  final String nativeName;
  final String region;
  final bool isRtl;
}

/// Supported country currency & local deposit/withdrawal payment rails.
class CountryCurrency {
  const CountryCurrency({
    required this.countryCode,
    required this.countryName,
    required this.currencyCode,
    required this.symbol,
    required this.ratePerUsd,
    required this.paymentMethods,
  });

  final String countryCode;
  final String countryName;
  final String currencyCode;
  final String symbol;
  final double ratePerUsd;
  final List<String> paymentMethods;

  String formatAmount(double usdAmount) {
    final local = usdAmount * ratePerUsd;
    return '${local.toStringAsFixed(local >= 100 ? 0 : 2)} $currencyCode';
  }
}

abstract final class SupportedLanguages {
  static const List<AppLanguage> all = [
    AppLanguage(code: 'bn', name: 'Bengali', nativeName: 'বাংলা', region: 'Bangladesh / India'),
    AppLanguage(code: 'en', name: 'English', nativeName: 'English', region: 'Global / Singapore / Nigeria'),
    AppLanguage(code: 'hi', name: 'Hindi', nativeName: 'हिन्दी', region: 'India'),
    AppLanguage(code: 'ar', name: 'Arabic', nativeName: 'العربية', region: 'Saudi Arabia', isRtl: true),
    AppLanguage(code: 'ur', name: 'Urdu', nativeName: 'اردو', region: 'India / Pakistan', isRtl: true),
    AppLanguage(code: 'ta', name: 'Tamil', nativeName: 'தமிழ்', region: 'India / Singapore'),
    AppLanguage(code: 'te', name: 'Telugu', nativeName: 'తెలుగు', region: 'India'),
    AppLanguage(code: 'mr', name: 'Marathi', nativeName: 'मराठी', region: 'India'),
    AppLanguage(code: 'gu', name: 'Gujarati', nativeName: 'ગુજરાતી', region: 'India'),
    AppLanguage(code: 'pa', name: 'Punjabi', nativeName: 'ਪੰਜਾਬੀ', region: 'India'),
    AppLanguage(code: 'ml', name: 'Malayalam', nativeName: 'മലയാളം', region: 'India'),
    AppLanguage(code: 'kn', name: 'Kannada', nativeName: 'ಕನ್ನಡ', region: 'India'),
    AppLanguage(code: 'tl', name: 'Filipino', nativeName: 'Filipino / Tagalog', region: 'Philippines'),
    AppLanguage(code: 'ms', name: 'Malay', nativeName: 'Bahasa Melayu', region: 'Singapore / Malaysia'),
    AppLanguage(code: 'id', name: 'Indonesian', nativeName: 'Bahasa Indonesia', region: 'Indonesia'),
    AppLanguage(code: 'ha', name: 'Hausa', nativeName: 'Hausa', region: 'Nigeria'),
    AppLanguage(code: 'yo', name: 'Yoruba', nativeName: 'Yorùbá', region: 'Nigeria'),
  ];

  static AppLanguage byCode(String code) {
    return all.firstWhere(
      (l) => l.code == code,
      orElse: () => all.first,
    );
  }
}

abstract final class SupportedCurrencies {
  static const List<CountryCurrency> all = [
    CountryCurrency(
      countryCode: 'BD',
      countryName: 'Bangladesh',
      currencyCode: 'BDT',
      symbol: '৳',
      ratePerUsd: 120.0,
      paymentMethods: ['bKash', 'Nagad', 'Rocket', 'Bank Transfer'],
    ),
    CountryCurrency(
      countryCode: 'IN',
      countryName: 'India',
      currencyCode: 'INR',
      symbol: '₹',
      ratePerUsd: 84.0,
      paymentMethods: ['UPI', 'PhonePe', 'Google Pay', 'Paytm', 'IMPS Bank'],
    ),
    CountryCurrency(
      countryCode: 'SA',
      countryName: 'Saudi Arabia',
      currencyCode: 'SAR',
      symbol: '﷼',
      ratePerUsd: 3.75,
      paymentMethods: ['Mada', 'STC Pay', 'Apple Pay', 'Bank Transfer'],
    ),
    CountryCurrency(
      countryCode: 'PH',
      countryName: 'Philippines',
      currencyCode: 'PHP',
      symbol: '₱',
      ratePerUsd: 58.0,
      paymentMethods: ['GCash', 'Maya', 'BDO Bank Transfer'],
    ),
    CountryCurrency(
      countryCode: 'SG',
      countryName: 'Singapore',
      currencyCode: 'SGD',
      symbol: 'S\$',
      ratePerUsd: 1.34,
      paymentMethods: ['PayNow', 'GrabPay', 'DBS / OCBC Transfer'],
    ),
    CountryCurrency(
      countryCode: 'NG',
      countryName: 'Nigeria',
      currencyCode: 'NGN',
      symbol: '₦',
      ratePerUsd: 1600.0,
      paymentMethods: ['Paystack', 'OPay', 'PalmPay', 'Bank Transfer'],
    ),
    CountryCurrency(
      countryCode: 'US',
      countryName: 'Global (USD)',
      currencyCode: 'USD',
      symbol: '\$',
      ratePerUsd: 1.0,
      paymentMethods: ['Visa / Mastercard', 'PayPal', 'Bank Wire'],
    ),
  ];

  static CountryCurrency byCountry(String code) {
    return all.firstWhere(
      (c) => c.countryCode == code,
      orElse: () => all.first,
    );
  }
}

/// Core localized string resolver supporting all 17 languages with clean fallback.
class AppStrings {
  const AppStrings(this.langCode);

  final String langCode;

  static const Map<String, Map<String, String>> _dict = {
    'bn': {
      'home': 'বাড়ি',
      'games': 'খেলা',
      'moments': 'মুহূর্ত',
      'messages': 'বার্তা',
      'me': 'আমাকে',
      'profile_title': 'আমি',
      'wallet': 'ওয়ালেট',
      'store': 'দোকান',
      'badges': 'ব্যাজ ও যানবাহন',
      'language': 'ভাষা (Language)',
      'currency': 'মুদ্রা ও দেশ',
      'deposit': 'ডিপোজিট',
      'withdraw': 'উইথড্র',
      'settings': 'সেটিংস',
      'sign_out': 'Sign Out',
    },
    'en': {
      'home': 'Home',
      'games': 'Games',
      'moments': 'Moments',
      'messages': 'Chat',
      'me': 'Me',
      'profile_title': 'Profile',
      'wallet': 'Wallet',
      'store': 'Store',
      'badges': 'Badges & Rides',
      'language': 'Language',
      'currency': 'Country & Currency',
      'deposit': 'Deposit',
      'withdraw': 'Withdraw',
      'settings': 'Settings',
      'sign_out': 'Sign Out',
    },
    'hi': {
      'home': 'होम',
      'games': 'खेल',
      'moments': 'मोमेंट्स',
      'messages': 'संदेश',
      'me': 'मैं',
      'profile_title': 'प्रोफ़ाइल',
      'wallet': 'वॉलेट',
      'store': 'स्टोर',
      'badges': 'बैज और वाहन',
      'language': 'भाषा (Language)',
      'currency': 'देश और मुद्रा',
      'deposit': 'जमा करें',
      'withdraw': 'निकासी',
      'settings': 'सेटिंग्स',
      'sign_out': 'Sign Out',
    },
    'ar': {
      'home': 'الرئيسية',
      'games': 'الألعاب',
      'moments': 'اللحظات',
      'messages': 'الرسائل',
      'me': 'أنا',
      'profile_title': 'ملفي',
      'wallet': 'المحفظة',
      'store': 'المتجر',
      'badges': 'الشارات والمركبات',
      'language': 'اللغة',
      'currency': 'الدولة والعملة',
      'deposit': 'إيداع',
      'withdraw': 'سحب',
      'settings': 'الإعدادات',
      'sign_out': 'Sign Out',
    },
    'tl': {
      'home': 'Bahay',
      'games': 'Laro',
      'moments': 'Moments',
      'messages': 'Mensahe',
      'me': 'Ako',
      'profile_title': 'Profile',
      'wallet': 'Wallet',
      'store': 'Tindahan',
      'badges': 'Badges & Rides',
      'language': 'Wika',
      'currency': 'Bansa at Pera',
      'deposit': 'Mag-deposit',
      'withdraw': 'Mag-withdraw',
      'settings': 'Settings',
      'sign_out': 'Sign Out',
    },
  };

  String t(String key) {
    return _dict[langCode]?[key] ?? _dict['en']?[key] ?? key;
  }

  TextDirection get textDirection =>
      SupportedLanguages.byCode(langCode).isRtl
          ? TextDirection.rtl
          : TextDirection.ltr;
}

class AppLanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => SupportedLanguages.all.first; // Default Bengali (bn)

  void setLanguage(AppLanguage lang) {
    state = lang;
  }
}

class AppCurrencyNotifier extends Notifier<CountryCurrency> {
  @override
  CountryCurrency build() => SupportedCurrencies.all.first; // Default BD (BDT)

  void setCurrency(CountryCurrency currency) {
    state = currency;
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

final appCurrencyProvider =
    NotifierProvider<AppCurrencyNotifier, CountryCurrency>(
  AppCurrencyNotifier.new,
);

final appStringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(appLanguageProvider);
  return AppStrings(lang.code);
});
