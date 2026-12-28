import { makeItemKey, type CartItem, type CartModifier } from '../src/lib/cart';

export class MemoryStorage implements Storage {
  private readonly data = new Map<string, string>();

  get length(): number {
    return this.data.size;
  }

  clear(): void {
    this.data.clear();
  }

  getItem(key: string): string | null {
    return this.data.has(key) ? this.data.get(key)! : null;
  }

  key(index: number): string | null {
    return [...this.data.keys()][index] ?? null;
  }

  removeItem(key: string): void {
    this.data.delete(key);
  }

  setItem(key: string, value: string): void {
    this.data.set(key, String(value));
  }
}

export const throwingStorage = {
  length: 0,
  clear() {
    throw new Error('storage unavailable');
  },
  getItem() {
    throw new Error('storage unavailable');
  },
  key() {
    return null;
  },
  removeItem() {
    throw new Error('storage unavailable');
  },
  setItem() {
    throw new Error('storage unavailable');
  },
} as unknown as Storage;

export function makeModifier(
  optionId: string,
  priceAdjustmentCents = 0,
  overrides: Partial<CartModifier> = {},
): CartModifier {
  return {
    group_id: 'g1',
    option_id: optionId,
    name_pt: `Opção ${optionId}`,
    name_en: `Option ${optionId}`,
    price_adjustment_cents: priceAdjustmentCents,
    ...overrides,
  };
}

export function makeItem(overrides: Partial<CartItem> = {}): CartItem {
  const productId = overrides.product_id ?? 'p1';
  const modifiers = overrides.modifiers ?? [];
  const notes = overrides.notes ?? '';
  return {
    key: makeItemKey(
      productId,
      modifiers.map((m) => m.option_id),
      notes,
    ),
    product_id: productId,
    name_pt: 'Prato',
    name_en: 'Dish',
    base_price_cents: 1000,
    vat_rate_bps: 2300,
    station: 'kitchen',
    quantity: 1,
    notes,
    allergens: [],
    modifiers,
    ...overrides,
  };
}
