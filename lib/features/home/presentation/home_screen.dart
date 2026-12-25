import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/myvoice_neon_header.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../room/domain/voice_room_models.dart';
import '../../room/domain/voice_room_repository.dart';
import '../../room/presentation/voice_room_providers.dart';
import '../../room/presentation/widgets/voice_room_card.dart';
import '../../tasks/data/daily_reward_service.dart';
import '../../tasks/presentation/daily_reward_dialog.dart';

/// Home Screen (বাড়ি) with Aurora Indigo-Cyan top tabs, Ranking/Club/CP cards,
/// and live user-created Voice Rooms feed.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _topTabKeys = ['mine', 'popular'];
  static const _filterIds = ['recommended', 'new_tag'];
  static String? _lastAutoPromptedUserId;

  int _selectedTopTab = 1; // popular
  String _selectedFilter = 'recommended';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowDailyRewardPopup();
    });
  }

  Future<void> _maybeShowDailyRewardPopup() async {
    if (!mounted) return;
    final userId = ref.read(authControllerProvider).user?.id ?? 'guest';
    if (_lastAutoPromptedUserId == userId) return;
    _lastAutoPromptedUserId = userId;

    final status = await DailyRewardService.load(userId);
    if (!mounted) return;
    if (status.isClaimedToday(DateTime.now())) return;

    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    await showDailyRewardDialog(
      context,
      userId: userId,
      initialStatus: status,
    );
  }

  List<VoiceRoomItem> _filterRooms(List<VoiceRoomItem> allRooms, String? myName) {
    var list = allRooms;
    if (_selectedTopTab == 0 && myName != null && myName.isNotEmpty) {
      list = list.where((room) => room.hostName == myName).toList();
    }
    if (_selectedFilter == 'recommended' || _selectedFilter == 'new_tag') {
      return list;
    }
    return list.where((room) => room.category == _selectedFilter).toList();
  }

  void _openCreateRoomSheet() {
    final titleController = TextEditingController();
    String selectedCategory = 'Chill';
    bool isCreating = false;
    String? errorText;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'নতুন ভয়েস রুম তৈরি করুন',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (errorText != null) ...[
                    Text(
                      errorText!,
                      style: const TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'রুমের নাম (Room Title)',
                      hintText: 'e.g. Evening Bangla Adda',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Chill', 'Music', 'Gaming', 'Learn', 'Sports']
                        .map((cat) {
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selectedCategory == cat,
                        onSelected: (_) {
                          setModalState(() => selectedCategory = cat);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  GradientButton(
                    label: 'Go Live Now',
                    icon: Icons.mic_rounded,
                    isLoading: isCreating,
                    onPressed: () async {
                      final title = titleController.text.trim().isEmpty
                          ? 'My Live Voice Room'
                          : titleController.text.trim();
                      final repo = ref.read(voiceRoomRepositoryProvider);
                      final currentUser = ref.read(authControllerProvider).user;
                      final hostName = currentUser?.displayName ?? 'Host';
                      final hostInitials = currentUser?.initials ?? 'ME';

                      if (repo == null) {
                        final ts = DateTime.now().millisecondsSinceEpoch;
                        final newRoom = VoiceRoomItem(
                          id: 'room-$ts',
                          agoraChannelName: 'funmela_room_$ts',
                          title: title,
                          category: selectedCategory,
                          hostName: hostName,
                          hostInitials: hostInitials,
                          accentColor: AppColors.primary,
                          listenerCount: 1,
                          speakerCount: 1,
                          roomLevel: 1,
                          badgeTag: 'LIVE',
                          description: 'Live voice room hosted by $hostName.',
                        );
                        await ref
                            .read(liveRoomsProvider.notifier)
                            .addRoom(newRoom);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                        if (mounted) {
                          this.context.push('/room/${newRoom.id}', extra: newRoom);
                        }
                        return;
                      }

                      setModalState(() {
                        isCreating = true;
                        errorText = null;
                      });
                      try {
                        final created = await repo.createRoom(
                          title: title,
                          category: selectedCategory,
                          description: 'Live voice room on FunMela',
                        );
                        await ref
                            .read(liveRoomsProvider.notifier)
                            .addRoom(created);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                        if (mounted) {
                          this.context.push('/room/${created.id}', extra: created);
                        }
                      } on VoiceRoomFailure catch (e) {
                        setModalState(() {
                          isCreating = false;
                          errorText = e.message;
                        });
                      } catch (_) {
                        setModalState(() {
                          isCreating = false;
                          errorText = 'Failed to create room. Please try again.';
                        });
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final allRooms = ref.watch(liveRoomsProvider);
    final myName = ref.watch(authControllerProvider).user?.displayName;
    final rooms = _filterRooms(allRooms, myName);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      body: CustomScrollView(
        slivers: [
          // Custom Neon Concert Wave Header
          SliverToBoxAdapter(
            child: FunMelaNeonHeader(
              tabs: _topTabKeys.map(strings.t).toList(),
              selectedIndex: _selectedTopTab,
              onTabSelected: (i) => setState(() => _selectedTopTab = i),
              leadingIcon: Icons.add_home_work_rounded,
              leadingTooltip: strings.t('create_game_room'),
              onLeadingTap: _openCreateRoomSheet,
              trailingIcon: Icons.search_rounded,
              trailingTooltip: strings.t('discover'),
              onTrailingTap: () => context.push(AppRoutes.rooms),
            ),
          ),

          // 3 Feature Promo Cards: Ranking, Club, CP
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _PromoTile(
                      title: strings.t('ranking'),
                      subtitle: 'TOP 3',
                      icon: Icons.emoji_events_rounded,
                      colors: const [Color(0xFFFFC107), Color(0xFFFF9800)],
                      onTap: () => context.push(AppRoutes.rooms),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PromoTile(
                      title: strings.t('club'),
                      subtitle: 'FAMILY',
                      icon: Icons.groups_rounded,
                      colors: const [Color(0xFF29B6F6), Color(0xFF0288D1)],
                      onTap: _openCreateRoomSheet,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PromoTile(
                      title: strings.t('cp'),
                      subtitle: 'COUPLE',
                      icon: Icons.favorite_rounded,
                      colors: const [Color(0xFFFF6B9D), Color(0xFFE91E63)],
                      onTap: () => context.push(AppRoutes.friends),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Filter Pills
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                scrollDirection: Axis.horizontal,
                itemCount: _filterIds.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filterId = _filterIds[index];
                  final label = (filterId == 'recommended' || filterId == 'new_tag')
                      ? strings.t(filterId)
                      : filterId;
                  final selected = _selectedFilter == filterId;
                  return InkWell(
                    onTap: () => setState(() => _selectedFilter = filterId),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFFFFE042)
                            : const Color(0xFFE6E8EE),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: selected
                              ? const Color(0xFF222222)
                              : const Color(0xFF666B7A),
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Live Rooms Grid or Clean Empty State
          if (rooms.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 96),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 34,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF7C4DFF).withValues(alpha: 0.14),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1F1644).withValues(alpha: 0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7C4DFF), Color(0xFF00D4FF)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7C4DFF)
                                  .withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.mic_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'এখনো কোনো লাইভ ভয়েস রুম নেই',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF1E2230),
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'নিজের রুম তৈরি করুন এবং অন্য ইউজারদের সাথে রিয়েল-টাইম ভয়েস চ্যাট শুরু করুন।',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      GradientButton(
                        label: 'নতুন রুম তৈরি করুন',
                        icon: Icons.add_rounded,
                        onPressed: _openCreateRoomSheet,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 96),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.crossAxisExtent;
                  final crossAxisCount = width >= 1000
                      ? 4
                      : width >= 640
                          ? 3
                          : 2;

                  return SliverGrid.builder(
                    itemCount: rooms.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.84,
                    ),
                    itemBuilder: (context, index) =>
                        VoiceRoomCard(room: rooms[index]),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PromoTile extends StatelessWidget {
  const _PromoTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 88,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFFFF3C4).withValues(alpha: 0.65),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.36),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // 3D top-left specular highlight
            Positioned(
              top: -18,
              left: -14,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.32),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(
                          color: Color(0x33000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          subtitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      // 3D Metallic Medallion Icon
                      Container(
                        width: 30,
                        height: 30,
                        padding: const EdgeInsets.all(1.8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFFF8E1),
                              Color(0xFFF59E0B),
                              Color(0xFFB45309),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              center: const Alignment(-0.3, -0.35),
                              colors: [
                                Colors.white.withValues(alpha: 0.95),
                                colors.first.withValues(alpha: 0.25),
                              ],
                            ),
                          ),
                          child: Icon(icon, color: colors.last, size: 16),
                        ),
                      ),
                    ],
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
