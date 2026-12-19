import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Animated avatar with a pulsing gradient ring when the user is speaking.
class AnimatedSpeakerAvatar extends StatefulWidget {
  const AnimatedSpeakerAvatar({
    super.key,
    required this.initials,
    required this.color,
    this.size = 64,
    this.isSpeaking = false,
    this.isMuted = false,
    this.isHost = false,
    this.isOnline = false,
  });

  final String initials;
  final Color color;
  final double size;
  final bool isSpeaking;
  final bool isMuted;
  final bool isHost;
  final bool isOnline;

  @override
  State<AnimatedSpeakerAvatar> createState() => _AnimatedSpeakerAvatarState();
}

class _AnimatedSpeakerAvatarState extends State<AnimatedSpeakerAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.isSpeaking && !widget.isMuted) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedSpeakerAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldPulse = widget.isSpeaking && !widget.isMuted;
    if (shouldPulse && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldPulse && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeSpeaking = widget.isSpeaking && !widget.isMuted;

    return SizedBox(
      width: widget.size + 12,
      height: widget.size + 12,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (activeSpeaking)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final spread = 4.0 + (_controller.value * 6.0);
                return Container(
                  width: widget.size + spread,
                  height: widget.size + spread,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.brandGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentPink.withValues(
                          alpha: 0.25 + (_controller.value * 0.25),
                        ),
                        blurRadius: 12 + (_controller.value * 8),
                      ),
                    ],
                  ),
                );
              },
            ),
          Container(
            width: widget.size,
            height: widget.size,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: activeSpeaking || widget.isHost
                  ? AppColors.brandGradient
                  : null,
              border: activeSpeaking || widget.isHost
                  ? null
                  : Border.all(color: AppColors.border, width: 1.5),
            ),
            child: CircleAvatar(
              backgroundColor: widget.color,
              child: Text(
                widget.initials,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: widget.size * 0.32,
                ),
              ),
            ),
          ),
          if (widget.isMuted)
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic_off_rounded,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            )
          else if (widget.isHost)
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  gradient: AppColors.liveBadgeGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            )
          else if (widget.isOnline)
            Positioned(
              right: 4,
              bottom: 4,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
