import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../domain/user_profile_model.dart';
import 'profile_customization_provider.dart';

/// Full-page "Profile Modify" screen matching the exact clean white layout
/// with Fun Star's Mint-Teal (#18D29B) accent color:
/// Top bar (< | Profile Modify | ✓), circular photo picker + "Tap to change photo",
/// Nickname (with X/20 counter), Gender (Boy / Girl avatar), Birthday (DatePicker),
/// Bio (multi-line), and Country/Region selector.
class ProfileModifyScreen extends ConsumerStatefulWidget {
  const ProfileModifyScreen({super.key, required this.profile});

  final UserProfileModel profile;

  @override
  ConsumerState<ProfileModifyScreen> createState() =>
      _ProfileModifyScreenState();
}

class _ProfileModifyScreenState extends ConsumerState<ProfileModifyScreen> {
  static const Color _inkDark = Color(0xFF1A1F2C);
  static const Color _inkMuted = Color(0xFF7B8190);
  static const Color _divider = Color(0xFFEBEFF4);
  static const Color _mintAccent = Color(0xFF18D29B);

  static const List<({String code, String name, String flag})> _countries = [
    (code: 'BD', name: 'Bangladesh', flag: '🇧🇩'),
    (code: 'IN', name: 'India', flag: '🇮🇳'),
    (code: 'PK', name: 'Pakistan', flag: '🇵🇰'),
    (code: 'SA', name: 'Saudi Arabia', flag: '🇸🇦'),
    (code: 'AE', name: 'United Arab Emirates', flag: '🇦🇪'),
    (code: 'MY', name: 'Malaysia', flag: '🇲🇾'),
    (code: 'SG', name: 'Singapore', flag: '🇸🇬'),
    (code: 'GB', name: 'United Kingdom', flag: '🇬🇧'),
    (code: 'US', name: 'United States', flag: '🇺🇸'),
    (code: 'CA', name: 'Canada', flag: '🇨🇦'),
    (code: 'QA', name: 'Qatar', flag: '🇶🇦'),
    (code: 'KW', name: 'Kuwait', flag: '🇰🇼'),
    (code: 'OM', name: 'Oman', flag: '🇴🇲'),
  ];

  late final TextEditingController _nicknameCtrl;
  late final TextEditingController _bioCtrl;
  Uint8List? _draftAvatarBytes;
  late String _gender; // 'Boy' or 'Girl'
  late DateTime _birthday;
  late String _countryCode;

  @override
  void initState() {
    super.initState();
    final custom = ref.read(profileCustomizationProvider);
    final initialNick = (custom.customDisplayName ?? widget.profile.displayName);
    _nicknameCtrl = TextEditingController(
      text: initialNick.length > 20 ? initialNick.substring(0, 20) : initialNick,
    );
    _bioCtrl = TextEditingController(
      text: custom.customBio ?? widget.profile.bio,
    );
    _draftAvatarBytes = custom.avatarBytes;
    _gender = (custom.gender == 'Girl' || custom.gender == 'Female')
        ? 'Girl'
        : 'Boy';
    _birthday = custom.birthDate ?? DateTime(2000, 9, 21);
    _countryCode = custom.countryCode ?? widget.profile.countryCode;
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd-$mm-${d.year}';
  }

  String _countryNameFor(String code) {
    for (final c in _countries) {
      if (c.code.toUpperCase() == code.toUpperCase()) return c.name;
    }
    return 'Bangladesh';
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _draftAvatarBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ছবি নির্বাচন করা যায়নি')),
      );
    }
  }

  void _openGenderPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8DEE8),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Select Gender',
                  style: TextStyle(
                    color: _inkDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _GenderChoiceAvatar(
                      label: 'Boy',
                      isGirl: false,
                      selected: _gender == 'Boy',
                      onTap: () {
                        setState(() => _gender = 'Boy');
                        Navigator.of(sheetCtx).pop();
                      },
                    ),
                    _GenderChoiceAvatar(
                      label: 'Girl',
                      isGirl: true,
                      selected: _gender == 'Girl',
                      onTap: () {
                        setState(() => _gender = 'Girl');
                        Navigator.of(sheetCtx).pop();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday,
      firstDate: DateTime(1950, 1, 1),
      lastDate: DateTime(now.year - 13, now.month, now.day),
    );
    if (picked != null && mounted) {
      setState(() => _birthday = picked);
    }
  }

  void _openCountryPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Country / Region',
                  style: TextStyle(
                    color: _inkDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _countries.length,
                  itemBuilder: (context, index) {
                    final c = _countries[index];
                    final selected =
                        c.code.toUpperCase() == _countryCode.toUpperCase();
                    return ListTile(
                      leading: Text(
                        c.flag,
                        style: const TextStyle(fontSize: 22),
                      ),
                      title: Text(
                        c.name,
                        style: const TextStyle(
                          color: _inkDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: selected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: _mintAccent,
                            )
                          : null,
                      onTap: () {
                        setState(() => _countryCode = c.code);
                        Navigator.of(sheetCtx).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveProfile() {
    final nickname = _nicknameCtrl.text.trim();
    if (nickname.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('দয়া করে আপনার Nickname লিখুন')),
      );
      return;
    }

    ref.read(profileCustomizationProvider.notifier).updateProfileModify(
          avatarBytes: _draftAvatarBytes,
          displayName: nickname,
          bio: _bioCtrl.text.trim(),
          gender: _gender,
          birthDate: _birthday,
          countryCode: _countryCode,
        );

    // Sync matching currency if country is in SupportedCurrencies
    for (final curr in SupportedCurrencies.all) {
      if (curr.countryCode.toUpperCase() == _countryCode.toUpperCase()) {
        ref.read(appCurrencyProvider.notifier).setCurrency(curr);
        break;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('প্রোফাইল সফলভাবে আপডেট করা হয়েছে!'),
        duration: Duration(seconds: 2),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _nicknameCtrl.text.trim().isNotEmpty
        ? _nicknameCtrl.text.trim()[0].toUpperCase()
        : 'F';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _inkDark,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Profile Modify',
          style: TextStyle(
            color: _inkDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _saveProfile,
            tooltip: 'Save',
            icon: const Icon(
              Icons.check_rounded,
              color: _inkDark,
              size: 28,
            ),
          ),
          const SizedBox(width: 4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: _divider),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 40),
            children: [
              // 1. Centered Circular Avatar + Mint Edit Pencil + "Tap to change photo"
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFE6FBF4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: _draftAvatarBytes != null
                                  ? Image.memory(
                                      _draftAvatarBytes!,
                                      fit: BoxFit.cover,
                                    )
                                  : Center(
                                      child: Text(
                                        initials,
                                        style: const TextStyle(
                                          color: Color(0xFF0E9F6E),
                                          fontSize: 34,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: 0,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: _mintAccent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: const Text(
                        'Tap to change photo',
                        style: TextStyle(
                          color: _inkMuted,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // 2. Nickname Field (with X/20 live counter)
              const Text(
                'Nickname',
                style: TextStyle(
                  color: _inkMuted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nicknameCtrl,
                      maxLength: 20,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        color: _inkDark,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        hintText: 'Enter nickname',
                      ),
                    ),
                  ),
                  Text(
                    '${_nicknameCtrl.text.length}/20',
                    style: const TextStyle(
                      color: Color(0xFFA0A7B5),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Divider(height: 12, color: _divider),

              const SizedBox(height: 14),

              // 3. Gender Selector (Boy / Girl illustrated circular avatar)
              InkWell(
                onTap: _openGenderPicker,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 82,
                        child: Text(
                          'Gender',
                          style: TextStyle(
                            color: _inkMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      _GenderChoiceAvatar(
                        label: _gender,
                        isGirl: _gender == 'Girl',
                        selected: true,
                        compact: true,
                        onTap: _openGenderPicker,
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFB0B7C3),
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 4. Birthday Picker (DD-MM-YYYY + chevron)
              const Text(
                'Birthday',
                style: TextStyle(
                  color: _inkMuted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              InkWell(
                onTap: _pickBirthday,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatDate(_birthday),
                          style: const TextStyle(
                            color: _inkDark,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: _inkDark,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, color: _divider),

              const SizedBox(height: 18),

              // 5. Bio (multi-line editable text field)
              const Text(
                'Bio',
                style: TextStyle(
                  color: _inkMuted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _bioCtrl,
                maxLines: 3,
                minLines: 2,
                maxLength: 140,
                style: const TextStyle(
                  color: _inkDark,
                  fontSize: 16,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 6),
                  hintText: 'Write something about yourself...',
                  hintStyle: TextStyle(color: Color(0xFFB0B7C3)),
                ),
              ),
              const Divider(height: 12, color: _divider),

              const SizedBox(height: 18),

              // 6. Country/Region Selector
              const Text(
                'Country/Region',
                style: TextStyle(
                  color: _inkMuted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              InkWell(
                onTap: _openCountryPicker,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _countryNameFor(_countryCode),
                          style: const TextStyle(
                            color: _inkDark,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: _inkDark,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, color: _divider),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderChoiceAvatar extends StatelessWidget {
  const _GenderChoiceAvatar({
    required this.label,
    required this.isGirl,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool isGirl;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bgColor = isGirl ? const Color(0xFFEC4899) : const Color(0xFF3B82F6);
    final circleSize = compact ? 54.0 : 68.0;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(color: const Color(0xFF18D29B), width: 2.5)
                  : null,
            ),
            child: Icon(
              isGirl ? Icons.face_3_rounded : Icons.face_rounded,
              color: const Color(0xFFFFE0B2),
              size: compact ? 36 : 44,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF1A1F2C)
                  : const Color(0xFF7B8190),
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
