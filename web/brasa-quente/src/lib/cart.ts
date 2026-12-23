export interface CartModifier {
  group_id: string;
  option_id: string;
  name_pt: string;
  name_en: string;
  price_adjustment_cents: number;
}

export interface CartItem {
  key: string;
  product_id: string;
  name_pt: string;
  name_en: string;
  base_price_cents: number;
  vat_rate_bps: number;
  station: string;
  quantity: number;
  notes: string;
  allergens: string[];
  modifiers: CartModifier[];
}

export interface Cart {
  restaurant_id: string;
  items: CartItem[];
}

const STORAGE_PREFIX = 'pos_customer_cart_v1:';

export function cartStorageKey(restaurantId: string): string {
  return `${STORAGE_PREFIX}${restaurantId}`;
}

export function emptyCart(restaurantId: string): Cart {
  return { restaurant_id: restaurantId, items: [] };
}

export function makeItemKey(productId: string, modifierIds: string[], notes: string): string {
  const mods = [...modifierIds].sort().join(',');
  return `${productId}|${mods}|${notes.trim()}`;
}

export function modifierUnitCents(item: Pick<CartItem, 'base_price_cents' | 'modifiers'>): number {
  return item.base_price_cents + item.modifiers.reduce((sum, m) => sum + m.price_adjustment_cents, 0);
}

export function cartItemTotal(item: CartItem): number {
  return modifierUnitCents(item) * item.quantity;
}

export function cartSubtotal(cart: Cart): number {
  return cart.items.reduce((sum, item) => sum + cartItemTotal(item), 0);
}

export function cartQuantity(cart: Cart): number {
  return cart.items.reduce((sum, item) => sum + item.quantity, 0);
}

export function upsertItem(cart: Cart, item: CartItem): Cart {
  const existing = cart.items.find((it) => it.key === item.key);
  if (existing) {
    return {
      ...cart,
      items: cart.items.map((it) =>
        it.key === item.key ? { ...it, quantity: it.quantity + item.quantity } : it,
      ),
    };
  }
  return { ...cart, items: [...cart.items, item] };
}

export function replaceItem(cart: Cart, oldKey: string, item: CartItem): Cart {
  const withoutOld = { ...cart, items: cart.items.filter((it) => it.key !== oldKey) };
  return upsertItem(withoutOld, item);
}

export function updateQuantity(cart: Cart, key: string, quantity: number): Cart {
  if (quantity <= 0) {
    return { ...cart, items: cart.items.filter((it) => it.key !== key) };
  }
  return {
    ...cart,
    items: cart.items.map((it) => (it.key === key ? { ...it, quantity } : it)),
  };
}

export function updateNotes(cart: Cart, key: string, notes: string): Cart {
  const item = cart.items.find((it) => it.key === key);
  if (!item) return cart;
  const trimmed = notes.slice(0, 200);
  const newKey = makeItemKey(
    item.product_id,
    item.modifiers.map((m) => m.option_id),
    trimmed,
  );
  const updated: CartItem = { ...item, key: newKey, notes: trimmed };
  const others = cart.items.filter((it) => it.key !== key);
  const collision = others.find((it) => it.key === newKey);
  if (collision) {
    return {
      ...cart,
      items: others.map((it) =>
        it.key === newKey ? { ...it, quantity: it.quantity + updated.quantity } : it,
      ),
    };
  }
  return {
    ...cart,
    items: cart.items.map((it) => (it.key === key ? updated : it)),
  };
}

export function removeItem(cart: Cart, key: string): Cart {
  return { ...cart, items: cart.items.filter((it) => it.key !== key) };
}

export function loadCart(restaurantId: string, storage: Storage | undefined = globalStorage()): Cart {
  if (!storage) return emptyCart(restaurantId);
  try {
    const raw = storage.getItem(cartStorageKey(restaurantId));
    if (!raw) return emptyCart(restaurantId);
    const parsed = JSON.parse(raw) as Partial<Cart>;
    if (!Array.isArray(parsed.items)) return emptyCart(restaurantId);
    const items = parsed.items.filter(
      (it): it is CartItem =>
        !!it &&
        typeof it.key === 'string' &&
        typeof it.product_id === 'string' &&
        typeof it.quantity === 'number' &&
        it.quantity > 0 &&
        Array.isArray(it.modifiers),
    );
    return { restaurant_id: restaurantId, items };
  } catch {
    return emptyCart(restaurantId);
  }
}

export function saveCart(cart: Cart, storage: Storage | undefined = globalStorage()): void {
  if (!storage) return;
  try {
    if (cart.items.length === 0) {
      storage.removeItem(cartStorageKey(cart.restaurant_id));
    } else {
      storage.setItem(cartStorageKey(cart.restaurant_id), JSON.stringify(cart));
    }
  } catch {
    // Storage may be unavailable in private mode; the in-memory cart still works.
  }
}

export function clearStoredCart(
  restaurantId: string,
  storage: Storage | undefined = globalStorage(),
): void {
  try {
    storage?.removeItem(cartStorageKey(restaurantId));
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
