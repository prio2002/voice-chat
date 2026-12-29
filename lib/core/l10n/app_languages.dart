import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_strings.dart';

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

/// Complete live 17-language string dictionary used across every screen in Fun Star.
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
      'mine': 'আমার',
      'popular': 'জনপ্রিয়',
      'discover': 'অনুসন্ধান',
      'ranking': 'র‍্যাঙ্কিং',
      'club': 'ক্লাব',
      'cp': 'সিপি',
      'recommended': 'সুপারিশ করুন',
      'new_tag': 'নতুন',
      'test_room_title': '৫-জন লাইভ ভয়েস টেস্ট রুম',
      'test_room_sub': '৫ জন ইউজার একসাথে জয়েন করে Agora লাইভ অডিও টেস্ট করুন',
      'popular_rooms': 'Popular Voice Rooms',
      'go_live': 'Go Live',
      'join': 'Join',
      'ludo': 'লুডু',
      'store': 'দোকান',
      'tasks': 'কাজ',
      'free_rewards_banner': 'আপনি অনেক আকর্ষণীয় ফ্রি পুরস্কার ও পাবেন!',
      'entry_fee': 'প্রবেশ ফি',
      'multiplayer': 'বহুজন',
      'create_game_room': 'রুম তৈরি করুন',
      'following': 'অনুসরণকারী',
      'featured': 'বৈশিষ্ট্য',
      'follow': 'অনুসরণ করা',
      'following_btn': 'অনুসরণ করছেন',
      'new_moment': 'নতুন মুহূর্ত পোস্ট করুন',
      'post_btn': 'পোস্ট করুন',
      'notifications': 'প্রজ্ঞাপন',
      'enable_notif': 'নোটিফিকেশন চালু করুন, বন্ধুদের মেসেজ আর কখনো মিস করবেন না',
      'go_settings': 'সেটিংসে যান',
      'comments': 'কমেন্ট',
      'likes': 'লাইক',
      'followers': 'অনুগামী',
      'system': 'সিস্টেম',
      'activity': 'এক্টিভিটি',
      'profile_title': 'আমি',
      'following_stat': 'অনুগামী',
      'followers_stat': 'অনুসরণকারী',
      'likes_stat': 'লাইক',
      'visitors_stat': 'ভিজিটর',
      'complete_btn': 'পূরণ করো',
      'wallet': 'ওয়ালেট',
      'go_to_posts': 'পোস্টে চলুন',
      'store_sub': 'ব্যাজ ও যানবাহন',
      'badges_and_rides': 'ব্যাজ ও যানবাহন',
      'language': 'ভাষা (Language)',
      'currency': 'দেশ ও মুদ্রা (Currency)',
      'daily_tasks': 'দৈনিক টাস্ক',
      'free_reward': 'ফ্রি পুরস্কার',
      'help_feedback': 'সাহায্য এবং প্রতিক্রিয়া',
      'settings': 'সেটিংস',
      'sign_out': 'Sign Out',
      'edit_profile': 'প্রোফাইল সম্পাদনা করুন',
      'save_btn': 'সেভ করুন',
      'record': 'রেকর্ড করুন',
      'diamonds': 'ডায়মন্ড',
      'beans': 'বিনস',
      'coins': 'মুদ্রা',
      'balance': 'অ্যাকাউন্ট ব্যালেন্স',
      'history': 'ইতিহাস',
      'first_charge': 'প্রথম চার্জ',
      'total': 'মোট:',
      'details': 'বিস্তারিত',
      'recharge_action': 'রিচার্জ করুন',
      'convert_beans': 'বিনকে হীরাতে বদলান',
      'withdraw_action': 'উইথড্র করুন',
      'custom_exchange': 'বিনিময় কাস্টমাইজ করুন',
      'help_center': 'হেল্প সেন্টার',
      'store_title': 'ব্যাজ ও যানবাহন স্টোর',
      'year_badges': 'ব্যাজ',
      'vehicles_rides': 'যানবাহন / রাইড',
      'equipped': 'যুক্ত আছে',
      'equip_btn': 'ব্যবহার করুন',
    },
    'en': {
      'home': 'Home',
      'games': 'Games',
      'moments': 'Moments',
      'messages': 'Inbox',
      'me': 'Me',
      'mine': 'Mine',
      'popular': 'Popular',
      'discover': 'Discover',
      'ranking': 'Ranking',
      'club': 'Club',
      'cp': 'CP',
      'recommended': 'Recommended',
      'new_tag': 'New',
      'test_room_title': '5-Person Live Voice Test Room',
      'test_room_sub': 'Join together on 5 devices to test live Agora voice audio',
      'popular_rooms': 'Popular Voice Rooms',
      'go_live': 'Go Live',
      'join': 'Join',
      'ludo': 'Ludo',
      'store': 'Store',
      'tasks': 'Tasks',
      'free_rewards_banner': 'Win exciting free rewards every day!',
      'entry_fee': 'Entry Fee',
      'multiplayer': 'Multiplayer',
      'create_game_room': 'Create Room',
      'following': 'Following',
      'featured': 'Featured',
      'follow': 'Follow',
      'following_btn': 'Following',
      'new_moment': 'Post a New Moment',
      'post_btn': 'Post',
      'notifications': 'Notifications',
      'enable_notif': 'Turn on notifications so you never miss friend messages',
      'go_settings': 'Settings',
      'comments': 'Comments',
      'likes': 'Likes',
      'followers': 'Followers',
      'system': 'System',
      'activity': 'Activity',
      'profile_title': 'Profile',
      'following_stat': 'Following',
      'followers_stat': 'Followers',
      'likes_stat': 'Likes',
      'visitors_stat': 'Visitors',
      'complete_btn': 'Complete',
      'wallet': 'Wallet',
      'go_to_posts': 'View Posts',
      'store_sub': 'Badges & Rides',
      'badges_and_rides': 'Year Badges & Vehicles',
      'language': 'Language',
      'currency': 'Country & Currency',
      'daily_tasks': 'Daily Tasks',
      'free_reward': 'Free Rewards',
      'help_feedback': 'Help & Feedback',
      'settings': 'Settings',
      'sign_out': 'Sign Out',
      'edit_profile': 'Edit Profile',
      'save_btn': 'Save',
      'record': 'Records',
      'diamonds': 'Diamonds',
      'beans': 'Beans',
      'coins': 'Coins',
      'balance': 'Account Balance',
      'history': 'History',
      'first_charge': 'First Recharge',
      'total': 'Total:',
      'details': 'Details',
      'recharge_action': 'Recharge',
      'convert_beans': 'Convert Beans to Diamonds',
      'withdraw_action': 'Withdraw',
      'custom_exchange': 'Custom Exchange',
      'help_center': 'Help Center',
      'store_title': 'Badges & Vehicles Store',
      'year_badges': 'Badges',
      'vehicles_rides': 'Vehicles & Rides',
      'equipped': 'Equipped',
      'equip_btn': 'Equip',
    },
    'hi': {
      'home': 'होम',
      'games': 'खेल',
      'moments': 'मोमेंट्स',
      'messages': 'संदेश',
      'me': 'मैं',
      'mine': 'मेरा',
      'popular': 'लोकप्रिय',
      'discover': 'खोजें',
      'ranking': 'रैंकिंग',
      'club': 'क्लब',
      'cp': 'सीपी',
      'recommended': 'सुझाव',
      'new_tag': 'नया',
      'test_room_title': '5-यूजर लाइव वॉइस टेस्ट रूम',
      'test_room_sub': '5 लोग एक साथ जुड़कर लाइव वॉइस ऑडियो टेस्ट करें',
      'popular_rooms': 'लोकप्रिय वॉइस रूम',
      'go_live': 'लाइव जाएं',
      'join': 'जुड़ें',
      'ludo': 'लूडो',
      'store': 'स्टोर',
      'tasks': 'कार्य',
      'free_rewards_banner': 'हर दिन शानदार मुफ्त इनाम जीतें!',
      'entry_fee': 'प्रवेश शुल्क',
      'multiplayer': 'मल्टीप्लेयर',
      'create_game_room': 'रूम बनाएं',
      'following': 'फॉलोइंग',
      'featured': 'फ़ीचर्ड',
      'follow': 'फॉलो करें',
      'following_btn': 'फॉलो किया',
      'new_moment': 'नया मोमेंट पोस्ट करें',
      'post_btn': 'पोस्ट करें',
      'notifications': 'सूचनाएं',
      'enable_notif': 'नोटिफिकेशन चालू करें ताकि कोई संदेश न छूटे',
      'go_settings': 'सेटिंग्स',
      'comments': 'कमेंट्स',
      'likes': 'लाइक्स',
      'followers': 'फॉलोअर्स',
      'system': 'सिस्टम',
      'activity': 'गतिविधि',
      'profile_title': 'प्रोफ़ाइल',
      'following_stat': 'फॉलोइंग',
      'followers_stat': 'फॉलोअर्स',
      'likes_stat': 'लाइक्स',
      'visitors_stat': 'विज़िटर',
      'complete_btn': 'पूरा करें',
      'wallet': 'वॉलेट',
      'go_to_posts': 'पोस्ट देखें',
      'store_sub': 'बैज और वाहन',
      'badges_and_rides': 'वार्षिक बैज और वाहन',
      'language': 'भाषा (Language)',
      'currency': 'देश और मुद्रा',
      'daily_tasks': 'दैनिक कार्य',
      'free_reward': 'मुफ्त इनाम',
      'help_feedback': 'सहायता और फ़ीडबैक',
      'settings': 'सेटिंग्स',
      'sign_out': 'Sign Out',
      'edit_profile': 'प्रोफ़ाइल संपादित करें',
      'save_btn': 'सेव करें',
      'record': 'रिकॉर्ड',
      'diamonds': 'डायमंड',
      'beans': 'बीन्स',
      'coins': 'सिक्के',
      'balance': 'खाता बैलेंस',
      'history': 'इतिहास',
      'first_charge': 'पहला रिचार्ज',
      'total': 'कुल:',
      'details': 'विवरण',
      'recharge_action': 'रिचार्ज करें',
      'convert_beans': 'बीन्स को डायमंड में बदलें',
      'withdraw_action': 'निकासी करें',
      'custom_exchange': 'कस्टम एक्सचेंज',
      'help_center': 'सहायता केंद्र',
      'store_title': 'बैज और वाहन स्टोर',
      'year_badges': 'वार्षिक बैज',
      'vehicles_rides': 'वाहन / राइड',
      'equipped': 'चालू है',
      'equip_btn': 'उपयोग करें',
    },
    'ar': {
      'home': 'الرئيسية',
      'games': 'الألعاب',
      'moments': 'اللحظات',
      'messages': 'الرسائل',
      'me': 'أنا',
      'mine': 'غرفي',
      'popular': 'شائع',
      'discover': 'استكشف',
      'ranking': 'التصنيف',
      'club': 'النادي',
      'cp': 'ثنائي',
      'recommended': 'موصى به',
      'new_tag': 'جديد',
      'test_room_title': 'غرفة اختبار صوتي لـ 5 مستخدمين',
      'test_room_sub': 'انضموا معاً لاختبار الصوت المباشر عبر Agora',
      'popular_rooms': 'غرف صوتية شائعة',
      'go_live': 'بث مباشر',
      'join': 'انضم',
      'ludo': 'لودو',
      'store': 'المتجر',
      'tasks': 'المهام',
      'free_rewards_banner': 'احصل على مكافآت مجانية يومياً!',
      'entry_fee': 'رسوم الدخول',
      'multiplayer': 'جماعي',
      'create_game_room': 'إنشاء غرفة',
      'following': 'المتابَعون',
      'featured': 'مميز',
      'follow': 'متابعة',
      'following_btn': 'تتابعه',
      'new_moment': 'نشر لحظة جديدة',
      'post_btn': 'نشر',
      'notifications': 'الإشعارات',
      'enable_notif': 'فعّل الإشعارات حتى لا تفوت رسائل أصدقائك',
      'go_settings': 'الإعدادات',
      'comments': 'التعليقات',
      'likes': 'الإعجابات',
      'followers': 'المتابعون',
      'system': 'النظام',
      'activity': 'النشاط',
      'profile_title': 'ملفي',
      'following_stat': 'أتابع',
      'followers_stat': 'المتابعون',
      'likes_stat': 'إعجاب',
      'visitors_stat': 'الزوار',
      'complete_btn': 'إكمال',
      'wallet': 'المحفظة',
      'go_to_posts': 'عرض المنشورات',
      'store_sub': 'شارات ومركبات',
      'badges_and_rides': 'الشارات السنوية والمركبات',
      'language': 'اللغة',
      'currency': 'الدولة والعملة',
      'daily_tasks': 'المهام اليومية',
      'free_reward': 'مكافآت مجانية',
      'help_feedback': 'المساعدة والملاحظات',
      'settings': 'الإعدادات',
      'sign_out': 'تسجيل الخروج',
      'edit_profile': 'تعديل الملف الشخصي',
      'save_btn': 'حفظ',
      'record': 'السجل',
      'diamonds': 'الماس',
      'beans': 'حبوب',
      'coins': 'عملات',
      'balance': 'رصيد الحساب',
      'history': 'السجل',
      'first_charge': 'الشحن الأول',
      'total': 'المجموع:',
      'details': 'التفاصيل',
      'recharge_action': 'شحن',
      'convert_beans': 'تحويل الحبوب إلى ماس',
      'withdraw_action': 'سحب',
      'custom_exchange': 'تبديل مخصص',
      'help_center': 'مركز المساعدة',
      'store_title': 'متجر الشارات والمركبات',
      'year_badges': 'الشارات',
      'vehicles_rides': 'المركبات',
      'equipped': 'مُفعّل',
      'equip_btn': 'تفعيل',
    },
    'ur': {
      'home': 'ہوم',
      'games': 'گیمز',
      'moments': 'لمحات',
      'messages': 'پیغامات',
      'me': 'میں',
      'popular': 'مقبول',
      'profile_title': 'پروفائل',
      'wallet': 'والٹ',
      'store': 'اسٹور',
      'language': 'زبان',
      'currency': 'ملک اور کرنسی',
      'diamonds': 'ہیرے',
      'beans': 'بینز',
      'coins': 'سکے',
      'settings': 'سیٹنگز',
      'withdraw_action': 'نکالیں',
      'recharge_action': 'ریچارج',
    },
    'ta': {
      'home': 'முகப்பு',
      'games': 'விளையாட்டு',
      'moments': 'தருணங்கள்',
      'messages': 'செய்திகள்',
      'me': 'நான்',
      'popular': 'பிரபலம்',
      'profile_title': 'சுயவிவரம்',
      'wallet': 'வாலட்',
      'store': 'கடை',
      'language': 'மொழி',
      'currency': 'நாடு & நாணயம்',
      'diamonds': 'வைரங்கள்',
      'beans': 'பீன்ஸ்',
      'coins': 'நாணயங்கள்',
      'settings': 'அமைப்புகள்',
      'withdraw_action': 'பணம் எடு',
      'recharge_action': 'ரீசார்ஜ்',
    },
    'te': {
      'home': 'హోమ్',
      'games': 'గేమ్స్',
      'moments': 'క్షణాలు',
      'messages': 'సందేశాలు',
      'me': 'నేను',
      'popular': 'ప్రసిద్ధం',
      'profile_title': 'ప్రొఫైల్',
      'wallet': 'వాలెట్',
      'store': 'స్టోర్',
      'language': 'భాష',
      'currency': 'దేశం & కరెన్సీ',
      'diamonds': 'డైమండ్స్',
      'beans': 'బీన్స్',
      'coins': 'నాణేలు',
      'settings': 'సెట్టింగ్స్',
    },
    'mr': {
      'home': 'होम',
      'games': 'खेळ',
      'moments': 'क्षण',
      'messages': 'संदेश',
      'me': 'मी',
      'popular': 'लोकप्रिय',
      'profile_title': 'प्रोफाइल',
      'wallet': 'वॉलेट',
      'store': 'स्टोअर',
      'language': 'भाषा',
      'currency': 'देश आणि चलन',
      'diamonds': 'डायमंड्स',
      'beans': 'बीन्स',
      'coins': 'नाणी',
      'settings': 'सेटिंग्ज',
    },
    'gu': {
      'home': 'હોમ',
      'games': 'રમતો',
      'moments': 'પળો',
      'messages': 'સંદેશા',
      'me': 'હું',
      'popular': 'લોકપ્રિય',
      'profile_title': 'પ્રોફાઇલ',
      'wallet': 'વોલેટ',
      'store': 'સ્ટોર',
      'language': 'ભાષા',
      'currency': 'દેશ અને ચલણ',
      'diamonds': 'ડાયમંડ',
      'beans': 'બીન્સ',
      'coins': 'સિક્કા',
      'settings': 'સેટિંગ્સ',
    },
    'pa': {
      'home': 'ਹੋਮ',
      'games': 'ਖੇਡਾਂ',
      'moments': 'ਪਲ',
      'messages': 'ਸੁਨੇਹੇ',
      'me': 'ਮੈਂ',
      'popular': 'ਪ੍ਰਸਿੱਧ',
      'profile_title': 'ਪ੍ਰੋਫਾਈਲ',
      'wallet': 'ਵਾਲਿਟ',
      'store': 'ਸਟੋਰ',
      'language': 'ਭਾਸ਼ਾ',
      'currency': 'ਦੇਸ਼ ਅਤੇ ਕਰੰਸੀ',
      'diamonds': 'ਹੀਰੇ',
      'beans': 'ਬੀਨਜ਼',
      'coins': 'ਸਿੱਕੇ',
      'settings': 'ਸੈਟਿੰਗਾਂ',
    },
    'ml': {
      'home': 'ഹോം',
      'games': 'ഗെയിംസ്',
      'moments': 'നിമിഷങ്ങൾ',
      'messages': 'സന്ദേശങ്ങൾ',
      'me': 'ഞാൻ',
      'popular': 'ജനപ്രിയം',
      'profile_title': 'പ്രൊഫൈൽ',
      'wallet': 'വാലറ്റ്',
      'store': 'സ്റ്റോർ',
      'language': 'ഭാഷ',
      'currency': 'രാജ്യവും കറൻസിയും',
      'diamonds': 'ഡയമണ്ട്',
      'beans': 'ബീൻസ്',
      'coins': 'നാണയങ്ങൾ',
      'settings': 'സെറ്റിംഗ്സ്',
    },
    'kn': {
      'home': 'ಮುಖಪುಟ',
      'games': 'ಆಟಗಳು',
      'moments': 'ಕ್ಷಣಗಳು',
      'messages': 'ಸಂದೇಶಗಳು',
      'me': 'ನಾನು',
      'popular': 'ಜನಪ್ರಿಯ',
      'profile_title': 'ಪ್ರೊಫೈಲ್',
      'wallet': 'ವಾಲೆಟ್',
      'store': 'ಸ್ಟೋರ್',
      'language': 'ಭಾಷೆ',
      'currency': 'ದೇಶ ಮತ್ತು ಕರೆನ್ಸಿ',
      'diamonds': 'ಡೈಮಂಡ್',
      'beans': 'ಬೀನ್ಸ್',
      'coins': 'ನಾಣ್ಯಗಳು',
      'settings': 'ಸೆಟ್ಟಿಂಗ್ಸ್',
    },
    'tl': {
      'home': 'Bahay',
      'games': 'Laro',
      'moments': 'Moments',
      'messages': 'Mensahe',
      'me': 'Ako',
      'popular': 'Sikat',
      'profile_title': 'Profile Ko',
      'wallet': 'Wallet',
      'store': 'Tindahan',
      'language': 'Wika',
      'currency': 'Bansa at Pera',
      'diamonds': 'Diamante',
      'beans': 'Beans',
      'coins': 'Barya',
      'settings': 'Settings',
      'withdraw_action': 'Mag-withdraw',
      'recharge_action': 'Mag-recharge',
    },
    'ms': {
      'home': 'Utama',
      'games': 'Permainan',
      'moments': 'Detik',
      'messages': 'Mesej',
      'me': 'Saya',
      'popular': 'Popular',
      'profile_title': 'Profil Saya',
      'wallet': 'Dompet',
      'store': 'Kedai',
      'language': 'Bahasa',
      'currency': 'Negara & Mata Wang',
      'diamonds': 'Berlian',
      'beans': 'Kacang',
      'coins': 'Syiling',
      'settings': 'Tetapan',
      'withdraw_action': 'Keluarkan',
      'recharge_action': 'Tambah Nilai',
    },
    'id': {
      'home': 'Beranda',
      'games': 'Game',
      'moments': 'Momen',
      'messages': 'Pesan',
      'me': 'Saya',
      'popular': 'Populer',
      'profile_title': 'Profil',
      'wallet': 'Dompet',
      'store': 'Toko',
      'language': 'Bahasa',
      'currency': 'Negara & Mata Uang',
      'diamonds': 'Berlian',
      'beans': 'Kacang',
      'coins': 'Koin',
      'settings': 'Pengaturan',
      'withdraw_action': 'Tarik Dana',
      'recharge_action': 'Isi Ulang',
    },
    'ha': {
      'home': 'Gida',
      'games': 'Wasanni',
      'moments': 'Lokuta',
      'messages': 'Saƙonni',
      'me': 'Ni',
      'popular': 'Shahararre',
      'profile_title': 'Bayani Na',
      'wallet': 'Walat',
      'store': 'Shago',
      'language': 'Harshe',
      'currency': 'Ƙasa & Kuɗi',
      'diamonds': 'Lu’u-lu’u',
      'beans': 'Wake',
      'coins': 'Tsabar Kuɗi',
      'settings': 'Saituna',
      'withdraw_action': 'Cire Kuɗi',
      'recharge_action': 'Saka Kuɗi',
    },
    'yo': {
      'home': 'Ilé',
      'games': 'Eré',
      'moments': 'Àkókò',
      'messages': 'Ìfiranṣẹ́',
      'me': 'Èmi',
      'popular': 'Gbajúmọ̀',
      'profile_title': 'Profaili Mi',
      'wallet': 'Àpò Owó',
      'store': 'Ilé Ìtajà',
      'language': 'Èdè',
      'currency': 'Orílẹ̀-èdè & Owó',
      'diamonds': 'Dámọ́ńdì',
      'beans': 'Ẹ̀wà',
      'coins': 'Owó Ẹyọ',
      'settings': 'Ètò',
      'withdraw_action': 'Gba Owó',
      'recharge_action': 'Fi Owó Kun',
    },
  };

  String t(String key) {
    return _dict[langCode]?[key] ??
        AuthL10n.lookup(langCode, key) ??
        _dict['en']?[key] ??
        AuthL10n.lookup('en', key) ??
        key;
  }

  TextDirection get textDirection =>
      SupportedLanguages.byCode(langCode).isRtl
          ? TextDirection.rtl
          : TextDirection.ltr;
}

class AppLanguageNotifier extends Notifier<AppLanguage> {
  static const String _storageKey = 'funstar_selected_language_code';
  static AppLanguage? _preloadedLanguage;

  /// Preloads the user's saved language before `runApp()` so the app starts
  /// directly in their chosen language with zero flicker or reset.
  static Future<void> preloadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_storageKey);
      if (savedCode != null && savedCode.isNotEmpty) {
        _preloadedLanguage = SupportedLanguages.byCode(savedCode);
      }
    } catch (_) {}
  }

  /// Clears the in-memory preloaded cache (used in unit tests).
  static void resetPreloadedForTest() {
    _preloadedLanguage = null;
  }

  bool _userChangedDuringSession = false;

  @override
  AppLanguage build() {
    if (_preloadedLanguage == null) {
      Future<void>.microtask(_loadSaved);
    }
    return _preloadedLanguage ?? SupportedLanguages.all.first;
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_storageKey);
      if (savedCode != null &&
          savedCode.isNotEmpty &&
          !_userChangedDuringSession) {
        final saved = SupportedLanguages.byCode(savedCode);
        _preloadedLanguage = saved;
        if (state.code != saved.code) {
          state = saved;
        }
      }
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _userChangedDuringSession = true;
    _preloadedLanguage = lang;
    state = lang;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, lang.code);
    } catch (_) {}
  }
}

class AppCurrencyNotifier extends Notifier<CountryCurrency> {
  static const String _storageKey = 'funstar_selected_country_code';
  static CountryCurrency? _preloadedCurrency;

  static Future<void> preloadSavedCurrency() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_storageKey);
      if (savedCode != null && savedCode.isNotEmpty) {
        _preloadedCurrency = SupportedCurrencies.byCountry(savedCode);
      }
    } catch (_) {}
  }

  bool _userChangedDuringSession = false;

  @override
  CountryCurrency build() {
    if (_preloadedCurrency == null) {
      Future<void>.microtask(_loadSaved);
    }
    return _preloadedCurrency ?? SupportedCurrencies.all.first;
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_storageKey);
      if (savedCode != null &&
          savedCode.isNotEmpty &&
          !_userChangedDuringSession) {
        final saved = SupportedCurrencies.byCountry(savedCode);
        _preloadedCurrency = saved;
        if (state.countryCode != saved.countryCode) {
          state = saved;
        }
      }
    } catch (_) {}
  }

  Future<void> setCurrency(CountryCurrency currency) async {
    _userChangedDuringSession = true;
    _preloadedCurrency = currency;
    state = currency;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, currency.countryCode);
    } catch (_) {}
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
