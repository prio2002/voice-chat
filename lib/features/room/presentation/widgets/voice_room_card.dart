import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/voice_room_models.dart';

/// Original Fun Star 2-column visual voice room cover card with Aurora frame,
/// room level badge, live equalizer listener counter, and Bangladesh flag title.
class VoiceRoomCard extends StatelessWidget {
  const VoiceRoomCard({super.key, required this.room});

  final VoiceRoomItem room;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/room/${room.id}', extra: room),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Square Cover Art with Crisp White Frame & Soft Drop Shadow
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.10),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Artwork cover (or smooth fallback gradient)
                    if (room.coverAsset != null)
                      Image.asset(
                        room.coverAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _fallbackCover(),
                      )
                    else
                      _fallbackCover(),

                    // Subtle bottom vignette for crisp badge contrast
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.55, 1.0],
                          colors: [Colors.transparent, Color(0xC80D0B1A)],
                        ),
                      ),
                    ),

                    // Top-left Tag Pill (LIVE / 🔥 HOT / 👑 VIP)
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: room.badgeTag.toUpperCase() == 'HOT'
                                ? const [Color(0xFFFF2E88), Color(0xFFFF5E3A)]
                                : room.badgeTag.toUpperCase() == 'VIP'
                                ? const [Color(0xFFA855F7), Color(0xFFEC4899)]
                                : const [Color(0xFF1D8BFF), Color(0xFF0EA5E9)],
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (room.badgeTag.toUpperCase() == 'HOT') ...[
                              const Icon(
                                Icons.local_fire_department_rounded,
                                color: Colors.white,
                                size: 11,
                              ),
                              const SizedBox(width: 2),
                            ] else if (room.badgeTag.toUpperCase() ==
                                'VIP') ...[
                              const Icon(
                                Icons.workspace_premium_rounded,
                                color: Colors.white,
                                size: 11,
                              ),
                              const SizedBox(width: 2),
                            ],
                            Text(
                              room.badgeTag,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Top-right Room Level Badge
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xCC131126),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF00D4FF)
                                .withValues(alpha: 0.75),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 11,
                              color: Color(0xFF00D4FF),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${room.roomLevel}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom-left Host Seat Counter Pill
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.mic_rounded,
                              size: 11,
                              color: Color(0xFF22C55E),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${room.speakerCount}/8',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom-right Live Equalizer + Listener Count
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.graphic_eq_rounded,
                              size: 12,
                              color: Color(0xFF00D4FF),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${room.listenerCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),

          // Bangladesh Flag + Room Title
          Row(
            children: [
              Container(
                width: 18,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF006A4E),
                  borderRadius: BorderRadius.circular(2.5),
                ),
                child: Center(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF42A41),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  room.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF181A2A),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fallbackCover() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [room.accentColor, const Color(0xFF1A1042)],
        ),
      ),
      child: Center(
        child: Text(
          room.hostInitials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
