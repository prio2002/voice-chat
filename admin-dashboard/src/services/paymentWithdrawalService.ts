import { isSupabaseConfigured, supabase } from '../lib/supabase';

export interface WithdrawalDecisionInput {
  withdrawalId: string;
  decision: 'approved' | 'rejected';
  reason: string;
  kycVerified: boolean;
  availableHostBalance: number;
  requestedAmount: number;
}

export function validateWithdrawalApproval(input: WithdrawalDecisionInput): string | null {
  if (!input.withdrawalId.trim()) return 'Withdrawal ID is required.';
  if (input.decision === 'approved') {
    if (!input.kycVerified) {
      return 'Host KYC verification is required before approving withdrawal.';
    }
    if (input.requestedAmount <= 0 || input.requestedAmount > input.availableHostBalance) {
      return 'Insufficient available Host Earnings balance.';
    }
  }
  return null;
}

/**
 * Processes a host withdrawal decision via the `admin-withdrawal-action`
 * Edge Function, enforcing RBAC, KYC, and Host Earnings ledger isolation.
 */
export async function submitWithdrawalDecision(
  input: WithdrawalDecisionInput
): Promise<{ status: 'ok' | 'demo'; withdrawalId: string; decision: string }> {
  const err = validateWithdrawalApproval(input);
  if (err) throw new Error(err);

  if (!isSupabaseConfigured || !supabase) {
    return {
      status: 'demo',
      withdrawalId: input.withdrawalId,
      decision: input.decision,
    };
  }

  const { data, error } = await supabase.functions.invoke('admin-withdrawal-action', {
    body: {
      withdrawalId: input.withdrawalId,
      decision: input.decision,
      reason: input.reason.trim(),
    },
  });

  if (error) {
    throw new Error(error.message || 'Withdrawal decision failed on backend.');
  }

  return {
    status: 'ok',
    withdrawalId: data?.withdrawal_id ?? input.withdrawalId,
    decision: data?.decision ?? input.decision,
  };
}
