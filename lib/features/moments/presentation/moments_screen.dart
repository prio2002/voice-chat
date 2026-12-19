import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';

class _MomentPost {
  _MomentPost({
    required this.authorName,
    required this.initials,
    required this.timeAgo,
    required this.caption,
    required this.accentColor,
    required this.likes,
    required this.comments,
    this.isFollowing = false,
  });

  final String authorName;
  final String initials;
  final String timeAgo;
  final String caption;
  final Color accentColor;
  int likes;
  final int comments;
  bool isFollowing;
  bool isLiked = false;
}

/// Moments social feed screen (মুহূর্ত) with live 17-language support.
class MomentsScreen extends ConsumerStatefulWidget {
  const MomentsScreen({super.key});

  @override
  ConsumerState<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends ConsumerState<MomentsScreen> {
  int _selectedTab = 1; // 0 = following, 1 = featured

  final List<_MomentPost> _posts = [
    _MomentPost(
      authorName: 'Rafi Hasan (User 1)',
      initials: 'RH',
      timeAgo: 'Just now',
      caption: 'আজ রাতে আমাদের ৫-জন লাইভ ভয়েস রুমে সবাই চলে আসো!',
      accentColor: const Color(0xFF7C4DFF),
      likes: 24,
      comments: 7,
    ),
    _MomentPost(
      authorName: 'Nadia Islam (User 2)',
      initials: 'NI',
      timeAgo: '2 hours ago',
      caption: 'Life is beautiful when you sing with friends on MyVoice.',
      accentColor: const Color(0xFFFF4D8D),
      likes: 41,
      comments: 12,
    ),
    _MomentPost(
      authorName: 'Tanvir Ahmed (User 3)',
      initials: 'TA',
      timeAgo: 'Yesterday',
      caption: 'Ludo + Live Voice chat squad ready tonight!',
      accentColor: const Color(0xFF00B8D9),
      likes: 19,
      comments: 5,
    ),
  ];

  void _openComposeSheet() {
    final strings = ref.read(appStringsProvider);
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.t('new_moment'),
                style: const TextStyle(
                  color: Color(0xFF1E2230),
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 3,
                style: const TextStyle(color: Color(0xFF1E2230)),
                decoration: InputDecoration(
                  hintText: '...',
                  filled: true,
                  fillColor: const Color(0xFFF4F5F9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  final text = controller.text.trim();
                  if (text.isNotEmpty) {
                    setState(() {
                      _posts.insert(
                        0,
                        _MomentPost(
                          authorName: 'You',
                          initials: 'ME',
                          timeAgo: 'Just now',
                          caption: text,
                          accentColor: const Color(0xFFFF9800),
                          likes: 1,
                          comments: 0,
                          isFollowing: true,
                        ),
                      );
                    });
                  }
                  Navigator.of(sheetContext).pop();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9800),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                ),
                child: Text(strings.t('post_btn')),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      floatingActionButton: FloatingActionButton(
        onPressed: _openComposeSheet,
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
        child: const Icon(Icons.edit_rounded),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: CustomScrollView(
            slivers: [
              // Aurora Header with Following / Featured
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.paddingOf(context).top + 12,
                    left: 16,
                    right: 16,
                    bottom: 14,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF18113A),
                        Color(0xFF3E1E94),
                        Color(0xFF0E7490),
                      ],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _selectedTab = 0),
                        child: Text(
                          strings.t('following'),
                          style: TextStyle(
                            color: _selectedTab == 0
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.72),
                            fontSize: _selectedTab == 0 ? 18 : 15,
                            fontWeight: _selectedTab == 0
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 28),
                      InkWell(
                        onTap: () => setState(() => _selectedTab = 1),
                        child: Text(
                          strings.t('featured'),
                          style: TextStyle(
                            color: _selectedTab == 1
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.72),
                            fontSize: _selectedTab == 1 ? 18 : 15,
                            fontWeight: _selectedTab == 1
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverList.separated(
                itemCount: _posts.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final post = _posts[index];
                  return Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: post.accentColor,
                                  child: Text(
                                    post.initials,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF22C55E),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    post.authorName,
                                    style: const TextStyle(
                                      color: Color(0xFF1E2230),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    post.timeAgo,
                                    style: const TextStyle(
                                      color: Color(0xFF8A8F9E),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              onPressed: () {
                                setState(() {
                                  post.isFollowing = !post.isFollowing;
                                });
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: post.isFollowing
                                    ? const Color(0xFFE6E8EE)
                                    : const Color(0xFFFFC107),
                                foregroundColor: const Color(0xFF1E2230),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: Text(
                                post.isFollowing
                                    ? strings.t('following_btn')
                                    : strings.t('follow'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          post.caption,
                          style: const TextStyle(
                            color: Color(0xFF1E2230),
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 160,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                post.accentColor,
                                post.accentColor.withValues(alpha: 0.65),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.graphic_eq_rounded,
                              size: 54,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () {
                                setState(() {
                                  post.isLiked = !post.isLiked;
                                  post.likes += post.isLiked ? 1 : -1;
                                });
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    post.isLiked
                                        ? Icons.thumb_up_rounded
                                        : Icons.thumb_up_outlined,
                                    size: 18,
                                    color: post.isLiked
                                        ? const Color(0xFFFF4D8D)
                                        : const Color(0xFF8A8F9E),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${post.likes}',
                                    style: const TextStyle(
                                      color: Color(0xFF8A8F9E),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 18),
                            Row(
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 18,
                                  color: Color(0xFF8A8F9E),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${post.comments}',
                                  style: const TextStyle(
                                    color: Color(0xFF8A8F9E),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }
}
