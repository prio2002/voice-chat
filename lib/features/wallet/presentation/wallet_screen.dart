import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/demo_showcase_config.dart';

class _CoinPackageSpec {
  const _CoinPackageSpec({
    required this.coins,
    required this.priceUsd,
    required this.tierVisual,
    this.bonusText,
    this.hasTopAccentStrip = false,
  });

  final int coins;
  final String priceUsd;
  final int tierVisual; // 0: small stack, 1: medium stack, 2: rich stack, 3: pouch, 4: chest
  final String? bonusText;
  final bool hasTopAccentStrip;
}

class _WalletRecord {
  const _WalletRecord({
    required this.title,
    required this.amountText,
    required this.dateText,
    required this.isCredit,
  });

  final String title;
  final String amountText;
  final String dateText;
  final bool isCredit;
}

class _CoinSellerInfo {
  const _CoinSellerInfo({
    required this.name,
    required this.uniqueId,
    required this.badge,
    required this.avatarAsset,
  });

  final String name;
  final String uniqueId;
  final String badge;
  final String avatarAsset;
}

/// Fun Star Wallet Screen matching the exact Coins & Diamonds reference design:
/// - Tab 0 (Coins): Soft mint-aqua header, pill tabs (🪙 Coins | 💎 Diamond),
///   My Coins card, Coin Sellers List card with overlapping avatars,
///   and 3-column Google Pay 10-package grid with bonus ribbons & golden USD pills.
/// - Tab 1 (Diamonds): Crisp white header with mint smile-arc tab indicator,
///   vibrant blue My Diamonds card with 3D faceted diamond & History pill,
///   and warm cream "Exchange diamonds to coins" card.
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  int _selectedTab = 0; // 0 = Coins, 1 = Diamonds
  int _coinsBalance = kEnableShowcaseDemoData ? 2848 : 0;
  double _diamondsBalance = kEnableShowcaseDemoData ? 11107.0 : 0.0;

  final List<_WalletRecord> _records = [
    const _WalletRecord(
      title: 'Google Pay Recharge',
      amountText: '+21,000 Coins',
      dateText: 'Today • 3:10 PM',
      isCredit: true,
    ),
    const _WalletRecord(
      title: 'Gift Received Bonus',
      amountText: '+1,250.0 Diamonds',
      dateText: 'Yesterday • 9:42 PM',
      isCredit: true,
    ),
  ];

  static const List<_CoinSellerInfo> _sellers = [
    _CoinSellerInfo(
      name: 'Royal Agency BD',
      uniqueId: '10534851',
      badge: 'Official',
      avatarAsset: 'assets/images/moments/moment_rafi.jpg',
    ),
    _CoinSellerInfo(
      name: 'Nadia Coin Hub',
      uniqueId: '10085698',
      badge: 'Verified',
      avatarAsset: 'assets/images/moments/moment_nadia.jpg',
    ),
    _CoinSellerInfo(
      name: 'Star Express Coins',
      uniqueId: '10660098',
      badge: '24/7 Fast',
      avatarAsset: 'assets/images/moments/moment_sadia.jpg',
    ),
    _CoinSellerInfo(
      name: 'Dhaka VIP Reseller',
      uniqueId: '10329247',
      badge: 'Official',
      avatarAsset: 'assets/images/moments/moment_tanvir.jpg',
    ),
    _CoinSellerInfo(
      name: 'Crown Coin Store',
      uniqueId: '10992145',
      badge: 'Trusted',
      avatarAsset: 'assets/images/moments/moment_mehedi.jpg',
    ),
  ];

  // Exact 10 Google Pay Coin Packages from reference screenshot
  static const List<_CoinPackageSpec> _packages = [
    _CoinPackageSpec(coins: 21000, priceUsd: 'USD 0.49', tierVisual: 0),
    _CoinPackageSpec(coins: 42000, priceUsd: 'USD 0.99', tierVisual: 1),
    _CoinPackageSpec(
      coins: 420000,
      priceUsd: 'USD 9.99',
      tierVisual: 1,
      hasTopAccentStrip: true,
    ),
    _CoinPackageSpec(
      coins: 840000,
      priceUsd: 'USD 19.99',
      tierVisual: 2,
      bonusText: '+2000',
    ),
    _CoinPackageSpec(
      coins: 2100000,
      priceUsd: 'USD 49.99',
      tierVisual: 2,
      bonusText: '+10000',
    ),
    _CoinPackageSpec(
      coins: 4200000,
      priceUsd: 'USD 99.99',
      tierVisual: 2,
      bonusText: '+20000',
    ),
    _CoinPackageSpec(
      coins: 8400000,
      priceUsd: 'USD 199.99',
      tierVisual: 2,
      bonusText: '+60000',
    ),
    _CoinPackageSpec(
      coins: 12600000,
      priceUsd: 'USD 299.99',
      tierVisual: 3,
      bonusText: '+90000',
    ),
    _CoinPackageSpec(
      coins: 16800000,
      priceUsd: 'USD 399.99',
      tierVisual: 4,
      bonusText: '+200000',
    ),
    _CoinPackageSpec(
      coins: 21000000,
      priceUsd: 'USD 499.99',
      tierVisual: 4,
      bonusText: '+250000',
    ),
  ];

  String _formatInt(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final rev = s.length - i;
      if (i > 0 && rev % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  String _formatDiamonds(double value) {
    final intPart = value.floor();
    final dec = ((value - intPart) * 10).round();
    return '${_formatInt(intPart)}.$dec';
  }

  void _openRecordsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Bill Record & History',
              style: TextStyle(
                color: Color(0xFF1E293B),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ..._records.map(
              (r) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  r.title,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  r.dateText,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                  ),
                ),
                trailing: Text(
                  r.amountText,
                  style: TextStyle(
                    color: r.isCredit
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFEF4444),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openCoinSellersSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Official Coin Sellers List',
              style: TextStyle(
                color: Color(0xFF1E293B),
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ..._sellers.map(
              (seller) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 21,
                  backgroundImage: AssetImage(seller.avatarAsset),
                ),
                title: Row(
                  children: [
                    Text(
                      seller.name,
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        seller.badge,
                        style: const TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  'ID: ${seller.uniqueId}',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                trailing: TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: seller.uniqueId));
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${seller.name} ID (${seller.uniqueId}) copied!',
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Copy ID',
                    style: TextStyle(
                      color: Color(0xFFF59E0B),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmPackagePurchase(_CoinPackageSpec pkg) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${_formatInt(pkg.coins)} Coins${pkg.bonusText != null ? ' (${pkg.bonusText} Bonus)' : ''}',
              style: const TextStyle(
                color: Color(0xFF1E293B),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Google Pay • ${pkg.priceUsd}',
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final bonus = pkg.bonusText != null
                      ? int.tryParse(pkg.bonusText!.replaceAll('+', '')) ?? 0
                      : 0;
                  final added = pkg.coins + bonus;
                  setState(() {
                    _coinsBalance += added;
                    _records.insert(
                      0,
                      _WalletRecord(
                        title: 'Google Pay (${pkg.priceUsd})',
                        amountText: '+${_formatInt(added)} Coins',
                        dateText: 'Just now',
                        isCredit: true,
                      ),
                    );
                  });
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '+${_formatInt(added)} Coins added to your wallet!',
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF5A623),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  'Pay ${pkg.priceUsd}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openExchangeDialog() {
    final ctrl = TextEditingController(text: '100');
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Exchange diamonds to coins',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available: ${_formatDiamonds(_diamondsBalance)} Diamonds\nRate: 1 Diamond = 10 Coins',
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter diamonds amount',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amt = double.tryParse(ctrl.text.trim()) ?? 0;
              if (amt <= 0 || amt > _diamondsBalance) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invalid or insufficient diamonds'),
                  ),
                );
                return;
              }
              final coinsGained = (amt * 10).round();
              setState(() {
                _diamondsBalance -= amt;
                _coinsBalance += coinsGained;
                _records.insert(
                  0,
                  _WalletRecord(
                    title: 'Exchange Diamonds to Coins',
                    amountText: '+${_formatInt(coinsGained)} Coins',
                    dateText: 'Just now',
                    isCredit: true,
                  ),
                );
              });
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Exchanged ${amt.toStringAsFixed(0)} Diamonds → ${_formatInt(coinsGained)} Coins!',
                  ),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF3898FF),
            ),
            child: const Text('Exchange'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: _selectedTab == 0
          ? _buildCoinsTab(context)
          : _buildDiamondsTab(context),
    );
  }

  /// TAB 0: Exact Coins Wallet Screen (matching pasted.png)
  Widget _buildCoinsTab(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: Stack(
        children: [
          // Soft Mint-Aqua Top Gradient Backdrop
          Container(
            height: 230 + topPad,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.58, 1.0],
                colors: [
                  Color(0xFFB3EEE0),
                  Color(0xFFE5F9F4),
                  Color(0xFFF6F8FA),
                ],
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // 1. Top App Bar (<   Wallet   bill record)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1E293B),
                          size: 20,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Wallet',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF1E293B),
                            fontSize: 18.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _openRecordsSheet,
                        child: const Text(
                          'bill record',
                          style: TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Segmented Top Tabs (🪙 Coins | 💎 Diamond)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = 0),
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _MiniGoldCoin(size: 16),
                                SizedBox(width: 5),
                                Text(
                                  'Coins',
                                  style: TextStyle(
                                    color: Color(0xFF1E293B),
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = 1),
                          behavior: HitTestBehavior.opaque,
                          child: const SizedBox(
                            height: 40,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.diamond_rounded,
                                  color: Color(0xFF3898FF),
                                  size: 18,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Diamond',
                                  style: TextStyle(
                                    color: Color(0xFF8AA8B8),
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. Scrollable Content
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      2,
                      14,
                      MediaQuery.paddingOf(context).bottom + 24,
                    ),
                    children: [
                      // My Coins White Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Text(
                              'My Coins',
                              style: TextStyle(
                                color: Color(0xFF1E293B),
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            const _MiniGoldCoin(size: 18),
                            const SizedBox(width: 8),
                            Text(
                              _formatInt(_coinsBalance),
                              style: const TextStyle(
                                color: Color(0xFFF5A623),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Transaction Section + Coin Sellers List Card
                      const Padding(
                        padding: EdgeInsets.only(left: 2, bottom: 8),
                        child: Text(
                          'Transaction',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _openCoinSellersSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Text(
                                'Coin Sellers List',
                                style: TextStyle(
                                  color: Color(0xFF1E293B),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: 92,
                                height: 24,
                                child: Stack(
                                  children: List.generate(
                                    _sellers.length,
                                    (i) => Positioned(
                                      left: i * 16.0,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                          image: DecorationImage(
                                            image: AssetImage(
                                              _sellers[i].avatarAsset,
                                            ),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFFCBD5E1),
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Google Pay Section + 3-Column 10-Package Grid
                      const Padding(
                        padding: EdgeInsets.only(left: 2, bottom: 10),
                        child: Text(
                          'Google Pay',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _packages.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.74,
                            ),
                        itemBuilder: (context, index) {
                          final pkg = _packages[index];
                          return _CoinPackageCard(
                            pkg: pkg,
                            coinsLabel: _formatInt(pkg.coins),
                            onTap: () => _confirmPackagePurchase(pkg),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// TAB 1: Exact Diamonds Wallet Screen (matching pasted_2.png)
  Widget _buildDiamondsTab(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. Clean White Top App Bar (<   Wallet   Record)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFF1E293B),
                      size: 20,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Wallet',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _openRecordsSheet,
                    child: const Text(
                      'Record',
                      style: TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Clean 2-Tab Bar (Coins | Diamonds with mint smile-arc)
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                ),
              ),
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 0),
                      behavior: HitTestBehavior.opaque,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Coins',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 1),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 10, bottom: 5),
                            child: Text(
                              'Diamonds',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 16,
                            height: 5,
                            child: CustomPaint(painter: _MintMiniArcPainter()),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3. Diamonds Hero Card + Exchange Diamonds to Coins Card
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                children: [
                  // Vibrant Sky-Blue "My Diamonds" Card
                  Container(
                    height: 146,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF399BFF),
                          Color(0xFF67C4FF),
                          Color(0xFF308BFF),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3898FF)
                              .withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        children: [
                          // Giant 3D Faceted Blue Diamond on right
                          Positioned(
                            right: -8,
                            bottom: -18,
                            child: CustomPaint(
                              size: const Size(155, 130),
                              painter: _BlueDiamondArtPainter(),
                            ),
                          ),

                          // Top-right "History >" translucent pill
                          Positioned(
                            top: 10,
                            right: 12,
                            child: GestureDetector(
                              onTap: _openRecordsSheet,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.26),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'History',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Left Balance Info
                          Padding(
                            padding: const EdgeInsets.fromLTRB(22, 34, 22, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'My Diamonds',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _formatDiamonds(_diamondsBalance),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Warm Cream "Exchange diamonds to coins" Card
                  GestureDetector(
                    onTap: _openExchangeDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF5D4),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          _CoinStackArtwork(tierVisual: 2, compact: true),
                          SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Exchange diamonds to coins',
                              style: TextStyle(
                                color: Color(0xFF4A3518),
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF78572A),
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoinPackageCard extends StatelessWidget {
  const _CoinPackageCard({
    required this.pkg,
    required this.coinsLabel,
    required this.onTap,
  });

  final _CoinPackageSpec pkg;
  final String coinsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Optional pink-coral bonus ribbon top-left
              if (pkg.bonusText != null)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2.5,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF44D6D),
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                    child: Text(
                      pkg.bonusText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else if (pkg.hasTopAccentStrip)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF44D6D),
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(6),
                      ),
                    ),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.fromLTRB(8, 22, 8, 12),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: _CoinStackArtwork(tierVisual: pkg.tierVisual),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      coinsLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 4.5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFCA3A), Color(0xFFF5A623)],
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        pkg.priceUsd,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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

class _CoinStackArtwork extends StatelessWidget {
  const _CoinStackArtwork({required this.tierVisual, this.compact = false});

  final int tierVisual;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 42.0 : 48.0;
    if (tierVisual == 4) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.86,
              height: size * 0.72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFE066), Color(0xFFD97706)],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF92400E), width: 1.4),
              ),
              child: const Icon(
                Icons.inventory_2_rounded,
                color: Color(0xFFFEF08A),
                size: 26,
              ),
            ),
            const Positioned(
              bottom: 0,
              right: 2,
              child: _MiniGoldCoin(size: 16),
            ),
          ],
        ),
      );
    }
    if (tierVisual == 3) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.82,
              height: size * 0.82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0xFFFFF399), Color(0xFFF59E0B)],
                ),
                border: Border.all(color: const Color(0xFFD97706), width: 1.3),
              ),
              child: const Icon(
                Icons.savings_rounded,
                color: Color(0xFF92400E),
                size: 26,
              ),
            ),
            const Positioned(
              bottom: 0,
              left: 2,
              child: _MiniGoldCoin(size: 15),
            ),
          ],
        ),
      );
    }

    // Tier 0, 1, 2: Layered glowing gold coin stacks
    return SizedBox(
      width: size + 6,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 4,
            bottom: 6,
            child: _MiniGoldCoin(size: compact ? 22 : 24),
          ),
          if (tierVisual >= 1)
            Positioned(
              right: 4,
              bottom: 10,
              child: _MiniGoldCoin(size: compact ? 22 : 24),
            ),
          if (tierVisual >= 2)
            Positioned(top: 4, child: _MiniGoldCoin(size: compact ? 20 : 22)),
          Positioned(bottom: 4, child: _MiniGoldCoin(size: compact ? 24 : 26)),
        ],
      ),
    );
  }
}

class _MiniGoldCoin extends StatelessWidget {
  const _MiniGoldCoin({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF49C), Color(0xFFFFC107), Color(0xFFE58E00)],
        ),
        border: Border.all(color: const Color(0xFFFFE57F), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.32),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.favorite_rounded,
        color: const Color(0xFFB45309).withValues(alpha: 0.72),
        size: size * 0.45,
      ),
    );
  }
}

class _MintMiniArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(1, 1)
      ..quadraticBezierTo(size.width / 2, size.height + 1.5, size.width - 1, 1);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF2DD4BF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BlueDiamondArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer diamond silhouette
    final outer = Path()
      ..moveTo(w * 0.25, h * 0.08)
      ..lineTo(w * 0.80, h * 0.14)
      ..lineTo(w * 0.96, h * 0.42)
      ..lineTo(w * 0.42, h * 0.98)
      ..lineTo(w * 0.06, h * 0.36)
      ..close();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF22E3FF), Color(0xFF00B4FF), Color(0xFF0077FF)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Upper bright facet
    final topFacet = Path()
      ..moveTo(w * 0.25, h * 0.08)
      ..lineTo(w * 0.80, h * 0.14)
      ..lineTo(w * 0.62, h * 0.40)
      ..lineTo(w * 0.22, h * 0.36)
      ..close();
    canvas.drawPath(
      topFacet,
      Paint()..color = const Color(0xFF99F3FF).withValues(alpha: 0.45),
    );

    // Right shaded facet
    final rightFacet = Path()
      ..moveTo(w * 0.62, h * 0.40)
      ..lineTo(w * 0.96, h * 0.42)
      ..lineTo(w * 0.42, h * 0.98)
      ..close();
    canvas.drawPath(
      rightFacet,
      Paint()..color = const Color(0xFF0055CC).withValues(alpha: 0.32),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
