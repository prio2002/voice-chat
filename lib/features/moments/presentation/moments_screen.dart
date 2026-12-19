import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../home/presentation/home_screen.dart';

class _MomentComment {
  const _MomentComment({
    required this.author,
    required this.text,
    required this.timeAgo,
  });

  final String author;
  final String text;
  final String timeAgo;
}

class _MomentPost {
  _MomentPost({
    required this.id,
    required this.authorName,
    required this.timeAgo,
    required this.caption,
    required this.likes,
    required this.comments,
    this.avatarAsset,
    this.photoAsset,
    this.photoBytes,
    this.isFollowing = false,
  });

  final String id;
  final String authorName;
  final String timeAgo;
  final String caption;
  final String? avatarAsset;
  final String? photoAsset;
  final Uint8List? photoBytes;
  int likes;
  final List<_MomentComment> comments;
  bool isFollowing;
  bool isLiked = false;
}

/// Original MyVoice Moments Social Photo Feed (মুহূর্ত) with 5 rich demo profiles,
/// portrait 3:4 photo cards, gallery photo upload, interactive comments & fullscreen viewer.
class MomentsScreen extends ConsumerStatefulWidget {
  const MomentsScreen({super.key});

  @override
  ConsumerState<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends ConsumerState<MomentsScreen> {
  int _selectedTab = 1; // 0 = Following, 1 = Featured

  late final List<_MomentPost> _posts = [
    _MomentPost(
      id: 'm1',
      authorName: 'Nadia Islam 🎀',
      timeAgo: '2 hours ago',
      caption: 'সকালের রোদে প্রকৃতির মাঝে সুন্দর একটা মুহূর্ত 💚✨',
      avatarAsset: 'assets/images/moments/moment_nadia.jpg',
      photoAsset: 'assets/images/moments/moment_nadia.jpg',
      likes: 183,
      isFollowing: true,
      comments: [
        const _MomentComment(
          author: 'Rafi Hasan',
          text: 'অসাধারণ ছবি হয়েছে! 🔥',
          timeAgo: '1h ago',
        ),
        const _MomentComment(
          author: 'Sadia Rahman',
          text: 'খুব সুন্দর লাগছে আপু ❤️',
          timeAgo: '35m ago',
        ),
      ],
    ),
    _MomentPost(
      id: 'm2',
      authorName: 'Rafi Hasan 🎸',
      timeAgo: '5 hours ago',
      caption: 'আজ রাতে আমাদের ৫-জন লাইভ ভয়েস রুমে গান ও আড্ডা হবে! সবাই চলে আসো 🎶🎙️',
      avatarAsset: 'assets/images/moments/moment_rafi.jpg',
      photoAsset: 'assets/images/moments/moment_rafi.jpg',
      likes: 117,
      isFollowing: true,
      comments: [
        const _MomentComment(
          author: 'Tanvir Ahmed',
          text: 'আমি ১০০% আসছি ভাই!',
          timeAgo: '3h ago',
        ),
      ],
    ),
    _MomentPost(
      id: 'm3',
      authorName: 'Sadia Rahman ✨',
      timeAgo: '1 day ago',
      caption: 'মায়াবী প্রজাপতির মতো রঙিন হোক সবার দিন 💜🦋',
      avatarAsset: 'assets/images/moments/moment_sadia.jpg',
      photoAsset: 'assets/images/moments/moment_sadia.jpg',
      likes: 94,
      comments: [
        const _MomentComment(
          author: 'Nadia Islam',
          text: 'So aesthetic!! ✨',
          timeAgo: '18h ago',
        ),
      ],
    ),
    _MomentPost(
      id: 'm4',
      authorName: 'Tanvir Ahmed 🎧',
      timeAgo: '2 days ago',
      caption: 'রাতের মিউজিক সেশন + লুডু স্কোয়াড রেডি! কে কে খেলবে? 🎲🎵',
      avatarAsset: 'assets/images/moments/moment_tanvir.jpg',
      photoAsset: 'assets/images/moments/moment_tanvir.jpg',
      likes: 76,
      comments: [
        const _MomentComment(
          author: 'Mehedi Karim',
          text: 'আমাকে ইনভাইট দিও!',
          timeAgo: '1d ago',
        ),
      ],
    ),
    _MomentPost(
      id: 'm5',
      authorName: 'Mehedi Karim ☕',
      timeAgo: '4 days ago',
      caption: 'ভোরের চা আর শান্ত সকালের ভয়েস আড্ডা — এর চেয়ে ভালো কিছু হয় না 🌅☕',
      avatarAsset: 'assets/images/moments/moment_mehedi.jpg',
      photoAsset: 'assets/images/moments/moment_mehedi.jpg',
      likes: 129,
      comments: [],
    ),
  ];

  List<_MomentPost> get _visiblePosts {
    if (_selectedTab == 0) {
      return _posts.where((p) => p.isFollowing).toList();
    }
    return _posts;
  }

  void _openFullScreenPhoto(_MomentPost post) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: post.photoBytes != null
                    ? Image.memory(post.photoBytes!, fit: BoxFit.contain)
                    : Image.asset(post.photoAsset!, fit: BoxFit.contain),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filled(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openCommentsSheet(_MomentPost post, AppStrings strings) {
    final commentCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 18,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${strings.t('comments')} (${post.comments.length})',
                    style: const TextStyle(
                      color: Color(0xFF1E2230),
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (post.comments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Be the first to comment!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF8A8F9E)),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: post.comments.length,
                        separatorBuilder: (c, i) => const Divider(height: 14),
                        itemBuilder: (context, i) {
                          final c = post.comments[i];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: const Color(0xFF7C4DFF),
                                child: Text(
                                  c.author.isNotEmpty ? c.author[0] : 'U',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          c.author,
                                          style: const TextStyle(
                                            color: Color(0xFF1E2230),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          c.timeAgo,
                                          style: const TextStyle(
                                            color: Color(0xFF8A8F9E),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      c.text,
                                      style: const TextStyle(
                                        color: Color(0xFF3A3F51),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: commentCtrl,
                          style: const TextStyle(color: Color(0xFF1E2230)),
                          decoration: InputDecoration(
                            hintText: 'Write a comment...',
                            filled: true,
                            fillColor: const Color(0xFFF3F4FA),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () {
                          final txt = commentCtrl.text.trim();
                          if (txt.isEmpty) return;
                          setState(() {
                            post.comments.add(
                              _MomentComment(
                                author: 'You',
                                text: txt,
                                timeAgo: 'Just now',
                              ),
                            );
                          });
                          setModalState(() {});
                          commentCtrl.clear();
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFFF9800),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.send_rounded, size: 18),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openComposeSheet() {
    final strings = ref.read(appStringsProvider);
    final controller = TextEditingController();
    Uint8List? pickedBytes;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                      hintText: 'Share your moment...',
                      filled: true,
                      fillColor: const Color(0xFFF4F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            final picked = await ImagePicker().pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 720,
                              imageQuality: 85,
                            );
                            if (picked != null) {
                              final bytes = await picked.readAsBytes();
                              setModalState(() => pickedBytes = bytes);
                            }
                          } catch (_) {}
                        },
                        icon: const Icon(Icons.photo_library_rounded, size: 18),
                        label: Text(
                          pickedBytes == null ? 'Add Photo' : 'Photo Selected ✓',
                        ),
                      ),
                      if (pickedBytes != null) ...[
                        const SizedBox(width: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            pickedBytes!,
                            width: 42,
                            height: 42,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () {
                      final text = controller.text.trim();
                      if (text.isNotEmpty || pickedBytes != null) {
                        setState(() {
                          _posts.insert(
                            0,
                            _MomentPost(
                              id: 'm_${DateTime.now().millisecondsSinceEpoch}',
                              authorName: 'You ✨',
                              timeAgo: 'Just now',
                              caption: text.isEmpty ? '✨' : text,
                              avatarAsset:
                                  'assets/images/moments/moment_rafi.jpg',
                              photoAsset: pickedBytes == null
                                  ? 'assets/images/moments/moment_sadia.jpg'
                                  : null,
                              photoBytes: pickedBytes,
                              likes: 1,
                              isFollowing: true,
                              comments: [],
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
      },
    );
  }

  void _openPostMenu(_MomentPost post) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.visibility_off_outlined,
                  color: Color(0xFF1E2230),
                ),
                title: const Text(
                  'Hide this post',
                  style: TextStyle(color: Color(0xFF1E2230)),
                ),
                onTap: () {
                  setState(() => _posts.removeWhere((p) => p.id == post.id));
                  Navigator.of(sheetContext).pop();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.flag_outlined,
                  color: Color(0xFFEF4444),
                ),
                title: const Text(
                  'Report post',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Post reported to MyVoice moderators.'),
                    ),
                  );
                },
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
    final visible = _visiblePosts;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: CustomScrollView(
                slivers: [
                  // 1. Aurora Header with Following / Featured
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
                          _MomentHeaderTab(
                            label: strings.t('following'),
                            selected: _selectedTab == 0,
                            onTap: () => setState(() => _selectedTab = 0),
                          ),
                          const SizedBox(width: 30),
                          _MomentHeaderTab(
                            label: strings.t('featured'),
                            selected: _selectedTab == 1,
                            onTap: () => setState(() => _selectedTab = 1),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Photo Moments Feed
                  if (visible.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'Follow friends to see their Moments here!',
                          style: TextStyle(
                            color: Color(0xFF8A8F9E),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList.separated(
                      itemCount: visible.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 8,
                        thickness: 8,
                        color: Color(0xFFF2F3F8),
                      ),
                      itemBuilder: (context, index) {
                        final post = visible[index];
                        return Container(
                          color: Colors.white,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Author Row: Photo Avatar + Name + Follow Pill + More Dots
                              Row(
                                children: [
                                  Stack(
                                    children: [
                                      CircleAvatar(
                                        radius: 23,
                                        backgroundColor:
                                            const Color(0xFFEDE9FE),
                                        backgroundImage: post.avatarAsset != null
                                            ? AssetImage(post.avatarAsset!)
                                            : null,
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
                                              width: 1.6,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          post.authorName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF1E2230),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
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
                                          ? const Color(0xFFECEEF4)
                                          : const Color(0xFFFFB703),
                                      foregroundColor: post.isFollowing
                                          ? const Color(0xFF555B6A)
                                          : Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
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
                                  IconButton(
                                    onPressed: () => _openPostMenu(post),
                                    padding: const EdgeInsets.only(left: 4),
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(
                                      Icons.more_horiz_rounded,
                                      color: Color(0xFFB0B5C4),
                                      size: 22,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 11),

                              // Caption
                              Text(
                                post.caption,
                                style: const TextStyle(
                                  color: Color(0xFF1E2230),
                                  fontSize: 14.5,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Vertical 3:4 Portrait Photo Card (tappable fullscreen)
                              if (post.photoBytes != null ||
                                  post.photoAsset != null)
                                GestureDetector(
                                  onTap: () => _openFullScreenPhoto(post),
                                  child: Container(
                                    width: 196,
                                    height: 260,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.1),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: post.photoBytes != null
                                          ? Image.memory(
                                              post.photoBytes!,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.asset(
                                              post.photoAsset!,
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 12),

                              // Bottom Like & Comment Action Row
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
                                    borderRadius: BorderRadius.circular(999),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            post.isLiked
                                                ? Icons.thumb_up_rounded
                                                : Icons.thumb_up_outlined,
                                            size: 19,
                                            color: post.isLiked
                                                ? const Color(0xFFFF4D8D)
                                                : const Color(0xFF9EA3B2),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '${post.likes}',
                                            style: const TextStyle(
                                              color: Color(0xFF8A8F9E),
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  InkWell(
                                    onTap: () =>
                                        _openCommentsSheet(post, strings),
                                    borderRadius: BorderRadius.circular(999),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.chat_bubble_outline_rounded,
                                            size: 19,
                                            color: Color(0xFF9EA3B2),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '${post.comments.length}',
                                            style: const TextStyle(
                                              color: Color(0xFF8A8F9E),
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 110)),
                ],
              ),
            ),
          ),

          // 3. Right-Docked On Live Pill + Compose Photo Moment FAB
          Positioned(
            right: 0,
            bottom: 92,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () => context.push(
                    '/room/${fiveUserTestRoom.id}',
                    extra: fiveUserTestRoom,
                  ),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(999),
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
                    decoration: BoxDecoration(
                      color: const Color(0xEE18113A),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(999),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 15,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.mic_rounded,
                            color: Color(0xFF3E1E94),
                            size: 18,
                          ),
                        ),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '5 Voice Live',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'On Live',
                              style: TextStyle(
                                color: Color(0xFFFFB74D),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: FloatingActionButton(
                    onPressed: _openComposeSheet,
                    backgroundColor: const Color(0xFFFF9800),
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    child: const Icon(Icons.edit_rounded),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MomentHeaderTab extends StatelessWidget {
  const _MomentHeaderTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.72),
              fontSize: selected ? 18 : 15,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          if (selected)
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 20,
              height: 3,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
        ],
      ),
    );
  }
}
