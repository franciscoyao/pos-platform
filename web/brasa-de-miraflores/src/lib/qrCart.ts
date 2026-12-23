import {
  emptyCart,
  removeItem,
  updateQuantity,
  upsertItem,
  type Cart,
  type CartItem,
} from './cart';

const KEY_PREFIX = 'pos_customer_qr_cart_v1:';

function storage(): Storage | undefined {
  try {
    return typeof window !== 'undefined' ? window.localStorage : undefined;
  } catch {
    return undefined;
  }
}

export function loadQRCart(sessionId: string): Cart {
  const store = storage();
  if (!store || !sessionId) return emptyCart('');
  try {
    const raw = store.getItem(`${KEY_PREFIX}${sessionId}`);
    if (!raw) return emptyCart('');
    const parsed = JSON.parse(raw) as Partial<Cart>;
    if (!Array.isArray(parsed.items)) return emptyCart('');
    const items = parsed.items.filter(
      (it): it is CartItem =>
        !!it &&
        typeof it.key === 'string' &&
        typeof it.product_id === 'string' &&
        typeof it.quantity === 'number' &&
        it.quantity > 0 &&
        Array.isArray(it.modifiers),
    );
    return { restaurant_id: '', items };
  } catch {
    return emptyCart('');
  }
}

export function saveQRCart(sessionId: string, cart: Cart): void {
  const store = storage();
  if (!store || !sessionId) return;
  try {
    if (cart.items.length === 0) {
      store.removeItem(`${KEY_PREFIX}${sessionId}`);
    } else {
      store.setItem(`${KEY_PREFIX}${sessionId}`, JSON.stringify(cart));
    }
  } catch {
    // storage may be unavailable; in-memory cart still works
  }
}

export function clearQRCart(sessionId: string): void {
  try {
    storage()?.removeItem(`${KEY_PREFIX}${sessionId}`);
  } catch {
    // ignore
  }
}

export { removeItem as removeQRItem, updateQuantity as updateQRQuantity, upsertItem as upsertQRItem };

export function loadQRGuestName(sessionId: string): string {
  try {
    return storage()?.getItem(`pos_customer_qr_guest_v1:${sessionId}`) ?? '';
  } catch {
    return '';
  }
}

export function saveQRGuestName(sessionId: string, name: string): void {
  try {
    if (name.trim()) storage()?.setItem(`pos_customer_qr_guest_v1:${sessionId}`, name.trim());
    else storage()?.removeItem(`pos_customer_qr_guest_v1:${sessionId}`);
  } catch {
    // ignore
  }
}
