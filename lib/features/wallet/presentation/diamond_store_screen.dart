import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_languages.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/diamond_billing_models.dart';

/// Phase B Flutter Diamond Store Screen (Google Play Billing compatible).
///
/// Displays BDT Diamond packages, Purchase Confirmation, Payment Processing,
/// server-side verification status (never fakes real-money credits),
/// Restore / Reconcile Purchases, and Diamond Transaction History.
class DiamondStoreScreen extends ConsumerStatefulWidget {
  const DiamondStoreScreen({super.key});

  @override
  ConsumerState<DiamondStoreScreen> createState() => _DiamondStoreScreenState();
}

class _DiamondStoreScreenState extends ConsumerState<DiamondStoreScreen> {
  final int _diamondBalance = 0;
  final int _totalPurchased = 0;
  final int _bonusDiamonds = 0;
  bool _isProcessing = false;

  final List<DiamondTransactionRecord> _history = [
    DiamondTransactionRecord(
      id: 'LEDGER-001',
      txType: 'system_init',
      diamondDelta: 0,
      balanceAfter: 0,
      reason: 'Diamond Wallet initialized (separate from Host Earnings)',
      createdAt: DateTime(2026, 12, 21),
    ),
  ];

  Future<void> _confirmAndPurchase(DiamondPackage pkg) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: const Color(0xFF17103D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Text('💎', style: TextStyle(fontSize: 26)),
                  SizedBox(width: 8),
                  Text(
                    'Confirm Google Play Purchase',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _summaryRow('Package', pkg.title),
                    const SizedBox(height: 6),
                    _summaryRow('SKU', pkg.sku),
                    const SizedBox(height: 6),
                    _summaryRow('Bonus', '+${pkg.bonusDiamonds} 💎'),
                    const SizedBox(height: 6),
                    _summaryRow('Total Price', pkg.formattedPrice),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Diamonds are virtual in-app currency and cannot be withdrawn as cash. Purchases are verified server-side.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(sheetCtx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7138F5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Continue with Google Play (${pkg.formattedPrice})',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isProcessing = true);
    final service = ref.read(diamondBillingServiceProvider);
    final result = await service.verifyGooglePlayPurchase(
      productId: pkg.sku,
      purchaseToken: 'gp_tok_${DateTime.now().millisecondsSinceEpoch}',
      idempotencyKey: 'idem_${DateTime.now().millisecondsSinceEpoch}',
    );
    if (!mounted) return;
    setState(() => _isProcessing = false);

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF17103D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          switch (result.status) {
            PurchaseFlowStatus.verified => '✅ Purchase Verified',
            PurchaseFlowStatus.pending => '⏳ Verification Pending',
            PurchaseFlowStatus.disabled => '🔒 Sandbox / Pre-Approval Mode',
            _ => '❌ Purchase Failed',
          },
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 17,
          ),
        ),
        content: Text(
          result.message,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _restorePurchases() async {
    final msg = await ref.read(diamondBillingServiceProvider).restorePurchases();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF17103D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Diamond Transaction Ledger',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              ..._history.map(
                (tx) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF2B1F5E),
                    child: Text('💎'),
                  ),
                  title: Text(
                    tx.reason,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  subtitle: Text(
                    '${tx.id} • ${tx.txType}',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  trailing: Text(
                    '${tx.diamondDelta >= 0 ? '+' : ''}${tx.diamondDelta}',
                    style: const TextStyle(
                      color: Color(0xFF7DF9FF),
                      fontWeight: FontWeight.w900,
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

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final packages = ref.read(diamondBillingServiceProvider).getPackages();

    return Directionality(
      textDirection: strings.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFF0E0922),
        appBar: AppBar(
          backgroundColor: const Color(0xFF17103D),
          foregroundColor: Colors.white,
          title: const Text(
            'Diamond Store',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          actions: [
            IconButton(
              tooltip: 'Restore Purchases',
              onPressed: _restorePurchases,
              icon: const Icon(Icons.restore_rounded),
            ),
            IconButton(
              tooltip: 'Diamond History',
              onPressed: _showHistorySheet,
              icon: const Icon(Icons.receipt_long_rounded),
            ),
          ],
        ),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Balance Hero Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7138F5), Color(0xFF2563EB)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Diamond Balance',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Text('💎', style: TextStyle(fontSize: 30)),
                          const SizedBox(width: 8),
                          Text(
                            '$_diamondBalance',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Purchased: $_totalPurchased  •  Bonus: $_bonusDiamonds',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Compliance / Pre-Approval Notice
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF241B4D),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        color: Color(0xFFFFD54F),
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Google Play Billing • Server-Verified Workflow. Live payments remain disabled until merchant approval.',
                          style: TextStyle(color: Colors.white70, fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                const Text(
                  'Select Diamond Package (BDT)',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),

                // 5 BDT Diamond Packages Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: packages.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.08,
                  ),
                  itemBuilder: (_, idx) {
                    final pkg = packages[idx];
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: _isProcessing ? null : () => _confirmAndPurchase(pkg),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A133B),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: pkg.isPopular
                                ? const Color(0xFF00D4FF)
                                : Colors.white12,
                            width: pkg.isPopular ? 1.6 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (pkg.bonusDiamonds > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981)
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '+${pkg.bonusDiamonds} Bonus',
                                  style: const TextStyle(
                                    color: Color(0xFF4ADE80),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 6),
                            const Text('💎', style: TextStyle(fontSize: 28)),
                            const SizedBox(height: 4),
                            Text(
                              pkg.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF7138F5), Color(0xFF2563EB)],
                                ),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                pkg.formattedPrice,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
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
            if (_isProcessing)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00D4FF)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
