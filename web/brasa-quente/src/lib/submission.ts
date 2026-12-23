import type { Cart } from './cart';

interface StoredSubmission {
  fingerprint: string;
  submissionId: string;
}

const KEY_PREFIX = 'pos_customer_submission_v1:';
const SCOPED_KEY_PREFIX = 'pos_customer_qr_submission_v1:';

export function cartFingerprint(cart: Cart): string {
  return JSON.stringify(
    cart.items
      .map((it) => ({
        product_id: it.product_id,
        quantity: it.quantity,
        notes: it.notes,
        modifiers: it.modifiers.map((m) => m.option_id).sort(),
      }))
      .sort((a, b) => `${a.product_id}|${a.modifiers.join(',')}|${a.notes}`.localeCompare(`${b.product_id}|${b.modifiers.join(',')}|${b.notes}`)),
  );
}

function newId(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') {
    return crypto.randomUUID();
  }
  const bytes = new Uint8Array(16);
  if (typeof crypto !== 'undefined' && typeof crypto.getRandomValues === 'function') {
    crypto.getRandomValues(bytes);
  } else {
    for (let i = 0; i < bytes.length; i += 1) bytes[i] = Math.floor(Math.random() * 256);
  }
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  const hex = [...bytes].map((b) => b.toString(16).padStart(2, '0')).join('');
  return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`;
}

export function getSubmissionId(
  restaurantId: string,
  fingerprint: string,
  storage: Storage | undefined = globalStorage(),
): string {
  return getStoredSubmissionId(`${KEY_PREFIX}${restaurantId}`, fingerprint, storage);
}

export function getScopedSubmissionId(
  scope: string,
  fingerprint: string,
  storage: Storage | undefined = globalStorage(),
): string {
  return getStoredSubmissionId(`${SCOPED_KEY_PREFIX}${scope}`, fingerprint, storage);
}

function getStoredSubmissionId(
  key: string,
  fingerprint: string,
  storage: Storage | undefined,
): string {
  try {
    const raw = storage?.getItem(key);
    if (raw) {
      const parsed = JSON.parse(raw) as Partial<StoredSubmission>;
      if (parsed.fingerprint === fingerprint && typeof parsed.submissionId === 'string') {
        return parsed.submissionId;
      }
    }
  } catch {
    // fall through and create a new id
  }
  const record: StoredSubmission = { fingerprint, submissionId: newId() };
  try {
    storage?.setItem(key, JSON.stringify(record));
  } catch {
    // ignore storage failures
  }
  return record.submissionId;
}

export function clearSubmissionId(
  restaurantId: string,
  storage: Storage | undefined = globalStorage(),
): void {
  try {
    storage?.removeItem(`${KEY_PREFIX}${restaurantId}`);
  } catch {
    // ignore
  }
}

export function clearScopedSubmissionId(
  scope: string,
  storage: Storage | undefined = globalStorage(),
): void {
  try {
    storage?.removeItem(`${SCOPED_KEY_PREFIX}${scope}`);
  } catch {
    // ignore
  }
}

function globalStorage(): Storage | undefined {
  try {
    return typeof window !== 'undefined' ? window.localStorage : undefined;
  } catch {
    return undefined;
  }
}
