import { Link, useLocation } from 'react-router-dom';
import { cartQuantity, emptyCart, loadCart } from '../lib/cart';
import { useCartContext } from '../lib/CartContext';
import { useI18n } from '../lib/i18n';
import { site } from '../site';

export function Header() {
  const { t, lang, setLang } = useI18n();
  const location = useLocation();
  const ctx = useCartContext();
  const match = location.pathname.match(/^\/restaurants\/([^/]+)/);
  const activeRestaurantId = match ? decodeURIComponent(match[1]) : '';
  const cart =
    activeRestaurantId && ctx.restaurantId === activeRestaurantId
      ? ctx.cart
      : activeRestaurantId
        ? loadCart(activeRestaurantId)
        : emptyCart('');
  const count = cartQuantity(cart);

  return (
    <header className="sticky top-0 z-30 border-b border-line bg-white/95 backdrop-blur">
      <div className="mx-auto flex h-14 w-full max-w-5xl items-center justify-between gap-3 px-4 sm:px-6">
        <Link to="/" className="flex min-w-0 items-center gap-2.5 text-navy no-underline">
          <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-navy text-sm font-bold text-white">
            {site.brand.slice(0, 1).toUpperCase()}
          </span>
          <span className="truncate text-sm font-bold tracking-tight sm:text-base">{site.brand}</span>
        </Link>
        <div className="flex items-center gap-2">
          {activeRestaurantId ? (
            <Link
              to={`/restaurants/${encodeURIComponent(activeRestaurantId)}/cart`}
              className="relative inline-flex h-9 items-center gap-1.5 rounded-lg border border-line px-3 text-sm font-semibold text-navy no-underline hover:bg-page"
              aria-label={t('cart')}
            >
              <span aria-hidden="true">🛒</span>
              <span className="hidden sm:inline">{t('cart')}</span>
              {count > 0 ? (
                <span
                  data-testid="cart-count"
                  className="ml-0.5 inline-flex h-5 min-w-5 items-center justify-center rounded-full bg-action px-1.5 text-xs font-bold text-white"
                >
                  {count}
                </span>
              ) : null}
            </Link>
          ) : null}
          <button
            type="button"
            onClick={() => setLang(lang === 'pt' ? 'en' : 'pt')}
            className="inline-flex h-9 items-center rounded-lg border border-line px-3 text-sm font-semibold text-navy hover:bg-page"
            aria-label="Language"
          >
            {t('language')}
          </button>
        </div>
      </div>
    </header>
  );
}
