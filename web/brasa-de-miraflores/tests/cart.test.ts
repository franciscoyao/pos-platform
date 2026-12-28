import { describe, expect, it } from 'vitest';
import {
  cartItemTotal,
  cartQuantity,
  cartStorageKey,
  cartSubtotal,
  clearStoredCart,
  emptyCart,
  loadCart,
  makeItemKey,
  modifierUnitCents,
  removeItem,
  replaceItem,
  saveCart,
  updateNotes,
  updateQuantity,
  upsertItem,
} from '../src/lib/cart';
import { MemoryStorage, makeItem, makeModifier, throwingStorage } from './helpers';

describe('cart identity and totals', () => {
  it('scopes storage keys by restaurant', () => {
    expect(cartStorageKey('r1')).toBe('pos_customer_cart_v1:r1');
    expect(emptyCart('r1')).toEqual({ restaurant_id: 'r1', items: [] });
  });

  it('builds a stable item key from sorted modifiers and trimmed notes', () => {
    const a = makeItemKey('p1', ['b', 'a'], '  Sem sal ');
    const b = makeItemKey('p1', ['a', 'b'], 'Sem sal');
    expect(a).toBe('p1|a,b|Sem sal');
    expect(a).toBe(b);
    expect(makeItemKey('p1', [], 'Sem sal')).not.toBe(a);
  });

  it('computes unit, line, subtotal and quantity totals', () => {
    const item = makeItem({
      base_price_cents: 2500,
      quantity: 3,
      modifiers: [makeModifier('o1', 150), makeModifier('o2', -50)],
    });
    expect(modifierUnitCents(item)).toBe(2600);
    expect(cartItemTotal(item)).toBe(7800);

    const cart = {
      restaurant_id: 'r1',
      items: [item, makeItem({ product_id: 'p2', base_price_cents: 500, quantity: 2 })],
    };
    expect(cartSubtotal(cart)).toBe(8800);
    expect(cartQuantity(cart)).toBe(5);
  });
});

describe('cart mutations', () => {
  it('upserts new items and merges matching keys without mutating the input', () => {
    const original = emptyCart('r1');
    const first = makeItem({ product_id: 'p1', quantity: 1 });
    const added = upsertItem(original, first);
    expect(added.items).toHaveLength(1);
    expect(original.items).toHaveLength(0);

    const merged = upsertItem(added, { ...first, quantity: 2 });
    expect(merged.items).toHaveLength(1);
    expect(merged.items[0].quantity).toBe(3);
    expect(added.items[0].quantity).toBe(1);

    const other = upsertItem(merged, makeItem({ product_id: 'p2' }));
    expect(other.items).toHaveLength(2);
  });

  it('replaces an item key and merges into an existing collision', () => {
    const a = makeItem({ product_id: 'p1', notes: '', quantity: 1 });
    const b = makeItem({ product_id: 'p2', quantity: 1 });
    const cart = { restaurant_id: 'r1', items: [a, b] };

    const replaced = replaceItem(cart, a.key, makeItem({ product_id: 'p3', quantity: 2 }));
    expect(replaced.items.map((it) => it.product_id)).toEqual(['p2', 'p3']);
    expect(replaced.items.find((it) => it.product_id === 'p3')!.quantity).toBe(2);
    expect(cart.items[0].product_id).toBe('p1');

    const collision = replaceItem(cart, a.key, makeItem({ product_id: 'p2', quantity: 4 }));
    expect(collision.items).toHaveLength(1);
    expect(collision.items[0].product_id).toBe('p2');
    expect(collision.items[0].quantity).toBe(5);
  });

  it('updates quantities and removes lines at zero or below', () => {
    const a = makeItem({ product_id: 'p1', quantity: 2 });
    const b = makeItem({ product_id: 'p2', quantity: 1 });
    const cart = { restaurant_id: 'r1', items: [a, b] };

    const updated = updateQuantity(cart, a.key, 4);
    expect(updated.items[0].quantity).toBe(4);
    expect(cart.items[0].quantity).toBe(2);

    expect(updateQuantity(cart, a.key, 0).items.map((it) => it.product_id)).toEqual(['p2']);
    expect(updateQuantity(cart, a.key, -3).items.map((it) => it.product_id)).toEqual(['p2']);
    expect(updateQuantity(cart, 'missing', 2).items).toHaveLength(2);
  });

  it('updates notes, truncates to 200 characters and recomputes the key', () => {
    const item = makeItem({ product_id: 'p1', notes: '' });
    const cart = { restaurant_id: 'r1', items: [item] };
    const updated = updateNotes(cart, item.key, '  Sem cebola  ');
    expect(updated.items[0].notes).toBe('  Sem cebola  ');
    expect(updated.items[0].key).toBe('p1||Sem cebola');

    const long = 'x'.repeat(205);
    const truncated = updateNotes(cart, item.key, long);
    expect(truncated.items[0].notes).toHaveLength(200);
    expect(truncated.items[0].key).toBe(`p1||${'x'.repeat(200)}`);

    // Unknown keys are returned unchanged by reference.
    expect(updateNotes(cart, 'unknown', 'note')).toBe(cart);
  });

  it('merges quantities when a note change collides with another line', () => {
    const plain = makeItem({ product_id: 'p1', notes: '', quantity: 1 });
    const noted = makeItem({ product_id: 'p1', notes: 'Sem cebola', quantity: 2 });
    const cart = { restaurant_id: 'r1', items: [plain, noted] };

    const updated = updateNotes(cart, plain.key, 'Sem cebola');
    expect(updated.items).toHaveLength(1);
    expect(updated.items[0].notes).toBe('Sem cebola');
    expect(updated.items[0].quantity).toBe(3);
    expect(updated.items[0].key).toBe(noted.key);
  });

  it('removes items by key', () => {
    const a = makeItem({ product_id: 'p1' });
    const b = makeItem({ product_id: 'p2' });
    const cart = { restaurant_id: 'r1', items: [a, b] };
    expect(removeItem(cart, a.key).items.map((it) => it.product_id)).toEqual(['p2']);
    expect(removeItem(cart, 'missing').items).toHaveLength(2);
  });
});

describe('cart persistence', () => {
  it('loads valid saved items and drops malformed entries', () => {
    const storage = new MemoryStorage();
    const valid = makeItem({ product_id: 'p1', quantity: 2, modifiers: [makeModifier('o1', 100)] });
    saveCart({ restaurant_id: 'r1', items: [valid] }, storage);
    expect(loadCart('r1', storage).items).toEqual([valid]);

    storage.setItem(
      cartStorageKey('r1'),
      JSON.stringify({
        restaurant_id: 'other',
        items: [
          valid,
          null,
          { key: 'missing-fields' },
          { key: 'zero', product_id: 'p2', quantity: 0, modifiers: [] },
          { key: 'bad-mods', product_id: 'p3', quantity: 1, modifiers: 'nope' },
        ],
      }),
    );
    const loaded = loadCart('r1', storage);
    expect(loaded.restaurant_id).toBe('r1');
    expect(loaded.items).toEqual([valid]);
  });

  it('returns an empty cart for missing, corrupt or unavailable storage', () => {
    const storage = new MemoryStorage();
    expect(loadCart('r1', storage)).toEqual(emptyCart('r1'));

    storage.setItem(cartStorageKey('r1'), '{broken');
    expect(loadCart('r1', storage).items).toEqual([]);

    storage.setItem(cartStorageKey('r1'), JSON.stringify({ items: 'not-an-array' }));
    expect(loadCart('r1', storage).items).toEqual([]);

    expect(loadCart('r1', undefined).items).toEqual([]);
    expect(loadCart('r1', throwingStorage).items).toEqual([]);
  });

  it('persists non-empty carts and removes empty carts', () => {
    const storage = new MemoryStorage();
    const cart = { restaurant_id: 'r1', items: [makeItem({ product_id: 'p1' })] };
    saveCart(cart, storage);
    expect(storage.getItem(cartStorageKey('r1'))).toBe(JSON.stringify(cart));

    saveCart({ restaurant_id: 'r1', items: [] }, storage);
    expect(storage.getItem(cartStorageKey('r1'))).toBeNull();

    expect(() => saveCart(cart, throwingStorage)).not.toThrow();
    expect(() => saveCart(cart, undefined)).not.toThrow();
  });

  it('clears stored carts for one restaurant only', () => {
    const storage = new MemoryStorage();
    saveCart({ restaurant_id: 'r1', items: [makeItem()] }, storage);
    saveCart({ restaurant_id: 'r2', items: [makeItem()] }, storage);

    clearStoredCart('r1', storage);
    expect(loadCart('r1', storage).items).toEqual([]);
    expect(loadCart('r2', storage).items).toHaveLength(1);
    expect(() => clearStoredCart('r1', undefined)).not.toThrow();
    expect(() => clearStoredCart('r1', throwingStorage)).not.toThrow();
  });
});
