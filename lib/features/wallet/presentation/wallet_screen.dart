import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';

class _DiamondPackage {
  const _DiamondPackage({
    required this.baseDiamonds,
    required this.bonusDiamonds,
    required this.priceUsd,
    required this.bdtOverride,
  });

  final int baseDiamonds;
  final int bonusDiamonds;
  final double priceUsd;
  final String bdtOverride;

  int get totalDiamonds => baseDiamonds + bonusDiamonds;

  String formattedPrice(CountryCurrency currency) {
    if (currency.currencyCode == 'BDT') return '$bdtOverride BDT';
    return currency.formatAmount(priceUsd);
  }
}

class _WalletTxRecord {
  const _WalletTxRecord({
    required this.type,
    required this.amountLabel,
    required this.method,
    required this.status,
  });

  final String type;
  final String amountLabel;
  final String method;
  final String status;
}

/// 3-tab Wallet Screen (ডায়মন্ড, বিনস, মুদ্রা) with 7-country local currency
/// Deposit & Withdraw support (BDT, INR, SAR, PHP, SGD, NGN, USD).
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen>
    with SingleTickerProviderStateMixin {
  static const Color _inkDark = Color(0xFF1E2230);
  static const Color _inkMuted = Color(0xFF8A8F9E);
  static const Color _accentGold = Color(0xFFF5A623);

  late final TabController _tabController;

  int _diamondsBalance = 0;
  int _beansBalance = 0;
  int _coinsBalance = 0;
  int _selectedPackageIndex = 0;
  final List<_WalletTxRecord> _transactions = [];

  static const List<_DiamondPackage> _packages = [
    _DiamondPackage(baseDiamonds: 1300, bonusDiamonds: 400, priceUsd: 0.11, bdtOverride: '13.10'),
    _DiamondPackage(baseDiamonds: 10000, bonusDiamonds: 3000, priceUsd: 0.99, bdtOverride: '117.80'),
    _DiamondPackage(baseDiamonds: 34000, bonusDiamonds: 9000, priceUsd: 2.99, bdtOverride: '355.80'),
    _DiamondPackage(baseDiamonds: 100000, bonusDiamonds: 9000, priceUsd: 8.99, bdtOverride: '1070'),
    _DiamondPackage(baseDiamonds: 500000, bonusDiamonds: 9000, priceUsd: 43.99, bdtOverride: '5235'),
    _DiamondPackage(baseDiamonds: 1200000, bonusDiamonds: 9000, priceUsd: 99.99, bdtOverride: '11899'),
    _DiamondPackage(baseDiamonds: 3650000, bonusDiamonds: 9000, priceUsd: 299.99, bdtOverride: '35999'),
  ];

  static const List<({int coins, int diamonds})> _coinExchanges = [
    (coins: 1000, diamonds: 100),
    (coins: 50000, diamonds: 5000),
    (coins: 100000, diamonds: 10000),
    (coins: 1000000, diamonds: 100000),
    (coins: 10000000, diamonds: 1000000),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatNumber(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  void _openLocalPaymentSheet({
    required bool isWithdraw,
    String? presetAmountLabel,
  }) {
    final currency = ref.read(appCurrencyProvider);
    final amountController = TextEditingController(
      text: presetAmountLabel ?? '',
    );
    final accountController = TextEditingController();
    String selectedMethod = currency.paymentMethods.first;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isWithdraw
                        ? 'উইথড্র রিকোয়েস্ট (${currency.countryName} • ${currency.currencyCode})'
                        : 'ডিপোজিট (${currency.countryName} • ${currency.currencyCode})',
                    style: const TextStyle(
                      color: _inkDark,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: currency.paymentMethods.map((method) {
                      final active = selectedMethod == method;
                      return ChoiceChip(
                        label: Text(method),
                        selected: active,
                        onSelected: (_) {
                          setModalState(() => selectedMethod = method);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    style: const TextStyle(color: _inkDark),
                    decoration: InputDecoration(
                      labelText: 'পরিমাণ (${currency.currencyCode})',
                      filled: true,
                      fillColor: const Color(0xFFF3F4FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: accountController,
                    style: const TextStyle(color: _inkDark),
                    decoration: InputDecoration(
                      labelText: isWithdraw
                          ? '$selectedMethod নম্বর / অ্যাকাউন্ট'
                          : '$selectedMethod Transaction ID (TrxID)',
                      filled: true,
                      fillColor: const Color(0xFFF3F4FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      final amt = amountController.text.trim().isEmpty
                          ? '100 ${currency.currencyCode}'
                          : amountController.text.trim();
                      setState(() {
                        _transactions.insert(
                          0,
                          _WalletTxRecord(
                            type: isWithdraw ? 'Withdraw' : 'Deposit',
                            amountLabel: amt,
                            method: selectedMethod,
                            status: 'Pending Admin Approval',
                          ),
                        );
                      });
                      Navigator.of(sheetContext).pop();
                      _showNotice(
                        '${isWithdraw ? "উইথড্র" : "ডিপোজিট"} রিকোয়েস্ট ($selectedMethod) অ্যাডমিন অ্যাপ্রুভালের জন্য জমা হয়েছে!',
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _accentGold,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      isWithdraw ? 'উইথড্র সাবমিট করুন' : 'ডিপোজিট কনফার্ম করুন',
                      style: const TextStyle(fontWeight: FontWeight.w800),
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

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'লেনদেনের ইতিহাস',
                style: TextStyle(
                  color: _inkDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              if (_transactions.isEmpty) ...[
                const Icon(
                  Icons.receipt_long_rounded,
                  size: 42,
                  color: _inkMuted,
                ),
                const SizedBox(height: 8),
                const Text(
                  'এখনো কোনো লেনদেনের রেকর্ড নেই।',
                  style: TextStyle(color: _inkMuted, fontSize: 14),
                ),
              ] else
                ..._transactions.take(5).map(
                  (tx) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      tx.type == 'Withdraw'
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: _accentGold,
                    ),
                    title: Text(
                      '${tx.type} • ${tx.amountLabel}',
                      style: const TextStyle(
                        color: _inkDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${tx.method} • ${tx.status}',
                      style: const TextStyle(color: _inkMuted, fontSize: 12),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showNotice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _exchangeDiamondsForCoins(int requiredDiamonds, int targetCoins) {
    if (_diamondsBalance < requiredDiamonds) {
      _showNotice('পর্যাপ্ত ডায়মন্ড নেই (প্রয়োজন $requiredDiamonds ডায়মন্ড)');
      return;
    }
    setState(() {
      _diamondsBalance -= requiredDiamonds;
      _coinsBalance += targetCoins;
    });
    _showNotice('$targetCoins মুদ্রা সফলভাবে বিনিময় হয়েছে!');
  }

  void _exchangeBeansForDiamonds() {
    if (_beansBalance < 4) {
      _showNotice('কমপক্ষে 4 Beans থাকলে 1 ডায়মন্ডে বদলানো যাবে।');
      return;
    }
    final gained = _beansBalance ~/ 4;
    setState(() {
      _beansBalance -= gained * 4;
      _diamondsBalance += gained;
    });
    _showNotice('$gained ডায়মন্ড যোগ হয়েছে!');
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.chevron_left_rounded, color: _inkDark, size: 30),
        ),
        title: Text(
          strings.t('wallet'),
          style: const TextStyle(
            color: _inkDark,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _showHistorySheet,
            child: Text(
              strings.t('record'),
              style: const TextStyle(
                color: _inkDark,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: _accentGold,
          unselectedLabelColor: _inkMuted,
          indicatorColor: _accentGold,
          indicatorWeight: 2.5,
          labelStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          tabs: [
            Tab(text: strings.t('diamonds')),
            Tab(text: strings.t('beans')),
            Tab(text: strings.t('coins')),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildDiamondsTab(strings),
              _buildBeansTab(strings),
              _buildCoinsTab(strings),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 1: Diamonds
  // ---------------------------------------------------------------------------
  Widget _buildDiamondsTab(AppStrings strings) {
    final currency = ref.watch(appCurrencyProvider);
    final selected = _packages[_selectedPackageIndex];
    final selectedPriceLabel = selected.formattedPrice(currency);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _WalletBalanceBanner(
                balance: _formatNumber(_diamondsBalance),
                subtitle: strings.t('balance'),
                historyLabel: strings.t('history'),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFA84BFF), Color(0xFF7B2FF7)],
                ),
                icon: Icons.diamond_rounded,
                iconColor: const Color(0xFF9333EA),
                onHistoryTap: _showHistorySheet,
              ),
              const SizedBox(height: 16),

              // First Charge Promo Header + 3-column Packages Grid
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.card_giftcard_rounded,
                                  color: Color(0xFFE53935),
                                  size: 26,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  strings.t('first_charge'),
                                  style: const TextStyle(
                                    color: Color(0xFFE07A16),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const _PromoMiniBadge(
                                  label: 'x400',
                                  icon: Icons.diamond_rounded,
                                ),
                                const SizedBox(width: 6),
                                const _PromoMiniBadge(
                                  label: 'x3D',
                                  icon: Icons.verified_rounded,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: _accentGold,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _packages.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        mainAxisExtent: 122,
                      ),
                      itemBuilder: (context, index) {
                        final pkg = _packages[index];
                        final isSelected = index == _selectedPackageIndex;
                        return InkWell(
                          onTap: () {
                            setState(() => _selectedPackageIndex = index);
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFFFF8EC)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? _accentGold
                                    : const Color(0xFFEAECEF),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.diamond_rounded,
                                        color: Color(0xFF9B51E0),
                                        size: 22,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _formatNumber(pkg.baseDiamonds),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: _inkDark,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        '+${pkg.bonusDiamonds}',
                                        style: const TextStyle(
                                          color: Color(0xFFE07A16),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                    horizontal: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? _accentGold
                                        : const Color(0xFFE8EAEE),
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    pkg.formattedPrice(currency),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF555B6A),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Bottom Recharge Checkout Bar
        Container(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            MediaQuery.paddingOf(context).bottom + 14,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    '${strings.t('total')} ',
                    style: const TextStyle(
                      color: _inkDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const Icon(
                    Icons.diamond_rounded,
                    color: Color(0xFF9B51E0),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatNumber(selected.totalDiamonds),
                    style: const TextStyle(
                      color: _inkDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    strings.t('details'),
                    style: const TextStyle(color: _inkMuted, fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: _inkMuted,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    _openLocalPaymentSheet(
                      isWithdraw: false,
                      presetAmountLabel: selectedPriceLabel,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF5A623),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    '$selectedPriceLabel ${strings.t('recharge_action')}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 2: Beans
  // ---------------------------------------------------------------------------
  Widget _buildBeansTab(AppStrings strings) {
    final convertibleDiamonds = _beansBalance ~/ 4;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _WalletBalanceBanner(
          balance: _formatNumber(_beansBalance),
          subtitle: strings.t('balance'),
          historyLabel: strings.t('history'),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFC800), Color(0xFFFF9500)],
          ),
          icon: Icons.monetization_on_rounded,
          iconColor: const Color(0xFFFF9800),
          onHistoryTap: _showHistorySheet,
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEAECEF)),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: _exchangeBeansForDiamonds,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF5E0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.currency_exchange_rounded,
                          color: Color(0xFF9B51E0),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          strings.t('convert_beans'),
                          style: const TextStyle(
                            color: _inkDark,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFC2C6D2),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(15),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              '*4 ${strings.t('beans')} = 1 ${strings.t('diamonds')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _inkMuted,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.help_outline_rounded,
                            size: 16,
                            color: _inkMuted,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '= $convertibleDiamonds ${strings.t('diamonds')}',
                      style: const TextStyle(
                        color: _inkDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton.icon(
            onPressed: () => _openLocalPaymentSheet(isWithdraw: true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF7C4DFF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.account_balance_rounded),
            label: Text(
              '${strings.t('withdraw_action')} (${ref.watch(appCurrencyProvider).currencyCode})',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 3: Coins
  // ---------------------------------------------------------------------------
  Widget _buildCoinsTab(AppStrings strings) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _WalletBalanceBanner(
          balance: _formatNumber(_coinsBalance),
          subtitle: strings.t('balance'),
          historyLabel: strings.t('history'),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF8800), Color(0xFFFF3B30)],
          ),
          icon: Icons.stars_rounded,
          iconColor: const Color(0xFFFFB300),
          onHistoryTap: _showHistorySheet,
        ),
        const SizedBox(height: 16),

        // Diamond Balance + Custom Exchange Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3EF),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.diamond_rounded,
                          color: Color(0xFF9B51E0),
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${strings.t('diamonds')}: $_diamondsBalance',
                            style: const TextStyle(
                              color: _inkDark,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '💎 1 ${strings.t('diamonds')} = 🪙 10 ${strings.t('coins')}',
                      style: const TextStyle(color: _inkMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  _showNotice('1 ${strings.t('diamonds')} = 10 ${strings.t('coins')}');
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE07A16),
                  side: const BorderSide(color: Color(0xFFE07A16)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  strings.t('custom_exchange'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Fixed Diamond -> Coin Exchange Rows
        ..._coinExchanges.map((item) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      color: Color(0xFFFFB300),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${item.coins}',
                        style: const TextStyle(
                          color: _inkDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          _exchangeDiamondsForCoins(item.diamonds, item.coins),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE07A16),
                        side: const BorderSide(color: Color(0xFFE07A16)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      icon: const Icon(
                        Icons.diamond_rounded,
                        color: Color(0xFF9B51E0),
                        size: 16,
                      ),
                      label: Text(
                        '${item.diamonds}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFEEEFF4)),
            ],
          );
        }),

        const SizedBox(height: 20),
        Center(
          child: OutlinedButton(
            onPressed: () => _showNotice('support@myvoice.app'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _accentGold,
              side: const BorderSide(color: _accentGold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: Text(
              strings.t('help_center'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _WalletBalanceBanner extends StatefulWidget {
  const _WalletBalanceBanner({
    required this.balance,
    required this.subtitle,
    required this.historyLabel,
    required this.gradient,
    required this.icon,
    required this.iconColor,
    required this.onHistoryTap,
  });

  final String balance;
  final String subtitle;
  final String historyLabel;
  final Gradient gradient;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onHistoryTap;

  @override
  State<_WalletBalanceBanner> createState() => _WalletBalanceBannerState();
}

class _WalletBalanceBannerState extends State<_WalletBalanceBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 142,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFFFF3C4).withValues(alpha: 0.65),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.iconColor.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle 3D specular highlight glow
          Positioned(
            top: -30,
            left: -20,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.25),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: InkWell(
              onTap: widget.onHistoryTap,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.historyLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              const SizedBox(width: 10),
              // 3D Animated Floating Metallic Medallion
              AnimatedBuilder(
                animation: _floatCtrl,
                builder: (context, child) {
                  final v = Curves.easeInOut.transform(_floatCtrl.value);
                  return Transform.translate(
                    offset: Offset(0, -3 + v * 6),
                    child: Transform.scale(
                      scale: 0.96 + v * 0.08,
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFF8E1),
                        Color(0xFFF59E0B),
                        Color(0xFFB45309),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: Alignment(-0.3, -0.35),
                        colors: [Colors.white, Color(0xFFF1F5F9)],
                      ),
                    ),
                    child: Icon(widget.icon, color: widget.iconColor, size: 38),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.balance,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        shadows: [
                          Shadow(
                            color: Color(0x40000000),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.94),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PromoMiniBadge extends StatelessWidget {
  const _PromoMiniBadge({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFE0B2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF9B51E0)),
          const SizedBox(width: 2),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFE07A16),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
