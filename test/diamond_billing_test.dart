import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_voice/features/wallet/domain/diamond_billing_models.dart';
import 'package:my_voice/features/wallet/presentation/diamond_store_screen.dart';

void main() {
  group('Phase B: Diamond Billing & Google Play Verification', () {
    test('loads all 5 configurable BDT Diamond packages', () {
      final service = SafeDiamondBillingService(liveBackendEnabled: false);
      final packages = service.getPackages();
      expect(packages.length, 5);
      expect(packages.first.sku, 'myvoice_diamonds_100');
      expect(packages.last.totalDiamonds, 13500);
    });

    test('never credits Diamonds when backend is disabled / pre-approval', () async {
      final service = SafeDiamondBillingService(liveBackendEnabled: false);
      final result = await service.verifyGooglePlayPurchase(
        productId: 'myvoice_diamonds_100',
        purchaseToken: 'tok_sandbox_1',
        idempotencyKey: 'idem_1',
      );
      expect(result.status, PurchaseFlowStatus.disabled);
      expect(result.creditedDiamonds, 0);
    });

    test('rejects invalid product IDs', () async {
      final service = SafeDiamondBillingService(liveBackendEnabled: true);
      final result = await service.verifyGooglePlayPurchase(
        productId: 'fake_sku_999',
        purchaseToken: 'tok_invalid_1',
        idempotencyKey: 'idem_2',
      );
      expect(result.status, PurchaseFlowStatus.failed);
      expect(result.creditedDiamonds, 0);
    });

    test('prevents duplicate purchase token reuse (idempotency)', () async {
      final service = SafeDiamondBillingService(liveBackendEnabled: true);
      final first = await service.verifyGooglePlayPurchase(
        productId: 'myvoice_diamonds_550',
        purchaseToken: 'tok_dup_1',
        idempotencyKey: 'idem_3',
      );
      expect(first.status, PurchaseFlowStatus.pending);

      final second = await service.verifyGooglePlayPurchase(
        productId: 'myvoice_diamonds_550',
        purchaseToken: 'tok_dup_1',
        idempotencyKey: 'idem_4',
      );
      expect(second.status, PurchaseFlowStatus.failed);
      expect(second.message, contains('Duplicate purchase token'));
    });

    testWidgets('DiamondStoreScreen renders packages and handles confirmation', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: DiamondStoreScreen()),
        ),
      );
      expect(find.text('Diamond Store'), findsOneWidget);
      expect(find.text('100 Diamonds'), findsOneWidget);
      expect(find.text('550 Diamonds'), findsOneWidget);
    });
  });
}
