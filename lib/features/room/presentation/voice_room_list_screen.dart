import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/voice_room_models.dart';
import 'widgets/voice_room_card.dart';

/// Dedicated Voice Room List screen with live search and filtering.
class VoiceRoomListScreen extends StatefulWidget {
  const VoiceRoomListScreen({super.key});

  @override
  State<VoiceRoomListScreen> createState() => _VoiceRoomListScreenState();
}

class _VoiceRoomListScreenState extends State<VoiceRoomListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VoiceRoomItem> get _matchingRooms {
    if (_query.isEmpty) return sampleVoiceRooms;
    final lower = _query.toLowerCase();
    return sampleVoiceRooms.where((room) {
      return room.title.toLowerCase().contains(lower) ||
          room.category.toLowerCase().contains(lower) ||
          room.hostName.toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rooms = _matchingRooms;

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
                        'No voice rooms match "$_query"',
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
