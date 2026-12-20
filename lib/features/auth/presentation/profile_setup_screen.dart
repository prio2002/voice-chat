import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/presentation/profile_customization_provider.dart';
import '../data/country_data.dart';
import 'auth_providers.dart';
import 'auth_widgets.dart';

/// Three-step profile setup (avatar/name/birthday/gender → country → interests)
/// used by "Quick registration". Everything collected is stored for real:
/// avatar, name and details go to the profile, and the country sets the
/// wallet currency and payment rails.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  static const _tagKeys = [
    'tag_music', 'tag_chat', 'tag_friends', 'tag_games', //
    'tag_singing', 'tag_poetry', 'tag_comedy', 'tag_travel',
  ];

  final _nicknameController = TextEditingController();
  final _searchController = TextEditingController();

  int _step = 0;
  Uint8List? _avatar;
  DateTime _birthDate = DateTime(2000, 1, 1);
  String _gender = 'male';
  late String _countryCode;
  final Set<String> _interests = {};
  String? _localError;

  @override
  void initState() {
    super.initState();
    _nicknameController.text = 'Voice${Random().nextInt(9000000) + 1000000}';
    _countryCode = ref.read(appCurrencyProvider).countryCode == 'US'
        ? 'BD'
        : ref.read(appCurrencyProvider).countryCode;
    Future.microtask(() {
      if (mounted) ref.read(authControllerProvider.notifier).clearMessages();
    });
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        imageQuality: 88,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (mounted) setState(() => _avatar = bytes);
    } catch (_) {
      // Permission denied or picker unavailable: keep the placeholder avatar.
    }
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year - 13, now.month, now.day),
    );
    if (picked != null && mounted) setState(() => _birthDate = picked);
  }

  void _next() {
    final strings = ref.read(appStringsProvider);
    if (_step == 0 && _nicknameController.text.trim().isEmpty) {
      setState(() => _localError = strings.t('nickname_required'));
      return;
    }
    setState(() {
      _localError = null;
      _step += 1;
    });
  }

  void _back() {
    if (_step == 0) {
      context.go(AppRoutes.login);
    } else {
      setState(() => _step -= 1);
    }
  }

  Future<void> _finish({required bool withInterests}) async {
    final nickname = _nicknameController.text.trim();
    final profile = ref.read(profileCustomizationProvider.notifier);
    if (_avatar != null) profile.setAvatarBytes(_avatar!);
    profile.updateDetails(displayName: nickname);
    profile.applySetup(
      gender: _gender,
      countryCode: _countryCode,
      birthDate: _birthDate,
      interests: withInterests ? _interests.toList() : const [],
    );

    // The country decides the wallet currency and local payment methods.
    final currency = SupportedCurrencies.all.firstWhere(
      (c) => c.countryCode == _countryCode,
      orElse: () => SupportedCurrencies.all.firstWhere(
        (c) => c.countryCode == 'US',
      ),
    );
    ref.read(appCurrencyProvider.notifier).setCurrency(currency);

    final ok = await ref
        .read(authControllerProvider.notifier)
        .completeQuickRegistration(nickname: nickname);
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final auth = ref.watch(authControllerProvider);
    final error = _localError ?? auth.errorMessage;

    return Directionality(
      textDirection: strings.textDirection,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: AuthBackdrop(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: AuthPalette.ink,
                              size: 20,
                            ),
                            onPressed: _back,
                          ),
                          const Spacer(),
                          if (_step == 2)
                            TextButton(
                              onPressed: auth.isLoading
                                  ? null
                                  : () => _finish(withInterests: false),
                              child: Text(
                                strings.t('skip'),
                                style: const TextStyle(
                                  color: AuthPalette.muted,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            )
                          else
                            const AuthLanguageButton(),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                      child: Row(
                        children: [
                          for (var i = 0; i < 3; i++) ...[
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 5,
                                decoration: BoxDecoration(
                                  gradient: i <= _step ? AuthPalette.cta : null,
                                  color: i <= _step ? null : AuthPalette.line,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                            if (i < 2) const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                        child: AuthErrorBanner(message: error),
                      ),
                    Expanded(
                      child: switch (_step) {
                        0 => _buildProfileStep(strings),
                        1 => _buildCountryStep(strings),
                        _ => _buildInterestStep(strings),
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 8, 32, 20),
                      child: AuthPrimaryButton(
                        label: _step == 2
                            ? strings.t('complete_reg')
                            : strings.t('next'),
                        icon: _step == 2 ? Icons.check_circle_rounded : null,
                        isLoading: auth.isLoading,
                        onPressed: _step == 2
                            ? () => _finish(withInterests: true)
                            : _next,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Step 1: profile basics ─────────────────────────

  Widget _buildProfileStep(AppStrings strings) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: GestureDetector(
              onTap: _pickAvatar,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 128,
                    height: 128,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AuthPalette.cta,
                    ),
                    child: ClipOval(
                      child: _avatar != null
                          ? Image.memory(_avatar!, fit: BoxFit.cover)
                          : Container(
                              color: const Color(0xFFEDE8FF),
                              child: const Icon(
                                Icons.person_rounded,
                                size: 72,
                                color: Color(0xFFB9A6FF),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.photo_camera_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              strings.t('set_avatar'),
              style: const TextStyle(
                color: AuthPalette.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 22),
          _label(strings.t('nickname')),
          const SizedBox(height: 10),
          TextField(
            controller: _nicknameController,
            maxLength: 24,
            style: const TextStyle(
              color: AuthPalette.ink,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            decoration: authFieldDecoration().copyWith(counterText: ''),
          ),
          const SizedBox(height: 18),
          _label(strings.t('birthday')),
          const SizedBox(height: 10),
          Row(
            children: [
              _dateBox('${_birthDate.year}'),
              const SizedBox(width: 10),
              _dateBox(_birthDate.month.toString().padLeft(2, '0')),
              const SizedBox(width: 10),
              _dateBox(_birthDate.day.toString().padLeft(2, '0')),
            ],
          ),
          const SizedBox(height: 22),
          _label(strings.t('gender')),
          const SizedBox(height: 4),
          Text(
            strings.t('gender_hint'),
            style: const TextStyle(color: AuthPalette.muted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _genderPill(
                  value: 'male',
                  icon: Icons.male_rounded,
                  label: strings.t('male'),
                  colors: const [Color(0xFF4F7CFF), Color(0xFF00B8FF)],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _genderPill(
                  value: 'female',
                  icon: Icons.female_rounded,
                  label: strings.t('female'),
                  colors: const [Color(0xFFFF4D8D), Color(0xFFB04DFF)],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          color: AuthPalette.ink,
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      );

  Widget _dateBox(String text) {
    return Expanded(
      child: Material(
        color: AuthPalette.field,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _pickBirthday,
          child: SizedBox(
            height: 54,
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                  color: AuthPalette.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _genderPill({
    required String value,
    required IconData icon,
    required String label,
    required List<Color> colors,
  }) {
    final selected = _gender == value;
    return GestureDetector(
      onTap: () => setState(() => _gender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          gradient: selected ? LinearGradient(colors: colors) : null,
          color: selected ? null : AuthPalette.field,
          borderRadius: BorderRadius.circular(99),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: colors.first.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : colors.first, size: 26),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : colors.first,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Step 2: country ─────────────────────────

  Widget _buildCountryStep(AppStrings strings) {
    final query = _searchController.text.trim().toLowerCase();
    final recommended = CountryCatalog.recommendedCodes
        .map(CountryCatalog.byCode)
        .toList();
    final others = CountryCatalog.all
        .where((c) => query.isEmpty || c.name.toLowerCase().contains(query))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
      children: [
        Text(
          '${strings.t('country_title')} 🌍',
          style: const TextStyle(
            color: AuthPalette.ink,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          strings.t('country_hint'),
          style: const TextStyle(color: AuthPalette.muted, fontSize: 13.5),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: AuthPalette.ink, fontWeight: FontWeight.w700),
          decoration: authFieldDecoration(
            hint: strings.t('search'),
            prefix: const Icon(Icons.search_rounded, color: AuthPalette.muted),
          ),
        ),
        if (query.isEmpty) ...[
          const SizedBox(height: 18),
          _sectionTitle('⭐ ${strings.t('recommended')}'),
          const SizedBox(height: 10),
          _countryWrap(recommended),
        ],
        const SizedBox(height: 18),
        _sectionTitle('🌐 ${strings.t('more_countries')}'),
        const SizedBox(height: 10),
        _countryWrap(others),
      ],
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          color: AuthPalette.ink,
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      );

  Widget _countryWrap(List<CountryInfo> countries) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in countries)
              SizedBox(
                width: itemWidth,
                child: _countryTile(c),
              ),
          ],
        );
      },
    );
  }

  Widget _countryTile(CountryInfo c) {
    final selected = c.code == _countryCode;
    return GestureDetector(
      onTap: () => setState(() => _countryCode = c.code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: selected ? AuthPalette.cta : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.transparent : AuthPalette.line,
            width: 1.3,
          ),
        ),
        child: Row(
          children: [
            Text(c.flag, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                c.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : AuthPalette.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Step 3: interests ─────────────────────────

  Widget _buildInterestStep(AppStrings strings) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${strings.t('interest_title')} ✨',
            style: const TextStyle(
              color: AuthPalette.ink,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.t('interest_hint'),
            style: const TextStyle(color: AuthPalette.muted, fontSize: 13.5),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: [
              for (final key in _tagKeys) _tagChip(key, strings.t(key)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tagChip(String key, String label) {
    final selected = _interests.contains(key);
    return GestureDetector(
      onTap: () => setState(() {
        if (!_interests.add(key)) _interests.remove(key);
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(
          gradient: selected ? AuthPalette.cta : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? Colors.transparent : AuthPalette.line,
            width: 1.3,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF6A6688),
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
