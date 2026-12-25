import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/voice_room_models.dart';
import 'voice_room_providers.dart';
import 'widgets/voice_room_card.dart';

/// Dedicated Voice Room List screen with live search and filtering.
class VoiceRoomListScreen extends ConsumerStatefulWidget {
  const VoiceRoomListScreen({super.key});

  @override
  ConsumerState<VoiceRoomListScreen> createState() => _VoiceRoomListScreenState();
}

class _VoiceRoomListScreenState extends ConsumerState<VoiceRoomListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VoiceRoomItem> _filter(List<VoiceRoomItem> allRooms) {
    if (_query.isEmpty) return allRooms;
    final lower = _query.toLowerCase();
    return allRooms.where((room) {
      return room.title.toLowerCase().contains(lower) ||
          room.category.toLowerCase().contains(lower) ||
          room.hostName.toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final allRooms = ref.watch(liveRoomsProvider);
    final rooms = _filter(allRooms);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Voice Rooms'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search rooms, hosts, or topics...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: rooms.isEmpty
                  ? Center(
                      child: Text(
                        _query.isEmpty
                            ? 'এখনো কোনো লাইভ ভয়েস রুম তৈরি করা হয়নি।'
                            : 'No voice rooms match "$_query"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: rooms.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.84,
                      ),
                      itemBuilder: (context, index) =>
                          VoiceRoomCard(room: rooms[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
