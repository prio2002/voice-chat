import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/presentation/profile_customization_provider.dart';

/// Original MyVoice Badges (2024/2025/2026) & Entrance Vehicles Store.
class BadgesAndVehiclesScreen extends ConsumerStatefulWidget {
  const BadgesAndVehiclesScreen({super.key});

  @override
  ConsumerState<BadgesAndVehiclesScreen> createState() =>
      _BadgesAndVehiclesScreenState();
}

class _BadgesAndVehiclesScreenState
    extends ConsumerState<BadgesAndVehiclesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final custom = ref.watch(profileCustomizationProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF18113A),
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          strings.t('store_title'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.secondary,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppColors.secondary,
          tabs: [
            Tab(
              icon: const Icon(Icons.military_tech_rounded),
              text: strings.t('year_badges'),
            ),
            Tab(
              icon: const Icon(Icons.directions_car_filled_rounded),
              text: strings.t('vehicles_rides'),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Year & Honor Badges
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: BadgesAndVehiclesCatalog.badges.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final badge = BadgesAndVehiclesCatalog.badges[index];
                  final equipped = custom.equippedBadgeId == badge.id;
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: equipped
                            ? AppColors.primary
                            : const Color(0xFFEAECEF),
                        width: equipped ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: badge.colors),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(badge.icon, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                badge.title,
                                style: const TextStyle(
                                  color: Color(0xFF171A2B),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: badge.colors.first.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  badge.yearLabel,
                                  style: TextStyle(
                                    color: badge.colors.first,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: equipped
                              ? null
                              : () {
                                  ref
                                      .read(
                                        profileCustomizationProvider.notifier,
                                      )
                                      .equipBadge(badge.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${badge.title} — ${strings.t('equipped')}',
                                      ),
                                    ),
                                  );
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          child: Text(
                            equipped
                                ? strings.t('equipped')
                                : strings.t('equip_btn'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Tab 2: Entrance Vehicles / Rides
              GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: BadgesAndVehiclesCatalog.vehicles.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemBuilder: (context, index) {
                  final vehicle = BadgesAndVehiclesCatalog.vehicles[index];
                  final equipped = custom.equippedVehicleId == vehicle.id;
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: equipped
                            ? AppColors.primary
                            : const Color(0xFFEAECEF),
                        width: equipped ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: vehicle.colors),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            vehicle.icon,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              vehicle.name,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF171A2B),
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '💎 ${vehicle.priceDiamonds} • ${vehicle.category}',
                              style: const TextStyle(
                                color: Color(0xFF7B8196),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: equipped
                                ? null
                                : () {
                                    ref
                                        .read(
                                          profileCustomizationProvider.notifier,
                                        )
                                        .equipVehicle(vehicle.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${vehicle.name} — ${strings.t('equipped')}',
                                        ),
                                      ),
                                    );
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: Text(
                              equipped
                                  ? strings.t('equipped')
                                  : strings.t('equip_btn'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
