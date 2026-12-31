import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class _FeedbackTicket {
  const _FeedbackTicket({
    required this.category,
    required this.description,
    required this.contact,
    required this.timeLabel,
    required this.status,
  });

  final String category;
  final String description;
  final String contact;
  final String timeLabel;
  final String status;
}

/// Fun Star full-screen "Help and feedback" page matching the exact clean white
/// & mint-teal reference screenshot:
/// Top bar (<  Help and feedback), 2 tabs (Feedback | My Feedback),
/// 4 category pills (APP Problems, Suggestions, Recharge, Others),
/// Problem Description with red validation hint, Screenshot(Optional) picker,
/// How to contact you? (optional), and Submit pill button.
class HelpFeedbackScreen extends StatefulWidget {
  const HelpFeedbackScreen({super.key});

  @override
  State<HelpFeedbackScreen> createState() => _HelpFeedbackScreenState();
}

class _HelpFeedbackScreenState extends State<HelpFeedbackScreen> {
  static const Color _mintPrimary = Color(0xFF19C897);
  static const Color _mintDisabled = Color(0xFF8BE2CD);
  static const Color _bandBg = Color(0xFFF5F6F8);
  static const Color _labelGrey = Color(0xFF7B808C);

  static const List<String> _categories = [
    'APP Problems',
    'Suggestions',
    'Recharge',
    'Others',
  ];

  int _selectedTab = 0; // 0 = Feedback, 1 = My Feedback
  String _selectedCategory = 'APP Problems';
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final List<Uint8List> _screenshots = [];
  final List<_FeedbackTicket> _tickets = [];

  @override
  void dispose() {
    _descController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    if (_screenshots.length >= 3) return;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _screenshots.add(bytes));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not pick screenshot')),
      );
    }
  }

  void _handleSubmit() {
    final desc = _descController.text.trim();
    if (desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please describe your problem.')),
      );
      return;
    }

    setState(() {
      _tickets.insert(
        0,
        _FeedbackTicket(
          category: _selectedCategory,
          description: desc,
          contact: _contactController.text.trim(),
          timeLabel: 'Just now',
          status: 'Submitted',
        ),
      );
      _descController.clear();
      _contactController.clear();
      _screenshots.clear();
      _selectedTab = 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Feedback submitted successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasDescription = _descController.text.trim().isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _bandBg,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 1. White Top App Bar (<   Help and feedback)
              Container(
                color: Colors.white,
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
                        'Help and feedback',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),

              // 2. White 2-Tab Strip (Feedback | My Feedback)
              Container(
                color: Colors.white,
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: _TopTab(
                        label: 'Feedback',
                        active: _selectedTab == 0,
                        accentColor: _mintPrimary,
                        onTap: () => setState(() => _selectedTab = 0),
                      ),
                    ),
                    Expanded(
                      child: _TopTab(
                        label: 'My Feedback',
                        active: _selectedTab == 1,
                        accentColor: _mintPrimary,
                        onTap: () => setState(() => _selectedTab = 1),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Active Tab Content
              Expanded(
                child: _selectedTab == 0
                    ? _buildFeedbackForm(hasDescription)
                    : _buildMyFeedbackList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackForm(bool hasDescription) {
    return ListView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 28,
      ),
      children: [
        // 4 Category Pills on White Surface
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _categories.map((cat) {
              final active = _selectedCategory == cat;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = cat),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: active ? _mintPrimary : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: active ? _mintPrimary : const Color(0xFFCBD5E1),
                      width: 1.1,
                    ),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(
                      color: active ? Colors.white : const Color(0xFF8C93A3),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // Section Header: Problem Description
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Text(
            'Problem Description',
            style: TextStyle(
              color: _labelGrey,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Multiline Description Input + Red Validation Hint
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _descController,
                maxLines: 5,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: Color(0xFF111827), fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'Enter your problem',
                  hintStyle: TextStyle(color: Color(0xFFC4C8D0), fontSize: 15),
                  border: InputBorder.none,
                ),
              ),
              if (!hasDescription)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    '*Please describe your problem.',
                    style: TextStyle(
                      color: Color(0xFFDC2626),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Section Header: Screenshot(Optional)
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Text(
            'Screenshot(Optional)',
            style: TextStyle(
              color: _labelGrey,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Screenshot Picker Area
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ...List.generate(_screenshots.length, (index) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(
                        _screenshots[index],
                        width: 88,
                        height: 88,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: -6,
                      right: -6,
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _screenshots.removeAt(index)),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
              if (_screenshots.length < 3)
                GestureDetector(
                  onTap: _pickScreenshot,
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F2F4),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Color(0xFFC4C8D0),
                      size: 38,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Section Header: How to contact you? (optional)
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Text(
            'How to contact you? (optional)',
            style: TextStyle(
              color: _labelGrey,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Contact Input
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: TextField(
            controller: _contactController,
            style: const TextStyle(color: Color(0xFF111827), fontSize: 15),
            decoration: const InputDecoration(
              hintText: 'Phone number/Email',
              hintStyle: TextStyle(color: Color(0xFFC4C8D0), fontSize: 15),
              border: InputBorder.none,
            ),
          ),
        ),

        const SizedBox(height: 36),

        // Mint Submit Pill Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _handleSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: hasDescription ? _mintPrimary : _mintDisabled,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text(
                'Submit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMyFeedbackList() {
    if (_tickets.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.feedback_outlined,
              size: 52,
              color: _labelGrey.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 10),
            const Text(
              'No feedback records yet',
              style: TextStyle(
                color: _labelGrey,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _tickets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final t = _tickets[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _mintPrimary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      t.category,
                      style: const TextStyle(
                        color: _mintPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    t.status,
                    style: const TextStyle(
                      color: _mintPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                t.description,
                style: const TextStyle(
                  color: Color(0xFF1F2937),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                t.timeLabel,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopTab extends StatelessWidget {
  const _TopTab({
    required this.label,
    required this.active,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              label,
              style: TextStyle(
                color: active
                    ? const Color(0xFF111827)
                    : const Color(0xFF6B7280),
                fontSize: 15.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: active ? 42 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}
