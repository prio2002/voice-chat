import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_speaker_avatar.dart';
import '../../../core/widgets/glass_card.dart';
import '../../auth/presentation/auth_providers.dart';

/// User Profile screen displaying active authenticated profile and sign-out action.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    final displayName = user?.displayName ?? 'Prio Sarkar';
    final username = user?.username ?? 'prio_voice';
    final initials = user?.initials ?? 'PS';
    final subtitle = user != null ? '@$username • ${user.email}' : '@$username • Dhaka, BD';
    final bio = (user?.bio.isNotEmpty ?? false)
        ? user!.bio
        : 'Music lover, late-night voice room host, and Flutter builder.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile settings ready for customization.'),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              GlassCard(
                gradient: AppColors.roomCardGradient,
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    AnimatedSpeakerAvatar(
                      initials: initials,
                      color: AppColors.primary,
                      size: 82,
                      isHost: true,
                      isSpeaking: true,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      displayName,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      bio,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Row(
                      children: [
                        Expanded(
                          child: _ProfileStat(label: 'Friends', value: '142'),
                        ),
                        Expanded(
                          child: _ProfileStat(label: 'Rooms Hosted', value: '28'),
                        ),
                        Expanded(
                          child: _ProfileStat(label: 'Followers', value: '1.2K'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.secondary,
                      ),
                      title: const Text('Edit Profile'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {},
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ListTile(
                      leading: const Icon(
                        Icons.shield_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text('Privacy & Blocked Users'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {},
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ListTile(
                      leading: authState.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.logout_rounded,
                              color: AppColors.error,
                            ),
                      title: const Text(
                        'Sign Out',
                        style: TextStyle(color: AppColors.error),
                      ),
                      onTap: authState.isLoading
                          ? null
                          : () async {
                              final signedOut = await ref
                                  .read(authControllerProvider.notifier)
                                  .signOut();
                              if (signedOut && context.mounted) {
                                context.go(AppRoutes.login);
                              }
                            },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
