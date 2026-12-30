import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';

enum _ShopCategory { headwear, vehicles, chatbar }

enum _ShopTag { none, hot, events }

class _ShopItemSpec {
  const _ShopItemSpec({
    required this.name,
    required this.category,
    required this.price,
    required this.primaryColor,
    required this.secondaryColor,
    this.tag = _ShopTag.none,
    this.isEventOnly = false,
    this.icon = Icons.auto_awesome_rounded,
    this.accentEmoji,
  });

  final String name;
  final _ShopCategory category;
  final int price;
  final Color primaryColor;
  final Color secondaryColor;
  String get duration => '1Day';
  final _ShopTag tag;
  final bool isEventOnly;
  final IconData icon;
  final String? accentEmoji;
}

/// Fun Star "Shop" Screen matching the exact Cosmic Dark Teal reference design:
/// Starry nebula top header with "Shop" & "My Bag" pill,
/// 3 tabs ("Headwear", "Vehicles", "Room Chatbar") with active sparkle accent,
/// and 3-column dark luxury grids containing all 19 Headwear, 33 Vehicles, and 15 Room Chatbars.
class BadgesAndVehiclesScreen extends ConsumerStatefulWidget {
  const BadgesAndVehiclesScreen({super.key});

  @override
  ConsumerState<BadgesAndVehiclesScreen> createState() =>
      _BadgesAndVehiclesScreenState();
}

class _BadgesAndVehiclesScreenState
    extends ConsumerState<BadgesAndVehiclesScreen> {
  static const Color _bgBlack = Color(0xFF06090A);
  static const Color _cardTop = Color(0xFF142123);
  static const Color _cardBottom = Color(0xFF090D0E);
  static const Color _goldPrice = Color(0xFFE7C578);
  static const Color _mutedDuration = Color(0xFF6B797B);

  int _selectedTab = 0; // 0: Headwear, 1: Vehicles, 2: Room Chatbar

  // Exact 19 Headwear items from reference screenshot
  static const List<_ShopItemSpec> _headwearItems = [
    _ShopItemSpec(
      name: 'Witch',
      category: _ShopCategory.headwear,
      price: 9000,
      primaryColor: Color(0xFFA855F7),
      secondaryColor: Color(0xFFFACC15),
      tag: _ShopTag.hot,
      accentEmoji: '🔮',
    ),
    _ShopItemSpec(
      name: 'Autumn',
      category: _ShopCategory.headwear,
      price: 12000,
      primaryColor: Color(0xFFF97316),
      secondaryColor: Color(0xFFFDE047),
      tag: _ShopTag.hot,
      accentEmoji: '🍁',
    ),
    _ShopItemSpec(
      name: 'Diamond Gril',
      category: _ShopCategory.headwear,
      price: 0,
      isEventOnly: true,
      primaryColor: Color(0xFFF472B6),
      secondaryColor: Color(0xFFFCE7F3),
      tag: _ShopTag.events,
      accentEmoji: '🌸',
    ),
    _ShopItemSpec(
      name: 'Blue bow',
      category: _ShopCategory.headwear,
      price: 0,
      isEventOnly: true,
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFFE0F2FE),
      tag: _ShopTag.events,
      accentEmoji: '🎀',
    ),
    _ShopItemSpec(
      name: 'Magic',
      category: _ShopCategory.headwear,
      price: 9000,
      primaryColor: Color(0xFFC084FC),
      secondaryColor: Color(0xFF38BDF8),
      accentEmoji: '✨',
    ),
    _ShopItemSpec(
      name: 'Red rose',
      category: _ShopCategory.headwear,
      price: 6000,
      primaryColor: Color(0xFFEF4444),
      secondaryColor: Color(0xFFFCA5A5),
      accentEmoji: '🌹',
    ),
    _ShopItemSpec(
      name: "King's wing",
      category: _ShopCategory.headwear,
      price: 15000,
      primaryColor: Color(0xFFFDE047),
      secondaryColor: Color(0xFFFFFFFF),
      accentEmoji: '🪽',
    ),
    _ShopItemSpec(
      name: 'Pearls',
      category: _ShopCategory.headwear,
      price: 12000,
      primaryColor: Color(0xFFE9D5FF),
      secondaryColor: Color(0xFF93C5FD),
      accentEmoji: '🫧',
    ),
    _ShopItemSpec(
      name: 'Royal Crown',
      category: _ShopCategory.headwear,
      price: 18000,
      primaryColor: Color(0xFFFACC15),
      secondaryColor: Color(0xFF22D3EE),
      accentEmoji: '👑',
    ),
    _ShopItemSpec(
      name: "King's sword",
      category: _ShopCategory.headwear,
      price: 18000,
      primaryColor: Color(0xFFFF6B00),
      secondaryColor: Color(0xFFEF4444),
      accentEmoji: '⚔️',
    ),
    _ShopItemSpec(
      name: 'Emperor',
      category: _ShopCategory.headwear,
      price: 21000,
      primaryColor: Color(0xFFFFD84D),
      secondaryColor: Color(0xFFD97706),
      accentEmoji: '👑',
    ),
    _ShopItemSpec(
      name: 'Dragon',
      category: _ShopCategory.headwear,
      price: 18000,
      primaryColor: Color(0xFFFDBA74),
      secondaryColor: Color(0xFFFB7185),
      accentEmoji: '🐉',
    ),
    _ShopItemSpec(
      name: 'Blue diamond',
      category: _ShopCategory.headwear,
      price: 9000,
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFF2563EB),
      accentEmoji: '💎',
    ),
    _ShopItemSpec(
      name: 'Red diamond',
      category: _ShopCategory.headwear,
      price: 9000,
      primaryColor: Color(0xFFF97316),
      secondaryColor: Color(0xFFDC2626),
      accentEmoji: '♦️',
    ),
    _ShopItemSpec(
      name: 'Golden',
      category: _ShopCategory.headwear,
      price: 15000,
      primaryColor: Color(0xFFFFE047),
      secondaryColor: Color(0xFFEA580C),
      accentEmoji: '🔥',
    ),
    _ShopItemSpec(
      name: 'Fancy',
      category: _ShopCategory.headwear,
      price: 15000,
      primaryColor: Color(0xFFFDE047),
      secondaryColor: Color(0xFFC084FC),
      accentEmoji: '💫',
    ),
    _ShopItemSpec(
      name: 'Fabled',
      category: _ShopCategory.headwear,
      price: 15000,
      primaryColor: Color(0xFFF59E0B),
      secondaryColor: Color(0xFFFEF08A),
      accentEmoji: '⚜️',
    ),
    _ShopItemSpec(
      name: 'Purple crown',
      category: _ShopCategory.headwear,
      price: 9000,
      primaryColor: Color(0xFFD946EF),
      secondaryColor: Color(0xFFF5D0FE),
      accentEmoji: '👑',
    ),
    _ShopItemSpec(
      name: 'Lion',
      category: _ShopCategory.headwear,
      price: 15000,
      primaryColor: Color(0xFFFACC15),
      secondaryColor: Color(0xFFFDE68A),
      accentEmoji: '🦁',
    ),
  ];

  // Exact 33 Vehicles items from reference screenshot
  static const List<_ShopItemSpec> _vehicleItems = [
    _ShopItemSpec(
      name: 'Purple car',
      category: _ShopCategory.vehicles,
      price: 60000,
      primaryColor: Color(0xFFA855F7),
      secondaryColor: Color(0xFFE9D5FF),
      icon: Icons.directions_car_filled_rounded,
    ),
    _ShopItemSpec(
      name: 'Black car',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFF94A3B8),
      secondaryColor: Color(0xFF334155),
      icon: Icons.directions_car_filled_rounded,
    ),
    _ShopItemSpec(
      name: "King's throne",
      category: _ShopCategory.vehicles,
      price: 120000,
      primaryColor: Color(0xFFEF4444),
      secondaryColor: Color(0xFFFFD84D),
      icon: Icons.chair_rounded,
      accentEmoji: '👑',
    ),
    _ShopItemSpec(
      name: 'Lion',
      category: _ShopCategory.vehicles,
      price: 120000,
      primaryColor: Color(0xFFF97316),
      secondaryColor: Color(0xFFFDE047),
      accentEmoji: '🦁',
    ),
    _ShopItemSpec(
      name: 'Panther',
      category: _ShopCategory.vehicles,
      price: 102000,
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFF1E3A8A),
      accentEmoji: '🐆',
    ),
    _ShopItemSpec(
      name: 'Golden Motorcycle',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFFFACC15),
      secondaryColor: Color(0xFFB45309),
      icon: Icons.two_wheeler_rounded,
    ),
    _ShopItemSpec(
      name: 'Dragon',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFFC084FC),
      secondaryColor: Color(0xFFFACC15),
      accentEmoji: '🐉',
    ),
    _ShopItemSpec(
      name: 'Golden Lion',
      category: _ShopCategory.vehicles,
      price: 120000,
      primaryColor: Color(0xFFFFD84D),
      secondaryColor: Color(0xFFF59E0B),
      accentEmoji: '🦁',
    ),
    _ShopItemSpec(
      name: 'Red car',
      category: _ShopCategory.vehicles,
      price: 60000,
      primaryColor: Color(0xFFEF4444),
      secondaryColor: Color(0xFF991B1B),
      icon: Icons.directions_car_filled_rounded,
    ),
    _ShopItemSpec(
      name: 'Sport car',
      category: _ShopCategory.vehicles,
      price: 102000,
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFF1D4ED8),
      icon: Icons.sports_motorsports_rounded,
    ),
    _ShopItemSpec(
      name: 'Peacock',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFF2DD4BF),
      secondaryColor: Color(0xFF3B82F6),
      accentEmoji: '🦚',
    ),
    _ShopItemSpec(
      name: 'Green Dragon',
      category: _ShopCategory.vehicles,
      price: 60000,
      primaryColor: Color(0xFF22C55E),
      secondaryColor: Color(0xFFFACC15),
      accentEmoji: '🐲',
    ),
    _ShopItemSpec(
      name: 'Tiger',
      category: _ShopCategory.vehicles,
      price: 120000,
      primaryColor: Color(0xFFFB923C),
      secondaryColor: Color(0xFFEF4444),
      accentEmoji: '🐯',
    ),
    _ShopItemSpec(
      name: 'Carriage',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFFF9A8D4),
      secondaryColor: Color(0xFFFDE68A),
      accentEmoji: '🏰',
    ),
    _ShopItemSpec(
      name: 'Yacht',
      category: _ShopCategory.vehicles,
      price: 120000,
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFFFFFFFF),
      icon: Icons.directions_boat_filled_rounded,
    ),
    _ShopItemSpec(
      name: 'Race car',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFFF97316),
      secondaryColor: Color(0xFF7C2D12),
      icon: Icons.directions_car_filled_rounded,
    ),
    _ShopItemSpec(
      name: 'PUBG',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFF60A5FA),
      secondaryColor: Color(0xFFF472B6),
      icon: Icons.military_tech_rounded,
    ),
    _ShopItemSpec(
      name: 'Phoenix',
      category: _ShopCategory.vehicles,
      price: 60000,
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFFFDE047),
      accentEmoji: '🦅',
    ),
    _ShopItemSpec(
      name: 'Flame bird',
      category: _ShopCategory.vehicles,
      price: 60000,
      primaryColor: Color(0xFFFF5722),
      secondaryColor: Color(0xFFFACC15),
      accentEmoji: '🔥',
    ),
    _ShopItemSpec(
      name: 'The Lion King',
      category: _ShopCategory.vehicles,
      price: 102000,
      primaryColor: Color(0xFFE0F2FE),
      secondaryColor: Color(0xFF38BDF8),
      accentEmoji: '🦁',
    ),
    _ShopItemSpec(
      name: 'Jeep',
      category: _ShopCategory.vehicles,
      price: 120000,
      primaryColor: Color(0xFFDC2626),
      secondaryColor: Color(0xFF475569),
      icon: Icons.local_shipping_rounded,
    ),
    _ShopItemSpec(
      name: 'Plane',
      category: _ShopCategory.vehicles,
      price: 60000,
      primaryColor: Color(0xFF60A5FA),
      secondaryColor: Color(0xFFC084FC),
      icon: Icons.flight_rounded,
    ),
    _ShopItemSpec(
      name: 'Knight',
      category: _ShopCategory.vehicles,
      price: 180000,
      primaryColor: Color(0xFFFDE047),
      secondaryColor: Color(0xFF92400E),
      accentEmoji: '🛡️',
    ),
    _ShopItemSpec(
      name: 'Motorcycle',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFFEC4899),
      secondaryColor: Color(0xFF38BDF8),
      icon: Icons.two_wheeler_rounded,
    ),
    _ShopItemSpec(
      name: 'Race car',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFF2563EB),
      secondaryColor: Color(0xFF38BDF8),
      icon: Icons.directions_car_filled_rounded,
    ),
    _ShopItemSpec(
      name: 'Helicopter',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFFF472B6),
      secondaryColor: Color(0xFF9333EA),
      icon: Icons.airplanemode_active_rounded,
    ),
    _ShopItemSpec(
      name: 'Warplane',
      category: _ShopCategory.vehicles,
      price: 120000,
      primaryColor: Color(0xFFEF4444),
      secondaryColor: Color(0xFFF97316),
      icon: Icons.flight_takeoff_rounded,
    ),
    _ShopItemSpec(
      name: 'Small Yacht',
      category: _ShopCategory.vehicles,
      price: 102000,
      primaryColor: Color(0xFFE2E8F0),
      secondaryColor: Color(0xFF0EA5E9),
      icon: Icons.directions_boat_rounded,
    ),
    _ShopItemSpec(
      name: 'Jet',
      category: _ShopCategory.vehicles,
      price: 102000,
      primaryColor: Color(0xFFC084FC),
      secondaryColor: Color(0xFF3B82F6),
      icon: Icons.rocket_launch_rounded,
    ),
    _ShopItemSpec(
      name: 'Race Motorcycle',
      category: _ShopCategory.vehicles,
      price: 60000,
      primaryColor: Color(0xFFF59E0B),
      secondaryColor: Color(0xFFEF4444),
      icon: Icons.two_wheeler_rounded,
    ),
    _ShopItemSpec(
      name: 'Emperor',
      category: _ShopCategory.vehicles,
      price: 180000,
      primaryColor: Color(0xFFFFD84D),
      secondaryColor: Color(0xFF818CF8),
      accentEmoji: '👑',
    ),
    _ShopItemSpec(
      name: 'Fire brid',
      category: _ShopCategory.vehicles,
      price: 60000,
      primaryColor: Color(0xFFFF6B00),
      secondaryColor: Color(0xFFFDE047),
      accentEmoji: '🔥',
    ),
    _ShopItemSpec(
      name: 'Ice car',
      category: _ShopCategory.vehicles,
      price: 51000,
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFFBAE6FD),
      icon: Icons.directions_car_filled_rounded,
    ),
  ];

  // Exact 15 Room Chatbar items from reference screenshot
  static const List<_ShopItemSpec> _chatbarItems = [
    _ShopItemSpec(
      name: 'Funny',
      category: _ShopCategory.chatbar,
      price: 6000,
      primaryColor: Color(0xFF7E22CE),
      secondaryColor: Color(0xFF4ADE80),
    ),
    _ShopItemSpec(
      name: 'Fancy',
      category: _ShopCategory.chatbar,
      price: 18000,
      primaryColor: Color(0xFF92400E),
      secondaryColor: Color(0xFFFDE047),
    ),
    _ShopItemSpec(
      name: 'Golden',
      category: _ShopCategory.chatbar,
      price: 9000,
      primaryColor: Color(0xFF451A03),
      secondaryColor: Color(0xFFFFD84D),
    ),
    _ShopItemSpec(
      name: 'Fabled',
      category: _ShopCategory.chatbar,
      price: 18000,
      primaryColor: Color(0xFF881337),
      secondaryColor: Color(0xFFFACC15),
    ),
    _ShopItemSpec(
      name: 'Stars',
      category: _ShopCategory.chatbar,
      price: 6000,
      primaryColor: Color(0xFF78350F),
      secondaryColor: Color(0xFFFDE68A),
    ),
    _ShopItemSpec(
      name: 'Wings',
      category: _ShopCategory.chatbar,
      price: 9000,
      primaryColor: Color(0xFF7C3AED),
      secondaryColor: Color(0xFFE9D5FF),
    ),
    _ShopItemSpec(
      name: 'Crescent',
      category: _ShopCategory.chatbar,
      price: 3000,
      primaryColor: Color(0xFF334155),
      secondaryColor: Color(0xFF93C5FD),
    ),
    _ShopItemSpec(
      name: "King's crown",
      category: _ShopCategory.chatbar,
      price: 18000,
      primaryColor: Color(0xFF713F12),
      secondaryColor: Color(0xFFFFE066),
      accentEmoji: '👑',
    ),
    _ShopItemSpec(
      name: 'Love',
      category: _ShopCategory.chatbar,
      price: 6000,
      primaryColor: Color(0xFF831843),
      secondaryColor: Color(0xFFF472B6),
      accentEmoji: 'LOVE',
    ),
    _ShopItemSpec(
      name: 'Dragon Flame',
      category: _ShopCategory.chatbar,
      price: 9000,
      primaryColor: Color(0xFF7C2D12),
      secondaryColor: Color(0xFFFB923C),
    ),
    _ShopItemSpec(
      name: 'Flowers',
      category: _ShopCategory.chatbar,
      price: 3000,
      primaryColor: Color(0xFF500724),
      secondaryColor: Color(0xFFF9A8D4),
    ),
    _ShopItemSpec(
      name: 'Barbecue',
      category: _ShopCategory.chatbar,
      price: 6000,
      primaryColor: Color(0xFF78350F),
      secondaryColor: Color(0xFFF59E0B),
    ),
    _ShopItemSpec(
      name: 'Diamond',
      category: _ShopCategory.chatbar,
      price: 12000,
      primaryColor: Color(0xFF3B0764),
      secondaryColor: Color(0xFFC084FC),
    ),
    _ShopItemSpec(
      name: 'Magic',
      category: _ShopCategory.chatbar,
      price: 12000,
      primaryColor: Color(0xFF5B21B6),
      secondaryColor: Color(0xFFA78BFA),
    ),
    _ShopItemSpec(
      name: 'Autumn',
      category: _ShopCategory.chatbar,
      price: 3000,
      primaryColor: Color(0xFF451A03),
      secondaryColor: Color(0xFFFB923C),
    ),
  ];

  List<_ShopItemSpec> get _activeItems {
    switch (_selectedTab) {
      case 0:
        return _headwearItems;
      case 1:
        return _vehicleItems;
      default:
        return _chatbarItems;
    }
  }

  void _openItemPurchaseSheet(_ShopItemSpec item) {
    int selectedDays = 1;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0E181A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final totalPrice = item.price * selectedDays;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 82,
                    child: Center(
                      child: _ShopItemArtwork(item: item, large: true),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (!item.isEventOnly) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [1, 7, 30].map((days) {
                        final active = selectedDays == days;
                        return GestureDetector(
                          onTap: () => setSheetState(() => selectedDays = days),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFF14B8A6)
                                        .withValues(alpha: 0.22)
                                  : const Color(0xFF142123),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: active
                                    ? const Color(0xFF2DD4BF)
                                    : Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Text(
                              '${days}Day${days > 1 ? 's' : ''}',
                              style: TextStyle(
                                color: active ? Colors.white : _mutedDuration,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(
                              item.isEventOnly
                                  ? '${item.name} is unlocked via limited-time events!'
                                  : '${item.name} (${selectedDays}Day) added to My Bag!',
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF14B8A6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        item.isEventOnly
                            ? 'Event Reward Item'
                            : 'Buy Now  •  $totalPrice Coins',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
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
    final topPad = MediaQuery.paddingOf(context).top;
    final items = _activeItems;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bgBlack,
        body: Stack(
          children: [
            // Cosmic Starry Dark Teal Nebula Header Backdrop
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 215 + topPad,
              child: CustomPaint(painter: _CosmicNebulaHeaderPainter()),
            ),

            Column(
              children: [
                // 1. Top Bar (<   Shop   👕 My Bag)
                Padding(
                  padding: EdgeInsets.fromLTRB(8, topPad + 8, 12, 6),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Shop',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.myItems),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                              width: 0.9,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.checkroom_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'My Bag',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 62),

                // 2. Category Tabs (Headwear | Vehicles | Room Chatbar)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      _ShopTabButton(
                        label: 'Headwear',
                        active: _selectedTab == 0,
                        onTap: () => setState(() => _selectedTab = 0),
                      ),
                      const SizedBox(width: 24),
                      _ShopTabButton(
                        label: 'Vehicles',
                        active: _selectedTab == 1,
                        onTap: () => setState(() => _selectedTab = 1),
                      ),
                      const SizedBox(width: 24),
                      _ShopTabButton(
                        label: 'Room Chatbar',
                        active: _selectedTab == 2,
                        onTap: () => setState(() => _selectedTab = 2),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // 3. 3-Column Dark Luxury Shop Grid
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.fromLTRB(
                      10,
                      2,
                      10,
                      MediaQuery.paddingOf(context).bottom + 24,
                    ),
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 9,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.68,
                        ),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _ShopItemCard(
                        item: item,
                        cardTop: _cardTop,
                        cardBottom: _cardBottom,
                        goldPrice: _goldPrice,
                        mutedDuration: _mutedDuration,
                        onTap: () => _openItemPurchaseSheet(item),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopTabButton extends StatelessWidget {
  const _ShopTabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (active)
            const Positioned(
              left: -8,
              top: -4,
              child: Text(
                '✦',
                style: TextStyle(color: Color(0xFF7DD3FC), fontSize: 9),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : const Color(0xFF8EA0A4),
                fontSize: active ? 15.5 : 14.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                shadows: active
                    ? [
                        Shadow(
                          color: const Color(0xFF2DD4BF)
                              .withValues(alpha: 0.65),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  const _ShopItemCard({
    required this.item,
    required this.cardTop,
    required this.cardBottom,
    required this.goldPrice,
    required this.mutedDuration,
    required this.onTap,
  });

  final _ShopItemSpec item;
  final Color cardTop;
  final Color cardBottom;
  final Color goldPrice;
  final Color mutedDuration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [cardTop, cardBottom],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF1D2D2F), width: 0.9),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7.2),
          child: Stack(
            children: [
              Column(
                children: [
                  // Preview Artwork
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
                      child: Center(child: _ShopItemArtwork(item: item)),
                    ),
                  ),

                  // Name + Duration
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.duration,
                    style: TextStyle(
                      color: mutedDuration,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 7),

                  // Hairline Divider
                  Container(
                    height: 0.7,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),

                  // Price Row (🪙 9000 or Event)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: item.isEventOnly
                        ? Text(
                            'Event',
                            style: TextStyle(
                              color: goldPrice,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFFFEA70),
                                      Color(0xFFD97706),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${item.price}',
                                style: TextStyle(
                                  color: goldPrice,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),

              // Optional Top-Right Tag (Hot / Events)
              if (item.tag != _ShopTag.none)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      gradient: item.tag == _ShopTag.hot
                          ? const LinearGradient(
                              colors: [Color(0xFFFF5A36), Color(0xFFDC2626)],
                            )
                          : const LinearGradient(
                              colors: [Color(0xFF84CC16), Color(0xFF4D7C0F)],
                            ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(8),
                      ),
                    ),
                    child: Text(
                      item.tag == _ShopTag.hot ? 'Hot' : 'Events',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopItemArtwork extends StatelessWidget {
  const _ShopItemArtwork({required this.item, this.large = false});

  final _ShopItemSpec item;
  final bool large;

  @override
  Widget build(BuildContext context) {
    switch (item.category) {
      case _ShopCategory.headwear:
        final s = large ? 76.0 : 58.0;
        return SizedBox(
          width: s,
          height: s,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Luminous Ornate Avatar Frame Ring
              Container(
                width: s * 0.86,
                height: s * 0.86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: item.primaryColor, width: 3.4),
                  boxShadow: [
                    BoxShadow(
                      color: item.primaryColor.withValues(alpha: 0.55),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: item.secondaryColor.withValues(alpha: 0.85),
                      width: 1.5,
                    ),
                    color: const Color(0xFF060A0B),
                  ),
                ),
              ),
              if (item.accentEmoji != null)
                Positioned(
                  top: 0,
                  child: Text(
                    item.accentEmoji!,
                    style: TextStyle(fontSize: large ? 19 : 14),
                  ),
                ),
            ],
          ),
        );

      case _ShopCategory.vehicles:
        final s = large ? 74.0 : 56.0;
        return Container(
          width: s,
          height: s * 0.82,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: RadialGradient(
              colors: [
                item.primaryColor.withValues(alpha: 0.42),
                item.secondaryColor.withValues(alpha: 0.14),
                Colors.transparent,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: item.primaryColor.withValues(alpha: 0.30),
                blurRadius: 12,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: item.accentEmoji != null
              ? Text(
                  item.accentEmoji!,
                  style: TextStyle(fontSize: large ? 40 : 32),
                )
              : ShaderMask(
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [item.secondaryColor, item.primaryColor],
                  ).createShader(rect),
                  child: Icon(
                    item.icon,
                    color: Colors.white,
                    size: large ? 44 : 34,
                  ),
                ),
        );

      case _ShopCategory.chatbar:
        final w = large ? 118.0 : 88.0;
        final h = large ? 40.0 : 30.0;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    item.primaryColor.withValues(alpha: 0.92),
                    item.secondaryColor.withValues(alpha: 0.38),
                  ],
                ),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: item.secondaryColor, width: 1.4),
                boxShadow: [
                  BoxShadow(
                    color: item.secondaryColor.withValues(alpha: 0.35),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: item.accentEmoji == 'LOVE'
                  ? const Padding(
                      padding: EdgeInsets.only(left: 5, top: 2),
                      child: Text(
                        'LOVE',
                        style: TextStyle(
                          color: Color(0xFFFBCFE8),
                          fontSize: 7.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    )
                  : null,
            ),
            Positioned(
              top: -5,
              right: -3,
              child: item.accentEmoji == '👑'
                  ? const Text('👑', style: TextStyle(fontSize: 12))
                  : Icon(
                      Icons.auto_awesome_rounded,
                      color: item.secondaryColor,
                      size: 12,
                    ),
            ),
          ],
        );
    }
  }
}

class _CosmicNebulaHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.55, 1.0],
        colors: [Color(0xFF072B31), Color(0xFF0A3940), Color(0xFF06090A)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Soft glowing cyan nebula cloud
    canvas.drawCircle(
      Offset(size.width * 0.28, size.height * 0.38),
      size.width * 0.42,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFF2DD4BF).withValues(alpha: 0.22),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.28, size.height * 0.38),
                radius: size.width * 0.42,
              ),
            ),
    );

    // Scattered cosmic stars
    final rng = math.Random(42);
    for (int i = 0; i < 48; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * (size.height * 0.78);
      final r = 0.6 + rng.nextDouble() * 1.4;
      final alpha = 0.18 + rng.nextDouble() * 0.55;
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = const Color(0xFFCCFBF1).withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
