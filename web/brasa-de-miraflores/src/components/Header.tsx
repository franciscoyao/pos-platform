import { Link, useLocation } from 'react-router-dom';
import { cartQuantity, emptyCart, loadCart } from '../lib/cart';
import { useCartContext } from '../lib/CartContext';
import { useI18n } from '../lib/i18n';
import { site } from '../site';

export function Header() {
  const { t, lang, setLang, pick } = useI18n();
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

  const navItems = [
    { to: '/', label: pick('Início', 'Home') },
    { to: '/#ementa', label: pick('Ementa', 'Menu') },
    { to: '/#galeria', label: pick('Galeria', 'Gallery') },
    { to: '/#horarios', label: pick('Horários', 'Hours') },
    { to: '/#contactos', label: pick('Contactos', 'Contact') },
  ];

  return (
    <header className="sticky top-0 z-30 border-b border-[#EAD9C2] bg-[#FFF7EA]/92 backdrop-blur-md">
      <div className="mx-auto w-full max-w-7xl px-4 sm:px-6">
        <div className="flex h-16 items-center justify-between gap-3 md:h-20">
          <Link to="/" className="flex min-w-0 items-center gap-3 text-[#12100E] no-underline">
            <img
              src={site.logo}
              alt={site.brand}
              decoding="async"
              className="h-10 w-10 shrink-0 rounded-xl object-cover shadow-[0_10px_24px_-14px_rgba(0,0,0,0.7)] ring-1 ring-black/10 sm:h-11 sm:w-11"
            />
            <span className="min-w-0">
              <span className="block truncate text-lg font-black leading-none tracking-[-0.04em] sm:text-xl">
                {site.brand}
              </span>
              <span className="mt-1 hidden text-[10px] font-semibold uppercase tracking-[0.22em] text-[#C1121F] sm:block">
                {pick('Restaurante', 'Restaurant')}
              </span>
            </span>
          </Link>

          <nav className="hidden items-center gap-7 md:flex">
            {navItems.map((item) => (
              <Link
                key={item.to}
                to={item.to}
                className="text-sm font-semibold text-[#12100E] no-underline transition hover:text-[#C1121F]"
              >
                {item.label}
              </Link>
            ))}
          </nav>

          <div className="flex items-center gap-2">
            {activeRestaurantId ? (
              <Link
                to={`/restaurants/${encodeURIComponent(activeRestaurantId)}/cart`}
                className="relative inline-flex h-10 items-center gap-1.5 rounded-full bg-[#C1121F] px-3.5 text-sm font-semibold text-white no-underline transition hover:bg-[#8F0E18]"
                aria-label={t('cart')}
              >
                <svg viewBox="0 0 24 24" fill="none" className="h-4 w-4" aria-hidden="true">
                  <path
                    d="M5.5 8.5h13l-1 11h-11l-1-11ZM9 8.5V7a3 3 0 0 1 6 0v1.5"
                    stroke="currentColor"
                    strokeWidth="1.7"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  />
                </svg>
                <span className="hidden sm:inline">{t('cart')}</span>
                {count > 0 ? (
                  <span
                    data-testid="cart-count"
                    className="ml-0.5 inline-flex h-5 min-w-5 items-center justify-center rounded-full bg-[#FFD166] px-1.5 text-xs font-bold text-[#2B120D]"
                  >
                    {count}
                  </span>
                ) : null}
              </Link>
            ) : null}
            <button
              type="button"
              onClick={() => setLang(lang === 'pt' ? 'en' : 'pt')}
              className="inline-flex h-10 items-center rounded-full border border-[#E4C9A8] bg-white/70 px-3.5 text-sm font-semibold text-[#12100E] transition hover:border-[#C1121F] hover:bg-white hover:text-[#C1121F]"
              aria-label="Language"
            >
              {t('language')}
            </button>
          </div>
        </div>

        <nav className="no-scrollbar flex h-10 items-center gap-5 overflow-x-auto md:hidden">
          {navItems.map((item) => (
            <Link
              key={item.to}
              to={item.to}
              className="inline-flex h-10 shrink-0 items-center text-xs font-bold uppercase tracking-[0.12em] text-[#6B5140] no-underline transition hover:text-[#C1121F]"
            >
              {item.label}
            </Link>
          ))}
        </nav>
      </div>
    </header>
  );
}
