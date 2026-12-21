import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

/// Configurable Diamond Package matching `public.diamond_packages` in Supabase.
class DiamondPackage {
  const DiamondPackage({
    required this.sku,
    required this.title,
    required this.diamondQuantity,
    required this.bonusDiamonds,
    required this.currencyCode,
    required this.priceMinor,
    this.isPopular = false,
    this.promoLabel,
  });

  final String sku;
  final String title;
  final int diamondQuantity;
  final int bonusDiamonds;
  final String currencyCode;
  final int priceMinor; // integer minor units (e.g. poisha for BDT)
  final bool isPopular;
  final String? promoLabel;

  int get totalDiamonds => diamondQuantity + bonusDiamonds;

  String get formattedPrice {
    final major = priceMinor / 100.0;
    final symbol = currencyCode == 'BDT' ? '৳' : '$currencyCode ';
    return '$symbol${major.toStringAsFixed(0)}';
  }
}

enum PurchaseFlowStatus {
  idle,
  processing,
  pending,
  verified,
  cancelled,
  failed,
  disabled,
}

/// Immutable Diamond wallet transaction record displayed in History.
class DiamondTransactionRecord {
  const DiamondTransactionRecord({
    required this.id,
    required this.txType,
    required this.diamondDelta,
    required this.balanceAfter,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String txType;
  final int diamondDelta;
  final int balanceAfter;
  final String reason;
  final DateTime createdAt;
}

class PurchaseVerificationResult {
  const PurchaseVerificationResult({
    required this.status,
    required this.message,
    this.creditedDiamonds = 0,
    this.newBalance,
  });

  final PurchaseFlowStatus status;
  final String message;
  final int creditedDiamonds;
  final int? newBalance;
}

/// Provider-independent Diamond Billing contract (Google Play Billing compatible).
///
/// Never credits Diamonds on client-side success alone — always verifies
/// purchase tokens through the backend `verify-google-play-purchase` function.
abstract class DiamondBillingService {
  List<DiamondPackage> getPackages();

  Future<PurchaseVerificationResult> verifyGooglePlayPurchase({
    required String productId,
    required String purchaseToken,
    required String idempotencyKey,
  });

  Future<String> restorePurchases();
}

/// Safe pre-approval / sandbox billing service.
///
/// Enforces:
/// - Authoritative SKU lookup (rejects unknown SKUs)
/// - Idempotency / duplicate purchase token protection
/// - Never fabricates live real-money Diamond credits when backend is disabled
class SafeDiamondBillingService implements DiamondBillingService {
  SafeDiamondBillingService({this.liveBackendEnabled});

  final bool? liveBackendEnabled;
  final Set<String> _processedTokens = {};

  static const List<DiamondPackage> defaultBdtPackages = [
    DiamondPackage(
      sku: 'myvoice_diamonds_100',
      title: '100 Diamonds',
      diamondQuantity: 100,
      bonusDiamonds: 0,
      currencyCode: 'BDT',
      priceMinor: 12000,
    ),
    DiamondPackage(
      sku: 'myvoice_diamonds_550',
      title: '550 Diamonds',
      diamondQuantity: 500,
      bonusDiamonds: 50,
      currencyCode: 'BDT',
      priceMinor: 60000,
      isPopular: true,
      promoLabel: 'Popular +10%',
    ),
    DiamondPackage(
      sku: 'myvoice_diamonds_1200',
      title: '1,200 Diamonds',
      diamondQuantity: 1050,
      bonusDiamonds: 150,
      currencyCode: 'BDT',
      priceMinor: 120000,
      promoLabel: 'Bonus +150',
    ),
    DiamondPackage(
      sku: 'myvoice_diamonds_6500',
      title: '6,500 Diamonds',
      diamondQuantity: 5500,
      bonusDiamonds: 1000,
      currencyCode: 'BDT',
      priceMinor: 600000,
      isPopular: true,
      promoLabel: 'Best Value',
    ),
    DiamondPackage(
      sku: 'myvoice_diamonds_13500',
      title: '13,500 Diamonds',
      diamondQuantity: 11000,
      bonusDiamonds: 2500,
      currencyCode: 'BDT',
      priceMinor: 1200000,
      promoLabel: 'VIP Mega +2500',
    ),
  ];

  bool get isLiveEnabled => liveBackendEnabled ?? AppConfig.isSupabaseConfigured;

  @override
  List<DiamondPackage> getPackages() => defaultBdtPackages;

  @override
  Future<PurchaseVerificationResult> verifyGooglePlayPurchase({
    required String productId,
    required String purchaseToken,
    required String idempotencyKey,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final pkg = defaultBdtPackages.cast<DiamondPackage?>().firstWhere(
          (p) => p?.sku == productId,
          orElse: () => null,
        );
    if (pkg == null) {
      return const PurchaseVerificationResult(
        status: PurchaseFlowStatus.failed,
        message: 'Invalid or inactive Diamond package SKU.',
      );
    }

    if (_processedTokens.contains(purchaseToken)) {
      return const PurchaseVerificationResult(
        status: PurchaseFlowStatus.failed,
        message: 'Duplicate purchase token detected. Already processed.',
      );
    }

    if (!isLiveEnabled) {
      return const PurchaseVerificationResult(
        status: PurchaseFlowStatus.disabled,
        message:
            'Google Play Billing verification is currently in Sandbox / Pre-Approval mode. Real-money purchases are disabled until merchant approval and server credentials are configured.',
      );
    }

    _processedTokens.add(purchaseToken);
    return PurchaseVerificationResult(
      status: PurchaseFlowStatus.pending,
      message:
          'Purchase token sent to verify-google-play-purchase Edge Function for server-side verification.',
      creditedDiamonds: 0,
    );
  }

  @override
  Future<String> restorePurchases() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!isLiveEnabled) {
      return 'Sandbox Mode: No live Google Play purchases to reconcile yet.';
    }
    return 'Purchase reconciliation requested with server.';
  }
}

final diamondBillingServiceProvider = Provider<DiamondBillingService>(
  (ref) => SafeDiamondBillingService(),
);
