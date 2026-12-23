import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import {
  emptyCart,
  loadCart,
  removeItem as removeCartItem,
  replaceItem as replaceCartItem,
  saveCart,
  updateNotes as updateCartNotes,
  updateQuantity as updateCartQuantity,
  upsertItem,
  type Cart,
  type CartItem,
} from './cart';

interface CartState {
  restaurantId: string;
  cart: Cart;
}

interface CartContextValue {
  restaurantId: string;
  cart: Cart;
  ensureRestaurant: (restaurantId: string) => void;
  addItem: (item: CartItem) => void;
  updateQuantity: (key: string, quantity: number) => void;
  updateNotes: (key: string, notes: string) => void;
  replaceItem: (oldKey: string, item: CartItem) => void;
  removeItem: (key: string) => void;
  clear: () => void;
}

const CartContext = createContext<CartContextValue | null>(null);

export function CartProvider({ children }: { children: ReactNode }) {
  const [state, setState] = useState<CartState>(() => ({
    restaurantId: '',
    cart: emptyCart(''),
  }));

  const ensureRestaurant = useCallback((restaurantId: string) => {
    setState((prev) =>
      prev.restaurantId === restaurantId
        ? prev
        : { restaurantId, cart: loadCart(restaurantId) },
    );
  }, []);

  const mutate = useCallback((fn: (cart: Cart) => Cart) => {
    setState((prev) => {
      if (!prev.restaurantId) return prev;
      const next = fn(prev.cart);
      saveCart(next);
      return { ...prev, cart: next };
    });
  }, []);

  const value = useMemo<CartContextValue>(
    () => ({
      restaurantId: state.restaurantId,
      cart: state.cart,
      ensureRestaurant,
      addItem: (item) => mutate((cart) => upsertItem(cart, item)),
      updateQuantity: (key, quantity) => mutate((cart) => updateCartQuantity(cart, key, quantity)),
      updateNotes: (key, notes) => mutate((cart) => updateCartNotes(cart, key, notes)),
      replaceItem: (oldKey, item) => mutate((cart) => replaceCartItem(cart, oldKey, item)),
      removeItem: (key) => mutate((cart) => removeCartItem(cart, key)),
      clear: () => mutate((cart) => ({ restaurant_id: cart.restaurant_id, items: [] })),
    }),
    [state, ensureRestaurant, mutate],
  );

  return <CartContext.Provider value={value}>{children}</CartContext.Provider>;
}

export function useCartContext(): CartContextValue {
  const ctx = useContext(CartContext);
  if (!ctx) throw new Error('useCart must be used inside CartProvider');
  return ctx;
}

export function useCartFor(restaurantId: string): CartContextValue {
  const ctx = useCartContext();
  useEffect(() => {
    if (restaurantId) ctx.ensureRestaurant(restaurantId);
  }, [restaurantId, ctx.ensureRestaurant]);
  if (!restaurantId || ctx.restaurantId !== restaurantId) {
    const cart = restaurantId ? loadCart(restaurantId) : emptyCart('');
    return { ...ctx, cart };
  }
  return ctx;
}
