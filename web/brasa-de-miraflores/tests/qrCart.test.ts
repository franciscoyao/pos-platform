import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  clearQRCart,
  loadQRCart,
  loadQRGuestName,
  removeQRItem,
  saveQRCart,
  saveQRGuestName,
  updateQRQuantity,
  upsertQRItem,
} from '../src/lib/qrCart';
import { MemoryStorage, makeItem } from './helpers';

let storage: MemoryStorage;

beforeEach(() => {
  storage = new MemoryStorage();
  vi.stubGlobal('window', { localStorage: storage });
});

afterEach(() => {
  vi.unstubAllGlobals();
});

describe('QR cart persistence', () => {
  it('saves, loads and clears a cart per session', () => {
    const a = makeItem({ product_id: 'p1', quantity: 2 });
    saveQRCart('session-1', { restaurant_id: '', items: [a] });
    saveQRCart('session-2', { restaurant_id: '', items: [makeItem({ product_id: 'p2' })] });

    expect(loadQRCart('session-1')).toEqual({ restaurant_id: '', items: [a] });
    expect(loadQRCart('session-1').items[0].quantity).toBe(2);

    clearQRCart('session-1');
    expect(loadQRCart('session-1').items).toEqual([]);
    expect(loadQRCart('session-2').items).toHaveLength(1);
  });

  it('removes storage for empty carts', () => {
    saveQRCart('session-1', { restaurant_id: '', items: [makeItem()] });
    saveQRCart('session-1', { restaurant_id: '', items: [] });
    expect(storage.getItem('pos_customer_qr_cart_v1:session-1')).toBeNull();
  });

  it('returns empty carts for missing, invalid or absent sessions', () => {
    expect(loadQRCart('')).toEqual({ restaurant_id: '', items: [] });
    expect(loadQRCart('missing').items).toEqual([]);

    storage.setItem('pos_customer_qr_cart_v1:bad', '{broken');
    expect(loadQRCart('bad').items).toEqual([]);

    storage.setItem('pos_customer_qr_cart_v1:shape', JSON.stringify({ items: 'nope' }));
    expect(loadQRCart('shape').items).toEqual([]);

    storage.setItem(
      'pos_customer_qr_cart_v1:filtered',
      JSON.stringify({
        items: [
          makeItem({ product_id: 'ok' }),
          { key: 'zero', product_id: 'p', quantity: 0, modifiers: [] },
          null,
        ],
      }),
    );
    expect(loadQRCart('filtered').items.map((i) => i.product_id)).toEqual(['ok']);
  });

  it('re-exports cart line operations', () => {
    const a = makeItem({ product_id: 'p1', quantity: 1 });
    const cart = upsertQRItem({ restaurant_id: '', items: [] }, a);
    expect(cart.items).toHaveLength(1);
    expect(updateQRQuantity(cart, a.key, 3).items[0].quantity).toBe(3);
    expect(removeQRItem(cart, a.key).items).toEqual([]);
  });

  it('does nothing without a session id', () => {
    const cart = { restaurant_id: '', items: [makeItem()] };
    saveQRCart('', cart);
    expect(storage.length).toBe(0);
    expect(loadQRCart('').items).toEqual([]);
  });
});

describe('QR guest name', () => {
  it('trims and persists the name, removing it when blank', () => {
    expect(loadQRGuestName('session-1')).toBe('');
    saveQRGuestName('session-1', '  Ana  ');
    expect(loadQRGuestName('session-1')).toBe('Ana');
    saveQRGuestName('session-1', '   ');
    expect(loadQRGuestName('session-1')).toBe('');
  });

  it('tolerates unavailable window storage', () => {
    vi.stubGlobal('window', undefined);
    expect(loadQRCart('session-1').items).toEqual([]);
    expect(() => saveQRCart('session-1', { restaurant_id: '', items: [] })).not.toThrow();
    expect(() => clearQRCart('session-1')).not.toThrow();
    expect(loadQRGuestName('session-1')).toBe('');
    expect(() => saveQRGuestName('session-1', 'Ana')).not.toThrow();
  });
});
