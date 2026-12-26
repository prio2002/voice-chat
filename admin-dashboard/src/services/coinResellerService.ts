import { isSupabaseConfigured, supabase } from '../lib/supabase';

export type ResellerTier = 'Bronze' | 'Silver' | 'Gold' | 'Diamond Agency';
export type ResellerStatus = 'active' | 'suspended' | 'pending';
export type ResellerTxType = 'admin_topup' | 'user_sale' | 'admin_deduct' | 'refund';

export interface CoinReseller {
  id: string;
  resellerCode: string;
  name: string;
  phone: string;
  email: string;
  country: string;
  tier: ResellerTier;
  coinBalance: number;
  totalPurchased: number;
  totalSold: number;
  discountPercent: number;
  kycVerified: boolean;
  status: ResellerStatus;
  createdAt: string;
}

export interface ResellerCoinTransaction {
  id: string;
  txRef: string;
  resellerId: string;
  resellerName: string;
  resellerCode: string;
  txType: ResellerTxType;
  coinAmount: number;
  cashAmount: number;
  currency: string;
  targetUserId?: string;
  targetUsername?: string;
  balanceBefore: number;
  balanceAfter: number;
  note: string;
  createdAt: string;
}

const RESELLERS_KEY = 'funmela_coin_resellers_v1';
const TX_KEY = 'funmela_coin_reseller_txs_v1';

const INITIAL_RESELLERS: CoinReseller[] = [
  {
    id: 'rsl-1',
    resellerCode: 'RSL-1001',
    name: 'Dhaka Royal Coin Agency',
    phone: '+880 1711-000101',
    email: 'dhaka.reseller@funmela.app',
    country: 'Bangladesh',
    tier: 'Diamond Agency',
    coinBalance: 250000,
    totalPurchased: 850000,
    totalSold: 600000,
    discountPercent: 12,
    kycVerified: true,
    status: 'active',
    createdAt: '2026-12-20',
  },
  {
    id: 'rsl-2',
    resellerCode: 'RSL-1002',
    name: 'Chattogram Fast TopUp',
    phone: '+880 1812-000202',
    email: 'ctg.coins@funmela.app',
    country: 'Bangladesh',
    tier: 'Gold',
    coinBalance: 120000,
    totalPurchased: 320000,
    totalSold: 200000,
    discountPercent: 10,
    kycVerified: true,
    status: 'active',
    createdAt: '2026-12-22',
  },
  {
    id: 'rsl-3',
    resellerCode: 'RSL-1003',
    name: 'Sylhet Official Seller',
    phone: '+880 1913-000303',
    email: 'sylhet.seller@funmela.app',
    country: 'Bangladesh',
    tier: 'Silver',
    coinBalance: 45000,
    totalPurchased: 95000,
    totalSold: 50000,
    discountPercent: 8,
    kycVerified: false,
    status: 'active',
    createdAt: '2026-12-25',
  },
];

const INITIAL_TXS: ResellerCoinTransaction[] = [
  {
    id: 'rtx-1',
    txRef: 'TOPUP-20261226-001',
    resellerId: 'rsl-1',
    resellerName: 'Dhaka Royal Coin Agency',
    resellerCode: 'RSL-1001',
    txType: 'admin_topup',
    coinAmount: 200000,
    cashAmount: 17600,
    currency: 'BDT',
    balanceBefore: 50000,
    balanceAfter: 250000,
    note: 'bKash Merchant wholesale payment verified',
    createdAt: '2026-12-26 11:30',
  },
  {
    id: 'rtx-2',
    txRef: 'SALE-20261226-002',
    resellerId: 'rsl-1',
    resellerName: 'Dhaka Royal Coin Agency',
    resellerCode: 'RSL-1001',
    txType: 'user_sale',
    coinAmount: 10000,
    cashAmount: 1000,
    currency: 'BDT',
    targetUserId: 'FM-1001',
    targetUsername: 'user1@myvoice.app',
    balanceBefore: 260000,
    balanceAfter: 250000,
    note: 'Direct user coin recharge by reseller',
    createdAt: '2026-12-26 12:15',
  },
];

function loadLocalResellers(): CoinReseller[] {
  try {
    const raw = localStorage.getItem(RESELLERS_KEY);
    if (!raw) return INITIAL_RESELLERS;
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : INITIAL_RESELLERS;
  } catch {
    return INITIAL_RESELLERS;
  }
}

function saveLocalResellers(list: CoinReseller[]): void {
  try {
    localStorage.setItem(RESELLERS_KEY, JSON.stringify(list));
  } catch {
    // ignore storage errors
  }
}

function loadLocalTxs(): ResellerCoinTransaction[] {
  try {
    const raw = localStorage.getItem(TX_KEY);
    if (!raw) return INITIAL_TXS;
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : INITIAL_TXS;
  } catch {
    return INITIAL_TXS;
  }
}

function saveLocalTxs(list: ResellerCoinTransaction[]): void {
  try {
    localStorage.setItem(TX_KEY, JSON.stringify(list));
  } catch {
    // ignore storage errors
  }
}

export async function listCoinResellers(): Promise<CoinReseller[]> {
  if (isSupabaseConfigured && supabase) {
    try {
      const { data, error } = await supabase
        .from('coin_resellers')
        .select('*')
        .order('created_at', { ascending: false });
      if (!error && data) {
        return data.map((r) => ({
          id: String(r.id),
          resellerCode: String(r.reseller_code),
          name: String(r.name),
          phone: String(r.phone),
          email: String(r.email ?? ''),
          country: String(r.country ?? 'Bangladesh'),
          tier: r.tier as ResellerTier,
          coinBalance: Number(r.coin_balance ?? 0),
          totalPurchased: Number(r.total_purchased ?? 0),
          totalSold: Number(r.total_sold ?? 0),
          discountPercent: Number(r.discount_percent ?? 8),
          kycVerified: Boolean(r.kyc_verified),
          status: r.status as ResellerStatus,
          createdAt: String(r.created_at ?? '').slice(0, 10),
        }));
      }
    } catch {
      // fallback
    }
  }
  return loadLocalResellers();
}

export async function listResellerTransactions(): Promise<ResellerCoinTransaction[]> {
  if (isSupabaseConfigured && supabase) {
    try {
      const { data, error } = await supabase
        .from('reseller_coin_transactions')
        .select('*, coin_resellers(name, reseller_code)')
        .order('created_at', { ascending: false })
        .limit(100);
      if (!error && data) {
        return data.map((t) => {
          const rel = t.coin_resellers as { name?: string; reseller_code?: string } | null;
          return {
            id: String(t.id),
            txRef: String(t.tx_ref),
            resellerId: String(t.reseller_id),
            resellerName: String(rel?.name ?? 'Reseller'),
            resellerCode: String(rel?.reseller_code ?? ''),
            txType: t.tx_type as ResellerTxType,
            coinAmount: Number(t.coin_amount ?? 0),
            cashAmount: Number(t.cash_amount ?? 0),
            currency: String(t.currency ?? 'BDT'),
            targetUserId: t.target_user_id ? String(t.target_user_id) : undefined,
            targetUsername: t.target_username ? String(t.target_username) : undefined,
            balanceBefore: Number(t.balance_before ?? 0),
            balanceAfter: Number(t.balance_after ?? 0),
            note: String(t.note ?? ''),
            createdAt: String(t.created_at ?? '').slice(0, 16).replace('T', ' '),
          };
        });
      }
    } catch {
      // fallback
    }
  }
  return loadLocalTxs();
}

export async function createCoinReseller(input: {
  name: string;
  phone: string;
  email: string;
  country: string;
  tier: ResellerTier;
  discountPercent: number;
  kycVerified: boolean;
}): Promise<CoinReseller> {
  const existing = loadLocalResellers();
  const nextNum = 1001 + existing.length + Math.floor(Math.random() * 50);
  const resellerCode = `RSL-${nextNum}`;
  const today = new Date().toISOString().slice(0, 10);

  if (isSupabaseConfigured && supabase) {
    try {
      const { data, error } = await supabase
        .from('coin_resellers')
        .insert({
          reseller_code: resellerCode,
          name: input.name,
          phone: input.phone,
          email: input.email,
          country: input.country,
          tier: input.tier,
          discount_percent: input.discountPercent,
          kyc_verified: input.kycVerified,
          status: 'active',
        })
        .select()
        .single();
      if (!error && data) {
        return {
          id: String(data.id),
          resellerCode,
          ...input,
          coinBalance: 0,
          totalPurchased: 0,
          totalSold: 0,
          status: 'active',
          createdAt: today,
        };
      }
    } catch {
      // fallback
    }
  }

  const created: CoinReseller = {
    id: `rsl-${Date.now()}`,
    resellerCode,
    ...input,
    coinBalance: 0,
    totalPurchased: 0,
    totalSold: 0,
    status: 'active',
    createdAt: today,
  };
  saveLocalResellers([created, ...existing]);
  return created;
}

export async function topupResellerCoins(params: {
  resellerId: string;
  coinAmount: number;
  cashAmount: number;
  currency: string;
  note: string;
}): Promise<{ reseller: CoinReseller; tx: ResellerCoinTransaction }> {
  const txRef = `TOPUP-${Date.now()}`;
  const nowStr = new Date().toISOString().slice(0, 16).replace('T', ' ');

  if (isSupabaseConfigured && supabase) {
    try {
      const { error } = await supabase.rpc('admin_topup_reseller_coins', {
        p_reseller_id: params.resellerId,
        p_coin_amount: params.coinAmount,
        p_cash_amount: params.cashAmount,
        p_currency: params.currency,
        p_tx_ref: txRef,
        p_note: params.note,
      });
      if (!error) {
        const all = await listCoinResellers();
        const found = all.find((r) => r.id === params.resellerId)!;
        const tx: ResellerCoinTransaction = {
          id: `rtx-${Date.now()}`,
          txRef,
          resellerId: found.id,
          resellerName: found.name,
          resellerCode: found.resellerCode,
          txType: 'admin_topup',
          coinAmount: params.coinAmount,
          cashAmount: params.cashAmount,
          currency: params.currency,
          balanceBefore: found.coinBalance - params.coinAmount,
          balanceAfter: found.coinBalance,
          note: params.note,
          createdAt: nowStr,
        };
        return { reseller: found, tx };
      }
    } catch {
      // fallback to local
    }
  }

  const resellers = loadLocalResellers();
  const target = resellers.find((r) => r.id === params.resellerId);
  if (!target) throw new Error('Reseller not found');

  const balanceBefore = target.coinBalance;
  const balanceAfter = balanceBefore + params.coinAmount;
  const updatedReseller: CoinReseller = {
    ...target,
    coinBalance: balanceAfter,
    totalPurchased: target.totalPurchased + params.coinAmount,
  };
  saveLocalResellers(
    resellers.map((r) => (r.id === target.id ? updatedReseller : r))
  );

  const tx: ResellerCoinTransaction = {
    id: `rtx-${Date.now()}`,
    txRef,
    resellerId: target.id,
    resellerName: target.name,
    resellerCode: target.resellerCode,
    txType: 'admin_topup',
    coinAmount: params.coinAmount,
    cashAmount: params.cashAmount,
    currency: params.currency,
    balanceBefore,
    balanceAfter,
    note: params.note || 'Admin wholesale coin credit',
    createdAt: nowStr,
  };
  saveLocalTxs([tx, ...loadLocalTxs()]);
  return { reseller: updatedReseller, tx };
}

export async function sellCoinsFromResellerToUser(params: {
  resellerId: string;
  targetUserId: string;
  targetUsername: string;
  coinAmount: number;
  note: string;
}): Promise<{ reseller: CoinReseller; tx: ResellerCoinTransaction }> {
  const txRef = `SALE-${Date.now()}`;
  const nowStr = new Date().toISOString().slice(0, 16).replace('T', ' ');

  if (isSupabaseConfigured && supabase) {
    try {
      const { error } = await supabase.rpc('reseller_sell_coins_to_user', {
        p_reseller_id: params.resellerId,
        p_target_user_id: params.targetUserId,
        p_target_username: params.targetUsername,
        p_coin_amount: params.coinAmount,
        p_tx_ref: txRef,
        p_note: params.note,
      });
      if (!error) {
        const all = await listCoinResellers();
        const found = all.find((r) => r.id === params.resellerId)!;
        const tx: ResellerCoinTransaction = {
          id: `rtx-${Date.now()}`,
          txRef,
          resellerId: found.id,
          resellerName: found.name,
          resellerCode: found.resellerCode,
          txType: 'user_sale',
          coinAmount: params.coinAmount,
          cashAmount: 0,
          currency: 'BDT',
          targetUserId: params.targetUserId,
          targetUsername: params.targetUsername,
          balanceBefore: found.coinBalance + params.coinAmount,
          balanceAfter: found.coinBalance,
          note: params.note,
          createdAt: nowStr,
        };
        return { reseller: found, tx };
      }
    } catch {
      // fallback to local
    }
  }

  const resellers = loadLocalResellers();
  const target = resellers.find((r) => r.id === params.resellerId);
  if (!target) throw new Error('Reseller not found');
  if (target.status !== 'active') throw new Error('Reseller account is suspended');
  if (target.coinBalance < params.coinAmount) {
    throw new Error(
      `Insufficient coin stock! Available: ${target.coinBalance.toLocaleString()} coins`
    );
  }

  const balanceBefore = target.coinBalance;
  const balanceAfter = balanceBefore - params.coinAmount;
  const updatedReseller: CoinReseller = {
    ...target,
    coinBalance: balanceAfter,
    totalSold: target.totalSold + params.coinAmount,
  };
  saveLocalResellers(
    resellers.map((r) => (r.id === target.id ? updatedReseller : r))
  );

  const tx: ResellerCoinTransaction = {
    id: `rtx-${Date.now()}`,
    txRef,
    resellerId: target.id,
    resellerName: target.name,
    resellerCode: target.resellerCode,
    txType: 'user_sale',
    coinAmount: params.coinAmount,
    cashAmount: 0,
    currency: 'BDT',
    targetUserId: params.targetUserId,
    targetUsername: params.targetUsername || params.targetUserId,
    balanceBefore,
    balanceAfter,
    note: params.note || 'Coin sold to user by reseller',
    createdAt: nowStr,
  };
  saveLocalTxs([tx, ...loadLocalTxs()]);
  return { reseller: updatedReseller, tx };
}

export async function toggleResellerStatus(
  resellerId: string,
  nextStatus: ResellerStatus
): Promise<void> {
  if (isSupabaseConfigured && supabase) {
    try {
      await supabase
        .from('coin_resellers')
        .update({ status: nextStatus, updated_at: new Date().toISOString() })
        .eq('id', resellerId);
      return;
    } catch {
      // fallback
    }
  }
  const updated = loadLocalResellers().map((r) =>
    r.id === resellerId ? { ...r, status: nextStatus } : r
  );
  saveLocalResellers(updated);
}
