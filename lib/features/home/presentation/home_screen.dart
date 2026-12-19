import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/myvoice_neon_header.dart';
import '../../room/domain/voice_room_models.dart';
import '../../room/domain/voice_room_repository.dart';
import '../../room/presentation/voice_room_providers.dart';
import '../../room/presentation/widgets/voice_room_card.dart';

/// Shared 5-tester Agora RTC live voice test room.
const VoiceRoomItem fiveUserTestRoom = VoiceRoomItem(
  id: 'room-test-5',
  agoraChannelName: 'myvoice_test_room_5',
  title: '৫-জন লাইভ ভয়েস টেস্ট রুম',
  category: 'Live Test',
  hostName: 'Rafi Hasan (User 1)',
  hostInitials: 'U1',
  accentColor: Color(0xFFFF4D8D),
  listenerCount: 5,
  speakerCount: 5,
  description:
      '৫ জন ইউজার একসাথে এই রুমে জয়েন করে সিট নিয়ে সরাসরি কথা বলুন।',
);

/// Home Screen (বাড়ি) with Aurora Indigo-Cyan top tabs, Ranking/Club/CP cards,
/// and Popular Voice Rooms feed.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _topTabKeys = ['mine', 'popular', 'discover'];
  static const _filterIds = ['recommended', 'new_tag', 'Chill', 'Music', 'Gaming'];

  int _selectedTopTab = 1; // popular
  String _selectedFilter = 'recommended';

  List<VoiceRoomItem> get _filteredRooms {
    if (_selectedFilter == 'recommended' || _selectedFilter == 'new_tag') {
      return sampleVoiceRooms;
    }
    return sampleVoiceRooms
        .where((room) => room.category == _selectedFilter)
        .toList();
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

                      if (repo == null) {
                        final newRoom = VoiceRoomItem(
                          id: 'room-custom',
                          agoraChannelName: 'myvoice_test_room_5',
                          title: title,
                          category: selectedCategory,
                          hostName: 'You',
                          hostInitials: 'ME',
                          accentColor: AppColors.primary,
                          listenerCount: 1,
                          speakerCount: 1,
                          description: 'Live voice room created just now.',
                        );
                        Navigator.of(sheetContext).pop();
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
                          description: 'Live voice room on MyVoice',
                        );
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
    final rooms = _filteredRooms;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      body: CustomScrollView(
        slivers: [
          // Custom Neon Concert Wave Header
          SliverToBoxAdapter(
            child: MyVoiceNeonHeader(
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
                      onTap: () => context.push(
                        '/room/${fiveUserTestRoom.id}',
                        extra: fiveUserTestRoom,
                      ),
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
                      onTap: () => context.go(AppRoutes.messages),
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

          // Highlighted 5-Person Live Agora Test Room Banner
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
            sliver: SliverToBoxAdapter(
              child: InkWell(
                onTap: () => context.push(
                  '/room/${fiveUserTestRoom.id}',
                  extra: fiveUserTestRoom,
                ),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.28),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.spatial_audio_off_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.t('test_room_title'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              strings.t('test_room_sub'),
                              style: const TextStyle(
                                color: Color(0xEEFFFFFF),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE042),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          strings.t('join'),
                          style: const TextStyle(
                            color: Color(0xFF2B1B5E),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Popular Voice Rooms Header
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      strings.t('popular_rooms'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1E2230),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _openCreateRoomSheet,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(strings.t('go_live')),
                  ),
                ],
              ),
            ),
          ),

          // Responsive 2-Column Visual Room Cover Grid
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 96),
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
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 82,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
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
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(icon, color: Colors.white, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
