import { describe, expect, it } from 'vitest';
import { hasPermission } from '../rbacService';
import { generateIdempotencyKey, validateWalletAdjustment } from '../walletLedgerService';
import { validateWithdrawalApproval } from '../paymentWithdrawalService';

describe('Admin RBAC Permission Matrix', () => {
  it('grants Super Admin wildcard access', () => {
    expect(hasPermission('Super Admin', 'wallet.adjust')).toBe(true);
    expect(hasPermission('Super Admin', 'system.settings')).toBe(true);
  });

  it('restricts Customer Support Admin from wallet and finance actions', () => {
    expect(hasPermission('Customer Support Admin', 'support.reply')).toBe(true);
    expect(hasPermission('Customer Support Admin', 'wallet.adjust')).toBe(false);
    expect(hasPermission('Customer Support Admin', 'finance.withdrawals.approve')).toBe(false);
  });

  it('allows Finance Admin to approve withdrawals but not change system settings', () => {
    expect(hasPermission('Finance Admin', 'finance.withdrawals.approve')).toBe(true);
    expect(hasPermission('Finance Admin', 'system.settings')).toBe(false);
  });
});

describe('Diamond Wallet & Immutable Ledger Guards', () => {
  it('prevents negative Diamond balance', () => {
    const err = validateWalletAdjustment(
      { targetUserId: 'u-1', deltaDiamonds: -500, txType: 'debit', reason: 'Chargeback' },
      300
    );
    expect(err).toContain('Insufficient Diamond balance');
  });

  it('requires an audit reason of at least 4 characters', () => {
    const err = validateWalletAdjustment(
      { targetUserId: 'u-1', deltaDiamonds: 100, txType: 'credit', reason: 'ok' },
      300
    );
    expect(err).toContain('Audit reason');
  });

  it('generates unique idempotency keys', () => {
    const k1 = generateIdempotencyKey('dmd');
    const k2 = generateIdempotencyKey('dmd');
    expect(k1).not.toBe(k2);
  });
});

describe('Host Withdrawal KYC & Balance Guards', () => {
  it('blocks withdrawal approval when host KYC is not verified', () => {
    const err = validateWithdrawalApproval({
      withdrawalId: 'WDR-1',
      decision: 'approved',
      reason: 'Reviewed',
      kycVerified: false,
      availableHostBalance: 500,
      requestedAmount: 100,
    });
    expect(err).toContain('KYC verification is required');
  });

  it('blocks withdrawal approval when requested amount exceeds available host balance', () => {
    const err = validateWithdrawalApproval({
      withdrawalId: 'WDR-2',
      decision: 'approved',
      reason: 'Reviewed',
      kycVerified: true,
      availableHostBalance: 100,
      requestedAmount: 250,
    });
    expect(err).toContain('Insufficient available Host Earnings balance');
  });

  it('allows valid KYC-verified host withdrawal approval', () => {
    const err = validateWithdrawalApproval({
      withdrawalId: 'WDR-3',
      decision: 'approved',
      reason: 'KYC & Balance verified',
      kycVerified: true,
      availableHostBalance: 500,
      requestedAmount: 250,
    });
    expect(err).toBeNull();
  });
});
