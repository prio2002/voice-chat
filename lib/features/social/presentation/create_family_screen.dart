import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';
import '../data/social_rankings_store.dart';

/// Fun Star full-screen "Create Family" page matching the exact reference design:
/// Soft cream-gold diagonal-ray header, hexagonal cover photo picker,
/// Family Name input (0/15), Lv.1 green-gold badge preview strip,
/// Family notification input (0/200), Join mode & Join level Requirements rows,
/// mint-emerald "Create with 6000000 coins" pill button, and 3 rules footer.
class CreateFamilyScreen extends ConsumerStatefulWidget {
  const CreateFamilyScreen({super.key});

  @override
  ConsumerState<CreateFamilyScreen> createState() => _CreateFamilyScreenState();
}

class _CreateFamilyScreenState extends ConsumerState<CreateFamilyScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noticeController = TextEditingController();

  Uint8List? _coverBytes;
  String _joinMode = 'Leader/Co-Leader Review';
  String _joinLevel = 'Lv.0';
  bool _submitting = false;

  static const List<String> _joinModes = [
    'Leader/Co-Leader Review',
    'Auto Approve',
    'Invite Only',
  ];

  static const List<String> _levelOptions = [
    'Lv.0',
    'Lv.5',
    'Lv.10',
    'Lv.20',
    'Lv.40',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _noticeController.dispose();
    super.dispose();
  }

  Future<void> _pickFamilyCover() async {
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
      setState(() => _coverBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not pick image')));
    }
  }

  void _pickJoinMode() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Join mode',
                style: TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ..._joinModes.map(
              (mode) => ListTile(
                title: Text(
                  mode,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: _joinMode == mode
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF19C897),
                      )
                    : null,
                onTap: () {
                  setState(() => _joinMode = mode);
                  Navigator.of(ctx).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _pickJoinLevel() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Join level Requirements',
                style: TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ..._levelOptions.map(
              (lvl) => ListTile(
                title: Text(
                  lvl,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: _joinLevel == lvl
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF19C897),
                      )
                    : null,
                onTap: () {
                  setState(() => _joinLevel = lvl);
                  Navigator.of(ctx).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitCreateFamily() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your family name')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final authUser = ref.read(authControllerProvider).user;
      await ref.read(socialRankingsProvider.notifier).createFamily(
            name: name,
            ownerName: authUser?.displayName ?? 'Fun Star Leader',
            motto: _noticeController.text.trim().isEmpty
                ? 'Welcome to $name!'
                : _noticeController.text.trim(),
          );
      ref.read(profileCustomizationProvider.notifier).setFamily(name);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Family "$name" created successfully!')),
      );
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;
    final nameLen = _nameController.text.length;
    final noticeLen = _noticeController.text.length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Soft Cream-Gold Top Header Gradient with Subtle Diagonal Rays
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 250 + topPad,
              child: CustomPaint(painter: _WarmCreamRayPainter()),
            ),

            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // 1. Top App Bar (<   Create Family)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF1E293B),
                            size: 20,
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'Create Family',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 18.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  // 2. Scrollable Form Body
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        18,
                        18,
                        MediaQuery.paddingOf(context).bottom + 28,
                      ),
                      children: [
                        // Hexagonal Family Cover Picker
                        Center(
                          child: GestureDetector(
                            onTap: _pickFamilyCover,
                            child: ClipPath(
                              clipper: _RegularHexagonClipper(),
                              child: Container(
                                width: 112,
                                height: 112,
                                color: const Color(0xFFB39D83),
                                child: _coverBytes != null
                                    ? Image.memory(
                                        _coverBytes!,
                                        fit: BoxFit.cover,
                                      )
                                    : const Center(
                                        child: Icon(
                                          Icons.camera_alt_rounded,
                                          color: Color(0xFFF3F4F6),
                                          size: 44,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Tap to change family cover',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 18),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        const SizedBox(height: 18),

                        // Family Name Label + Input Box with 0/15 counter
                        const Text(
                          'Family Name',
                          style: TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _nameController,
                                  maxLength: 15,
                                  onChanged: (_) => setState(() {}),
                                  style: const TextStyle(
                                    color: Color(0xFF111827),
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Enter your family name',
                                    hintStyle: TextStyle(
                                      color: Color(0xFF9CA3AF),
                                      fontSize: 14.5,
                                    ),
                                    counterText: '',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                '$nameLen/15',
                                style: const TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Warm Cream Lv.1 Emerald-Gold Family Badge Preview Strip
                        Container(
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF9E7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: _FamilyLevel1BadgePreview(
                            familyName: _nameController.text.trim(),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Family notification Label + Multiline Input Box (0/200)
                        const Text(
                          'Family notification',
                          style: TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              TextField(
                                controller: _noticeController,
                                maxLines: 3,
                                maxLength: 200,
                                onChanged: (_) => setState(() {}),
                                style: const TextStyle(
                                  color: Color(0xFF111827),
                                  fontSize: 14,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Enter your family notification',
                                  hintStyle: TextStyle(
                                    color: Color(0xFF9CA3AF),
                                    fontSize: 14,
                                  ),
                                  counterText: '',
                                  border: InputBorder.none,
                                ),
                              ),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  '$noticeLen/200',
                                  style: const TextStyle(
                                    color: Color(0xFF9CA3AF),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Join mode Row
                        InkWell(
                          onTap: _pickJoinMode,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              children: [
                                const Text(
                                  'Join mode',
                                  style: TextStyle(
                                    color: Color(0xFF111827),
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _joinMode,
                                  style: const TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Color(0xFF9CA3AF),
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),

                        // Join level Requirements Row
                        InkWell(
                          onTap: _pickJoinLevel,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              children: [
                                const Text(
                                  'Join level Requirements',
                                  style: TextStyle(
                                    color: Color(0xFF111827),
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _joinLevel,
                                  style: const TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Color(0xFF9CA3AF),
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),

                        const SizedBox(height: 36),

                        // Mint-Emerald CTA Button: "Create with 6000000 coins"
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: SizedBox(
                            height: 50,
                            child: FilledButton(
                              onPressed: _submitting
                                  ? null
                                  : _submitCreateFamily,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF18C996),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: Text(
                                _submitting
                                    ? 'Creating...'
                                    : 'Create with 6000000 coins',
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 3 Rules Footer (exact text from reference)
                        const Text(
                          '1.Only SVIP4 and above users can create a family for free\n'
                          '2.The family will be automatically disbanded if the number of family members is 1 for 7 consecutive days\n'
                          '3.The family portrait and family name can be modified only once a month',
                          style: TextStyle(
                            color: Color(0xFF7B808C),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyLevel1BadgePreview extends StatelessWidget {
  const _FamilyLevel1BadgePreview({required this.familyName});

  final String familyName;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: [
            Container(
              margin: const EdgeInsets.only(left: 14),
              padding: const EdgeInsets.fromLTRB(18, 4, 12, 4),
              constraints: const BoxConstraints(minWidth: 56),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF22C55E), Color(0xFF15803D)],
                ),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFACC15), width: 1.4),
              ),
              child: Text(
                familyName.isEmpty ? '   ' : familyName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4ADE80), Color(0xFF15803D)],
                ),
                border: Border.all(color: const Color(0xFFFDE047), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                    blurRadius: 6,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                '1',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RegularHexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(size.width, size.height) / 2;
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - (math.pi / 2);
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _WarmCreamRayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.72, 1.0],
          colors: [Color(0xFFFBF3D5), Color(0xFFFEFBF0), Colors.white],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final rayPaint = Paint()
      ..color = const Color(0xFFF3E2AF).withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final cx = size.width / 2;
    final cy = size.height * 0.62;
    for (int i = 0; i < 4; i++) {
      final r = 70.0 + (i * 42.0);
      final path = Path();
      for (int s = 0; s < 6; s++) {
        final angle = (math.pi / 3) * s - (math.pi / 2);
        final x = cx + r * math.cos(angle);
        final y = cy + r * math.sin(angle);
        if (s == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
