import { isSupabaseConfigured, supabase } from '../lib/supabase';

export interface WalletAdjustmentInput {
  targetUserId: string;
  deltaDiamonds: number;
  txType: 'credit' | 'debit' | 'refund' | 'transfer';
  reason: string;
  idempotencyKey?: string;
}

export interface WalletAdjustmentResult {
  status: 'ok' | 'duplicate' | 'demo';
  txRef: string;
  newBalance?: number;
}

export function generateIdempotencyKey(prefix = 'dmd'): string {
  const rand = Math.random().toString(36).slice(2, 10).toUpperCase();
  return `${prefix}-${Date.now()}-${rand}`;
}

export function validateWalletAdjustment(
  input: WalletAdjustmentInput,
  currentBalance?: number
): string | null {
  if (!input.targetUserId.trim()) return 'Target user ID is required.';
  if (!Number.isInteger(input.deltaDiamonds) || input.deltaDiamonds === 0) {
    return 'Delta diamonds must be a non-zero integer.';
  }
  if (input.reason.trim().length < 4) {
    return 'Audit reason must be at least 4 characters.';
  }
  if (typeof currentBalance === 'number' && currentBalance + input.deltaDiamonds < 0) {
    return 'Insufficient Diamond balance (negative balances are prohibited).';
  }
  return null;
}

/**
 * Executes an atomic, immutable Diamond Wallet adjustment via the
 * `admin-wallet-adjust` Edge Function. Never writes directly to `user_wallets`.
 */
export async function adjustDiamondWallet(
  input: WalletAdjustmentInput
): Promise<WalletAdjustmentResult> {
  const validationError = validateWalletAdjustment(input);
  if (validationError) {
    throw new Error(validationError);
  }

  const idempotencyKey = input.idempotencyKey ?? generateIdempotencyKey('dmd');

  if (!isSupabaseConfigured || !supabase) {
    return {
      status: 'demo',
      txRef: `TXN-DMD-DEMO-${Date.now().toString().slice(-6)}`,
    };
  }

  const { data, error } = await supabase.functions.invoke('admin-wallet-adjust', {
    body: {
      targetUserId: input.targetUserId,
      deltaDiamonds: input.deltaDiamonds,
      txType: input.txType,
      reason: input.reason.trim(),
      idempotencyKey,
    },
  });

  if (error) {
    throw new Error(error.message || 'Wallet adjustment failed on backend.');
  }

  return {
    status: data?.status ?? 'ok',
    txRef: data?.tx_ref ?? idempotencyKey,
    newBalance: data?.new_balance,
  };
}
