import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';

class _LanguageRowItem {
  const _LanguageRowItem({required this.code, required this.displayLabel});

  final String code;
  final String displayLabel;
}

/// Fun Star full-screen "Language" picker matching the exact minimalist white
/// reference screenshot:
/// Top bar (<   Language   ✓), 17 languages in exact order with mint-teal
/// circular check badge on the selected row and hollow grey circles on others.
/// Persists the chosen language via [appLanguageProvider] until changed by user.
class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  static const Color _mintCheck = Color(0xFF19C897);

  static const List<_LanguageRowItem> _items = [
    _LanguageRowItem(code: 'en', displayLabel: 'English'),
    _LanguageRowItem(code: 'hi', displayLabel: 'हिंदी'),
    _LanguageRowItem(code: 'bn', displayLabel: 'বাংলা'),
    _LanguageRowItem(code: 'ur', displayLabel: 'اردو'),
    _LanguageRowItem(code: 'ar', displayLabel: 'العربية'),
    _LanguageRowItem(code: 'tr', displayLabel: 'Türkçe'),
    _LanguageRowItem(code: 'id', displayLabel: 'Bahasa Indonesia'),
    _LanguageRowItem(code: 'vi', displayLabel: 'Tiếng Việt'),
    _LanguageRowItem(code: 'tl', displayLabel: 'Filipino'),
    _LanguageRowItem(code: 'th', displayLabel: 'ภาษาไทย'),
    _LanguageRowItem(code: 'fa', displayLabel: 'فارسی'),
    _LanguageRowItem(code: 'am', displayLabel: 'አማርኛ'),
    _LanguageRowItem(code: 'ru', displayLabel: 'Русский'),
    _LanguageRowItem(code: 'te', displayLabel: 'తెలుగు'),
    _LanguageRowItem(code: 'ta', displayLabel: 'தமிழ்'),
    _LanguageRowItem(code: 'kn', displayLabel: 'ಕನ್ನಡ'),
    _LanguageRowItem(code: 'ml', displayLabel: 'മലയാളം'),
  ];

  late String _selectedCode;

  @override
  void initState() {
    super.initState();
    _selectedCode = ref.read(appLanguageProvider).code;
  }

  void _confirmAndSave() {
    final target = SupportedLanguages.byCode(_selectedCode);
    ref.read(appLanguageProvider.notifier).setLanguage(target);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top App Bar (<   Language   ✓)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF1F2937),
                        size: 20,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Language',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF1F2937),
                          fontSize: 18.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _confirmAndSave,
                      icon: const Icon(
                        Icons.check_rounded,
                        color: Color(0xFF1F2937),
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),

              // Clean Full-Screen Language List
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    4,
                    18,
                    MediaQuery.paddingOf(context).bottom + 24,
                  ),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final selected = item.code == _selectedCode;
                    return InkWell(
                      onTap: () => setState(() => _selectedCode = item.code),
                      splashColor: _mintCheck.withValues(alpha: 0.08),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.displayLabel,
                                style: const TextStyle(
                                  color: Color(0xFF111827),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            if (selected)
                              Container(
                                width: 22,
                                height: 22,
                                decoration: const BoxDecoration(
                                  color: _mintCheck,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                              )
                            else
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFCBD5E1),
                                    width: 1.3,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
