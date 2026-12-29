import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// Renders the Profile Showcase Hero Background supporting:
/// 1. Auto-playing looping muted uploaded Video (`coverVideoPath`),
/// 2. Uploaded Image or Animated GIF (`coverBytes` — Flutter natively animates GIFs),
/// 3. Built-in 3D Animated Live Themes (`aurora`, `galaxy`, `golden_rain`, `neon_wave`).
class ProfileBackgroundMedia extends StatefulWidget {
  const ProfileBackgroundMedia({
    super.key,
    this.coverBytes,
    this.coverVideoPath,
    this.animatedTheme,
  });

  final Uint8List? coverBytes;
  final String? coverVideoPath;
  final String? animatedTheme;

  @override
  State<ProfileBackgroundMedia> createState() => _ProfileBackgroundMediaState();
}

class _ProfileBackgroundMediaState extends State<ProfileBackgroundMedia>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _videoCtrl;
  bool _videoReady = false;
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _initVideoIfNeeded();
  }

  @override
  void didUpdateWidget(covariant ProfileBackgroundMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coverVideoPath != widget.coverVideoPath) {
      _disposeVideo();
      _initVideoIfNeeded();
    }
  }

  Future<void> _initVideoIfNeeded() async {
    final path = widget.coverVideoPath;
    if (path == null || path.isEmpty || kIsWeb) return;
    try {
      final file = File(path);
      if (!file.existsSync()) return;
      final ctrl = VideoPlayerController.file(file);
      _videoCtrl = ctrl;
      await ctrl.initialize();
      await ctrl.setLooping(true);
      await ctrl.setVolume(0);
      await ctrl.play();
      if (mounted) {
        setState(() => _videoReady = true);
      }
    } catch (_) {
      // Fallback gracefully to animated gradient if codec/file fails
    }
  }

  void _disposeVideo() {
    _videoReady = false;
    _videoCtrl?.dispose();
    _videoCtrl = null;
  }

  @override
  void dispose() {
    _disposeVideo();
    _animCtrl.dispose();
    super.dispose();
  }

  List<Color> _themePalette(String? theme) {
    switch (theme) {
      case 'galaxy':
        return const [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)];
      case 'golden_rain':
        return const [Color(0xFF1F1206), Color(0xFF78350F), Color(0xFFD97706)];
      case 'neon_wave':
        return const [Color(0xFF091E3A), Color(0xFF2F80ED), Color(0xFF18D29B)];
      case 'aurora':
      default:
        return const [Color(0xFF1E1042), Color(0xFF3B1A7A), Color(0xFF0E7490)];
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Auto-playing looping Background Video
    if (_videoReady && _videoCtrl != null && _videoCtrl!.value.isInitialized) {
      final size = _videoCtrl!.value.size;
      return Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: size.width > 0 ? size.width : 1280,
              height: size.height > 0 ? size.height : 720,
              child: VideoPlayer(_videoCtrl!),
            ),
          ),
          _darkReadabilityScrim(),
        ],
      );
    }

    // 2. Uploaded Photo or Animated GIF
    if (widget.coverBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(
            widget.coverBytes!,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
          _darkReadabilityScrim(),
        ],
      );
    }

    // 3. Built-in Animated Live Background Theme (Aurora / Galaxy / Golden / Neon)
    final palette = _themePalette(widget.animatedTheme);
    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, _) {
        final t = _animCtrl.value * 2 * math.pi;
        return Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(math.cos(t) * 0.6, -1.0),
                  end: Alignment(math.sin(t) * 0.6, 1.0),
                  colors: palette,
                ),
              ),
            ),
            // Floating luminous aurora orbs
            CustomPaint(
              painter: _SparkleOrbsPainter(progress: _animCtrl.value),
            ),
            _darkReadabilityScrim(),
          ],
        );
      },
    );
  }

  Widget _darkReadabilityScrim() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.45, 1.0],
          colors: [
            Colors.black.withValues(alpha: 0.35),
            Colors.black.withValues(alpha: 0.28),
            Colors.black.withValues(alpha: 0.68),
          ],
        ),
      ),
    );
  }
}

class _SparkleOrbsPainter extends CustomPainter {
  const _SparkleOrbsPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 14; i++) {
      final seed = i * 0.73;
      final x = ((math.sin(seed * 4.1 + progress * 2 * math.pi) * 0.5) + 0.5) *
          size.width;
      final y = ((1.0 - ((progress + (i * 0.08)) % 1.0)) * size.height);
      final radius = 2.0 + (i % 3) * 1.4;
      paint.color = Colors.white.withValues(alpha: 0.16 + ((i % 4) * 0.06));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleOrbsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
