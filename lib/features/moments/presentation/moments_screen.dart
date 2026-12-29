import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/demo_showcase_config.dart';
import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/myvoice_neon_header.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_customization_provider.dart';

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
    this.avatarBytes,
    this.photoBytes,
    this.photoAsset,
    this.isFollowing = false,
  });

  final String id;
  final String authorName;
  final String timeAgo;
  final String caption;
  final Uint8List? avatarBytes;
  final Uint8List? photoBytes;
  final String? photoAsset;
  int likes;
  final List<_MomentComment> comments;
  bool isFollowing;
  bool isLiked = false;
}

/// Fun Star Moments Social Photo Feed (মুহূর্ত).
/// Displays showcase moments when [kEnableShowcaseDemoData] is enabled.
class MomentsScreen extends ConsumerStatefulWidget {
  const MomentsScreen({super.key});

  @override
  ConsumerState<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends ConsumerState<MomentsScreen> {
  int _selectedTab = 1; // 0 = Following, 1 = Featured

  late final List<_MomentPost> _posts = kEnableShowcaseDemoData
      ? [
          _MomentPost(
            id: 'demo-moment-1',
            authorName: 'Nadia Islam',
            timeAgo: '12m ago',
            caption:
                'আজকের Fun Star লাইভ মিউজিক রুমে দারুণ সময় কাটলো! সবাই চলে আসো গানের আড্ডায় 🎵✨',
            photoAsset: 'assets/images/moments/moment_nadia.jpg',
            likes: 342,
            isFollowing: true,
            comments: [
              const _MomentComment(
                author: 'Rafi Hasan',
                text: 'অসাধারণ গান ছিল আজকে! 🔥',
                timeAgo: '8m ago',
              ),
              const _MomentComment(
                author: 'Sadia Noor',
                text: 'রুমের ভাইব জাস্ট ওয়াও 💖',
                timeAgo: '4m ago',
              ),
            ],
          ),
          _MomentPost(
            id: 'demo-moment-2',
            authorName: 'Rafi Hasan',
            timeAgo: '38m ago',
            caption:
                'ROYAL BENGAL ফ্যামিলি এই সপ্তাহে TOP 1! সবাইকে অনেক ধন্যবাদ আমাদের সাপোর্ট করার জন্য 👑🇧🇩',
            photoAsset: 'assets/images/moments/moment_rafi.jpg',
            likes: 518,
            isFollowing: true,
            comments: [
              const _MomentComment(
                author: 'Tanvir Ahmed',
                text: 'Congrats bro! Top 1 forever 🏆',
                timeAgo: '25m ago',
              ),
            ],
          ),
          _MomentPost(
            id: 'demo-moment-3',
            authorName: 'Tanvir Ahmed',
            timeAgo: '2h ago',
            caption:
                'নতুন গোল্ডেন লায়ন ভিআইপি এন্ট্রি ফ্রেম আনলক করলাম! কেমন লাগছে সবাই বলো 🦁💎',
            photoAsset: 'assets/images/moments/moment_tanvir.jpg',
            likes: 276,
            isFollowing: false,
            comments: [
              const _MomentComment(
                author: 'Mehedi Hasan',
                text: 'রয়্যাল লুক ভাই! 🔥',
                timeAgo: '1h ago',
              ),
            ],
          ),
          _MomentPost(
            id: 'demo-moment-4',
            authorName: 'Sadia Noor',
            timeAgo: '4h ago',
            caption:
                'লুডু চ্যাম্পিয়নশিপ জিতলাম! পরের ম্যাচে কে চ্যালেঞ্জ করবে? 🎲🏆',
            photoAsset: 'assets/images/moments/moment_sadia.jpg',
            likes: 189,
            isFollowing: true,
            comments: [],
          ),
          _MomentPost(
            id: 'demo-moment-5',
            authorName: 'Mehedi Hasan',
            timeAgo: '6h ago',
            caption:
                'সন্ধ্যার কফি আর Fun Star-এ বন্ধুদের সাথে আড্ডা ☕🌙',
            photoAsset: 'assets/images/moments/moment_mehedi.jpg',
            likes: 164,
            isFollowing: false,
            comments: [],
          ),
        ]
      : [];

  List<_MomentPost> get _visiblePosts {
    if (_selectedTab == 0) {
      return _posts.where((p) => p.isFollowing).toList();
    }
    return _posts;
  }

  void _openFullScreenPhoto(_MomentPost post) {
    if (post.photoBytes == null && post.photoAsset == null) return;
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
                        final authUser = ref.read(authControllerProvider).user;
                        final custom = ref.read(profileCustomizationProvider);
                        final authorName = custom.customDisplayName ??
                            authUser?.displayName ??
                            'Fun Star User';
                        setState(() {
                          _posts.insert(
                            0,
                            _MomentPost(
                              id: 'm_${DateTime.now().millisecondsSinceEpoch}',
                              authorName: authorName,
                              timeAgo: 'Just now',
                              caption: text,
                              avatarBytes: custom.avatarBytes,
                              photoBytes: pickedBytes,
                              likes: 0,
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
                      content: Text('Post reported to Fun Star moderators.'),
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
                  // 1. Custom Neon Concert Wave Header with Following / Featured
                  SliverToBoxAdapter(
                    child: MyVoiceNeonHeader(
                      tabs: [strings.t('following'), strings.t('featured')],
                      selectedIndex: _selectedTab,
                      onTabSelected: (i) => setState(() => _selectedTab = i),
                    ),
                  ),

                  // 2. Photo Moments Feed
                  if (visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.photo_library_outlined,
                                size: 52,
                                color: Color(0xFF9CA3AF),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'এখনো কোনো মোমেন্ট পোস্ট করা হয়নি',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF1E2230),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'নিজের ছবি ও স্ট্যাটাস শেয়ার করে শুরু করুন।',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF8A8F9E),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _openComposeSheet,
                                icon: const Icon(Icons.add_a_photo_rounded),
                                label: const Text('প্রথম পোস্ট করুন'),
                              ),
                            ],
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
                                        backgroundImage: post.avatarBytes != null
                                            ? MemoryImage(post.avatarBytes!)
                                            : null,
                                        child: post.avatarBytes == null
                                            ? Text(
                                                post.authorName.isNotEmpty
                                                    ? post.authorName[0]
                                                        .toUpperCase()
                                                    : 'U',
                                                style: const TextStyle(
                                                  color: Color(0xFF5B21B6),
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              )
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
                  onTap: () => context.push(AppRoutes.rooms),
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
