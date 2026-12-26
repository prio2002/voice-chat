import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../profile/presentation/profile_customization_provider.dart';

/// Continuously animated glowing 3D Avatar Frame ring with orbiting sparkle dots.
class AnimatedAvatarFrameRing extends StatefulWidget {
  const AnimatedAvatarFrameRing({
    super.key,
    required this.frame,
    required this.size,
    this.avatarBytes,
    this.initials = 'FM',
  });

  final AvatarFrame frame;
  final double size;
  final Uint8List? avatarBytes;
  final String initials;

  @override
  State<AnimatedAvatarFrameRing> createState() =>
      _AnimatedAvatarFrameRingState();
}

class _AnimatedAvatarFrameRingState extends State<AnimatedAvatarFrameRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.frame.colors.length >= 2
        ? [...widget.frame.colors, widget.frame.colors.first]
        : [const Color(0xFF7C4DFF), const Color(0xFFEC4899), const Color(0xFF7C4DFF)];
    final ringThickness = (widget.size * 0.085).clamp(4.0, 10.0);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          final angle = _ctrl.value * 2 * math.pi;
          final pulse = 0.85 + (0.15 * math.sin(angle * 2));
          final orbitRadius = widget.size * 0.45;
          return Stack(
            alignment: Alignment.center,
            children: [
              // Outer pulsing aura glow
              Container(
                width: widget.size * 0.96,
                height: widget.size * 0.96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colors.first.withValues(alpha: 0.45 * pulse),
                      blurRadius: 16 * pulse,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: colors[1].withValues(alpha: 0.35 * pulse),
                      blurRadius: 24 * pulse,
                    ),
                  ],
                ),
              ),

              // Rotating sweep gradient metallic ring
              Transform.rotate(
                angle: angle,
                child: Container(
                  width: widget.size * 0.94,
                  height: widget.size * 0.94,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(colors: colors),
                  ),
                ),
              ),

              // Inner avatar cutout
              Container(
                width: widget.size * 0.94 - (ringThickness * 2),
                height: widget.size * 0.94 - (ringThickness * 2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF171936),
                ),
                padding: const EdgeInsets.all(2.5),
                child: ClipOval(
                  child: widget.avatarBytes != null
                      ? Image.memory(widget.avatarBytes!, fit: BoxFit.cover)
                      : Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF4C1D95), Color(0xFF2563EB)],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              widget.initials,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: widget.size * 0.24,
                              ),
                            ),
                          ),
                        ),
                ),
              ),

              // Orbiting sparkle gem #1
              Transform.translate(
                offset: Offset(
                  math.cos(angle) * orbitRadius,
                  math.sin(angle) * orbitRadius,
                ),
                child: Container(
                  width: widget.size * 0.11,
                  height: widget.size * 0.11,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: colors.first,
                        blurRadius: 8,
                        spreadRadius: 1.5,
                      ),
                    ],
                  ),
                ),
              ),

              // Orbiting sparkle gem #2 (opposite side)
              Transform.translate(
                offset: Offset(
                  math.cos(angle + math.pi) * orbitRadius,
                  math.sin(angle + math.pi) * orbitRadius,
                ),
                child: Container(
                  width: widget.size * 0.085,
                  height: widget.size * 0.085,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFDE047),
                    boxShadow: [
                      BoxShadow(
                        color: colors[1],
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Continuously animated floating 3D Entrance Vehicle emblem for Store cards.
class AnimatedVehicleEmblem extends StatefulWidget {
  const AnimatedVehicleEmblem({
    super.key,
    required this.vehicle,
    this.size = 74,
  });

  final EntranceVehicle vehicle;
  final double size;

  @override
  State<AnimatedVehicleEmblem> createState() => _AnimatedVehicleEmblemState();
}

class _AnimatedVehicleEmblemState extends State<AnimatedVehicleEmblem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final dy = math.sin(_ctrl.value * math.pi) * -5.0;
        final scale = 0.96 + (_ctrl.value * 0.08);
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.vehicle.colors,
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.45),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.vehicle.colors.first.withValues(alpha: 0.45),
                    blurRadius: 16,
                    spreadRadius: 1,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                widget.vehicle.icon,
                color: Colors.white,
                size: widget.size * 0.48,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Live Animated Profile Frame Preview Modal with Buy / Equip action.
Future<void> showAnimatedFramePreviewSheet({
  required BuildContext context,
  required AvatarFrame frame,
  required bool isOwned,
  required bool isEquipped,
  required Uint8List? avatarBytes,
  required String displayName,
  required VoidCallback onBuyOrEquip,
}) {
  final initials = displayName.trim().isNotEmpty
      ? displayName.trim()[0].toUpperCase()
      : 'F';
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF14132C),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  '✨ LIVE ANIMATED FRAME PREVIEW',
                  style: TextStyle(
                    color: Color(0xFFFDE047),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Live rotating 3D Frame wrapped around user's real avatar
              AnimatedAvatarFrameRing(
                frame: frame,
                size: 146,
                avatarBytes: avatarBytes,
                initials: initials,
              ),
              const SizedBox(height: 16),
              Text(
                displayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                frame.name,
                style: const TextStyle(
                  color: Color(0xFFFDE047),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                frame.priceDiamonds == 0
                    ? 'FREE • 3D Animated Profile Halo'
                    : '💎 ${frame.priceDiamonds} Diamonds • 30 Days Animated',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'বন্ধ করুন',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: isEquipped
                          ? null
                          : () {
                              Navigator.of(sheetCtx).pop();
                              onBuyOrEquip();
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: const Color(0xFF2B1303),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isEquipped
                            ? 'সক্রিয় আছে (Equipped)'
                            : isOwned
                                ? 'ব্যবহার করুন (Equip)'
                                : frame.priceDiamonds == 0
                                    ? 'ফ্রি নিন ও সেট করুন'
                                    : 'কিনুন (💎 ${frame.priceDiamonds})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Full-Screen Animated Voice Room Entrance Vehicle Preview Dialog.
Future<void> showAnimatedVehiclePreviewDialog({
  required BuildContext context,
  required EntranceVehicle vehicle,
  required bool isOwned,
  required bool isEquipped,
  required String displayName,
  required VoidCallback onBuyOrEquip,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    builder: (dialogCtx) => _AnimatedVehicleEntrancePreviewDialog(
      vehicle: vehicle,
      isOwned: isOwned,
      isEquipped: isEquipped,
      displayName: displayName,
      onBuyOrEquip: () {
        Navigator.of(dialogCtx).pop();
        onBuyOrEquip();
      },
    ),
  );
}

class _AnimatedVehicleEntrancePreviewDialog extends StatefulWidget {
  const _AnimatedVehicleEntrancePreviewDialog({
    required this.vehicle,
    required this.isOwned,
    required this.isEquipped,
    required this.displayName,
    required this.onBuyOrEquip,
  });

  final EntranceVehicle vehicle;
  final bool isOwned;
  final bool isEquipped;
  final String displayName;
  final VoidCallback onBuyOrEquip;

  @override
  State<_AnimatedVehicleEntrancePreviewDialog> createState() =>
      _AnimatedVehicleEntrancePreviewDialogState();
}

class _AnimatedVehicleEntrancePreviewDialogState
    extends State<_AnimatedVehicleEntrancePreviewDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryCtrl;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1446), Color(0xFF0E0B26)],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: widget.vehicle.colors.first.withValues(alpha: 0.55),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.vehicle.colors.first.withValues(alpha: 0.35),
              blurRadius: 30,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    '🚀 LIVE ENTRANCE EFFECT',
                    style: TextStyle(
                      color: Color(0xFFFDE047),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Animated Voice Room Entrance Stage
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Container(
                height: 190,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      widget.vehicle.colors.first.withValues(alpha: 0.42),
                      const Color(0xFF0B0A1E),
                    ],
                  ),
                ),
                child: AnimatedBuilder(
                  animation: _entryCtrl,
                  builder: (context, _) {
                    final t = _entryCtrl.value;
                    // Smooth fly-in from left, hover center, zoom out right
                    final xOffset = t < 0.25
                        ? -160 * (1 - (t / 0.25))
                        : t > 0.85
                            ? 160 * ((t - 0.85) / 0.15)
                            : math.sin((t - 0.25) * 14) * 6;
                    final yOffset = math.sin(t * 2 * math.pi) * 8;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Glowing speed trail lines
                        Positioned(
                          left: 16,
                          right: 16,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  widget.vehicle.colors.first
                                      .withValues(alpha: 0.7),
                                  widget.vehicle.colors.last
                                      .withValues(alpha: 0.8),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Moving 3D Vehicle Emblem
                        Transform.translate(
                          offset: Offset(xOffset, yOffset - 12),
                          child: AnimatedVehicleEmblem(
                            vehicle: widget.vehicle,
                            size: 92,
                          ),
                        ),
                        // Room Entrance Banner
                        Positioned(
                          bottom: 14,
                          left: 14,
                          right: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: widget.vehicle.colors,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '👑 ${widget.displayName} রুমে প্রবেশ করেছেন — ${widget.vehicle.name}!',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),
            Text(
              widget.vehicle.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '💎 ${widget.vehicle.priceDiamonds} Diamonds • ${widget.vehicle.category} Animated Ride',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: widget.isEquipped ? null : widget.onBuyOrEquip,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: const Color(0xFF2B1303),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: Icon(
                  widget.isOwned
                      ? Icons.check_circle_rounded
                      : Icons.shopping_bag_rounded,
                  size: 18,
                ),
                label: Text(
                  widget.isEquipped
                      ? 'বর্তমানে সক্রিয় (Equipped)'
                      : widget.isOwned
                          ? 'ব্যবহার করুন (Equip)'
                          : 'কিনুন ও সেট করুন (💎 ${widget.vehicle.priceDiamonds})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
