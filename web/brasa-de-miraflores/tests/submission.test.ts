import { describe, expect, it } from 'vitest';
import type { Cart } from '../src/lib/cart';
import {
  cartFingerprint,
  clearScopedSubmissionId,
  clearSubmissionId,
  getScopedSubmissionId,
  getSubmissionId,
} from '../src/lib/submission';
import { MemoryStorage, makeItem, makeModifier, throwingStorage } from './helpers';

const UUID_V4 = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;

function cartWith(items: Cart['items']): Cart {
  return { restaurant_id: 'r1', items };
}

describe('cartFingerprint', () => {
  it('is stable across item order and modifier order', () => {
    const a = cartWith([
      makeItem({ product_id: 'p1', quantity: 1, modifiers: [makeModifier('m2'), makeModifier('m1')] }),
      makeItem({ product_id: 'p2', quantity: 2, notes: 'Sem sal' }),
    ]);
    const b = cartWith([
      makeItem({ product_id: 'p2', quantity: 2, notes: 'Sem sal' }),
      makeItem({ product_id: 'p1', quantity: 1, modifiers: [makeModifier('m1'), makeModifier('m2')] }),
    ]);
    expect(cartFingerprint(a)).toBe(cartFingerprint(b));
  });

  it('changes when quantity, notes or modifiers change', () => {
    const base = cartWith([makeItem({ product_id: 'p1', quantity: 1, notes: '' })]);
    const quantity = cartWith([makeItem({ product_id: 'p1', quantity: 2, notes: '' })]);
    const notes = cartWith([makeItem({ product_id: 'p1', quantity: 1, notes: 'Sem cevada' })]);
    const modifier = cartWith([
      makeItem({ product_id: 'p1', quantity: 1, modifiers: [makeModifier('m1')] }),
    ]);

    const fp = cartFingerprint(base);
    expect(cartFingerprint(quantity)).not.toBe(fp);
    expect(cartFingerprint(notes)).not.toBe(fp);
    expect(cartFingerprint(modifier)).not.toBe(fp);
  });

  it('keeps distinct note lines for the same product', () => {
    const cart = cartWith([
      makeItem({ product_id: 'p1', notes: 'Sem cebola' }),
      makeItem({ product_id: 'p1', notes: '' }),
    ]);
    const fp = cartFingerprint(cart);
    expect(JSON.parse(fp)).toHaveLength(2);
    expect(fp).toContain('Sem cebola');
  });
});

describe('submission ids', () => {
  it('reuses the same id while the fingerprint matches', () => {
    const storage = new MemoryStorage();
    const first = getSubmissionId('r1', 'fp-a', storage);
    expect(first).toMatch(UUID_V4);
    expect(getSubmissionId('r1', 'fp-a', storage)).toBe(first);

    const stored = JSON.parse(storage.getItem('pos_customer_submission_v1:r1')!);
    expect(stored).toEqual({ fingerprint: 'fp-a', submissionId: first });
  });

  it('issues a new id when the cart fingerprint changes', () => {
    const storage = new MemoryStorage();
    const first = getSubmissionId('r1', 'fp-a', storage);
    const second = getSubmissionId('r1', 'fp-b', storage);
    expect(second).not.toBe(first);
    expect(second).toMatch(UUID_V4);
    expect(getSubmissionId('r1', 'fp-b', storage)).toBe(second);
  });

  it('keeps different restaurants and QR scopes independent', () => {
    const storage = new MemoryStorage();
    const restaurant = getSubmissionId('r1', 'fp', storage);
    const otherRestaurant = getSubmissionId('r2', 'fp', storage);
    const qr = getScopedSubmissionId('session-1', 'fp', storage);

    expect(otherRestaurant).not.toBe(restaurant);
    expect(qr).not.toBe(restaurant);
    expect(getScopedSubmissionId('session-1', 'fp', storage)).toBe(qr);
    expect(storage.getItem('pos_customer_qr_submission_v1:session-1')).toContain(qr);
  });

  it('recovers from malformed stored records', () => {
    const storage = new MemoryStorage();
    storage.setItem('pos_customer_submission_v1:r1', '{broken');
    const id = getSubmissionId('r1', 'fp', storage);
    expect(id).toMatch(UUID_V4);

    storage.setItem(
      'pos_customer_submission_v1:r1',
      JSON.stringify({ fingerprint: 'fp', submissionId: 123 }),
    );
    expect(getSubmissionId('r1', 'fp', storage)).not.toBe(id);
  });

  it('still returns unique ids when storage is unavailable or throws', () => {
    const a = getSubmissionId('r1', 'fp', undefined);
    const b = getSubmissionId('r1', 'fp', undefined);
    expect(a).toMatch(UUID_V4);
    expect(b).toMatch(UUID_V4);
    expect(a).not.toBe(b);

    expect(getSubmissionId('r1', 'fp', throwingStorage)).toMatch(UUID_V4);
    expect(getScopedSubmissionId('scope', 'fp', throwingStorage)).toMatch(UUID_V4);
  });

  it('clears restaurant and scoped ids without touching the other', () => {
    const storage = new MemoryStorage();
    getSubmissionId('r1', 'fp', storage);
    getScopedSubmissionId('session-1', 'fp', storage);

    clearSubmissionId('r1', storage);
    expect(storage.getItem('pos_customer_submission_v1:r1')).toBeNull();
    expect(storage.getItem('pos_customer_qr_submission_v1:session-1')).not.toBeNull();

    clearScopedSubmissionId('session-1', storage);
    expect(storage.getItem('pos_customer_qr_submission_v1:session-1')).toBeNull();

    expect(() => clearSubmissionId('r1', throwingStorage)).not.toThrow();
    expect(() => clearScopedSubmissionId('session-1', throwingStorage)).not.toThrow();
  });
});
