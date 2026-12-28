import { useEffect, useState, type ComponentType } from 'react';
import { Link, Navigate, Route, Routes } from 'react-router-dom';
import { Header } from './components/Header';
import { LoadingBlock } from './components/ui';
import { CartProvider } from './lib/CartContext';
import { I18nProvider, useI18n } from './lib/i18n';
import { HomePage } from './pages/HomePage';
import { site } from './site';

function RouteLoading() {
  return (
    <main className="mx-auto w-full max-w-6xl px-4 py-8 sm:px-6">
      <LoadingBlock />
    </main>
  );
}

// Loads a route chunk on first render without Suspense's ~300ms fallback
// throttle, keeping direct menu/order navigation responsive.
function lazyPage(loader: () => Promise<{ default: ComponentType }>) {
  let Loaded: ComponentType | null = null;
  let pending: Promise<void> | null = null;
  let failure: unknown = null;

  function load() {
    if (!pending) {
      pending = loader().then(
        (module) => {
          Loaded = module.default;
        },
        (error) => {
          failure = error;
        },
      );
    }
    return pending;
  }

  return function LazyRoute() {
    const [, forceRender] = useState(0);
    useEffect(() => {
      if (Loaded || failure) return;
      let active = true;
      void load().then(() => {
        if (active) forceRender((n) => n + 1);
      });
      return () => {
        active = false;
      };
    }, []);
    if (failure) throw failure;
    if (!Loaded) return <RouteLoading />;
    const Component = Loaded;
    return <Component />;
  };
}

const CartPage = lazyPage(() => import('./pages/CartPage').then((m) => ({ default: m.CartPage })));
const CheckoutPage = lazyPage(() =>
  import('./pages/CheckoutPage').then((m) => ({ default: m.CheckoutPage })),
);
const MenuPage = lazyPage(() => import('./pages/MenuPage').then((m) => ({ default: m.MenuPage })));
const ReservationPage = lazyPage(() =>
  import('./pages/ReservationPage').then((m) => ({ default: m.ReservationPage })),
);
const ReservationStatusPage = lazyPage(() =>
  import('./pages/ReservationStatusPage').then((m) => ({ default: m.ReservationStatusPage })),
);
const QrOrderPage = lazyPage(() =>
  import('./pages/QrOrderPage').then((m) => ({ default: m.QrOrderPage })),
);
const QrSessionPage = lazyPage(() =>
  import('./pages/QrSessionPage').then((m) => ({ default: m.QrSessionPage })),
);
const TrackingPage = lazyPage(() =>
  import('./pages/TrackingPage').then((m) => ({ default: m.TrackingPage })),
);

function Footer() {
  const { t, lang, setLang, pick } = useI18n();
  const nav = [
    { to: '/#ementa', label: pick('Menu', 'Menu') },
    { to: '/#ementa', label: pick('Reserva de mesa', 'Table reservation') },
    { to: '/#ementa', label: pick('Encomendar Antecipadamente', 'Pre-order') },
    { to: '/#galeria', label: pick('Galeria', 'Gallery') },
    { to: '/#horarios', label: pick('Horários', 'Hours') },
    { to: '/#contactos', label: pick('Contacto', 'Contact') },
  ];
  const legal = lang === 'pt' ? site.content.legalPt : site.content.legalEn;
  return (
    <footer className="bg-gradient-to-br from-[#9F0D15] via-[#C1121F] to-[#D95D24] text-white">
      <div className="mx-auto w-full max-w-7xl px-4 py-12 sm:px-6 sm:py-16">
        <div className="grid gap-10 border-b border-[#FFE08A]/30 pb-10 md:grid-cols-[1.1fr_0.9fr] md:items-start">
          <div>
            <Link to="/" className="inline-flex items-center gap-4 text-white no-underline">
              <span className="rounded-[1.35rem] bg-white p-1.5 shadow-lg">
                <img
                  src={site.logo}
                  alt=""
                  decoding="async"
                  className="h-12 w-12 rounded-[0.95rem] object-cover sm:h-14 sm:w-14"
                />
              </span>
              <span>
                <span className="block text-3xl font-black leading-none tracking-[-0.045em] text-white sm:text-4xl">
                  {site.brand}
                </span>
                <span className="mt-2 block text-[10px] font-semibold uppercase tracking-[0.22em] text-[#FFE08A]/85">
                  {pick('Restaurante', 'Restaurant')}
                </span>
              </span>
            </Link>
            <p className="mt-5 max-w-md text-sm font-semibold leading-relaxed text-white/90">
              {pick(site.content.taglinePt, site.content.taglineEn)}
            </p>
            <p className="mt-2 max-w-sm text-sm leading-relaxed text-white/75">
              {pick(site.content.pickupPt, site.content.pickupEn)}
            </p>
          </div>

          <div className="md:justify-self-end">
            <p className="text-[11px] font-bold uppercase tracking-[0.24em] text-[#FFE08A]">
              {pick('Ligações', 'Links')}
            </p>
            <nav className="mt-4 flex max-w-md flex-wrap items-start gap-x-8 gap-y-3">
              {nav.map((item) => (
                <Link
                  key={item.label}
                  to={item.to}
                  className="text-sm font-semibold text-white no-underline transition hover:text-[#FFE08A]"
                >
                  {item.label}
                </Link>
              ))}
            </nav>
          </div>
        </div>

        <div className="flex flex-col gap-3 pt-5 text-xs text-white/80 sm:flex-row sm:flex-wrap sm:items-center sm:justify-between">
          <div className="flex flex-wrap items-center gap-x-2 gap-y-1 font-semibold text-white/85">
            {legal.map((item, index) => (
              <span key={item} className="inline-flex items-center gap-2">
                {index > 0 ? <span aria-hidden="true" className="text-white/50">·</span> : null}
                <span>{item}</span>
              </span>
            ))}
          </div>
          <button
            type="button"
            onClick={() => setLang(lang === 'pt' ? 'en' : 'pt')}
            className="inline-flex items-center gap-1.5 self-start rounded-full border border-white/30 bg-white/10 px-3 py-1.5 text-[11px] font-bold text-white transition hover:bg-white/20 sm:self-auto"
            aria-label={pick('Selecionar linguagem', 'Select language')}
          >
            {pick('Idioma', 'Language')}: {lang.toUpperCase()} ↔ {t('language')}
          </button>
        </div>

        <p className="mt-4 text-[11px] leading-relaxed text-white/70">
          {pick(site.content.keywordsPt, site.content.keywordsEn)}
        </p>

        <div className="mt-5 flex flex-col gap-2 border-t border-[#FFE08A]/30 pt-5 text-xs text-white/75 sm:flex-row sm:items-center sm:justify-between">
          <span>© {new Date().getFullYear()} {site.brand}</span>
          <button
            type="button"
            onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })}
            className="inline-flex items-center gap-1.5 self-start border-0 bg-transparent p-0 text-xs font-semibold text-white/85 transition hover:text-[#FFE08A] sm:self-auto"
          >
            {pick('Voltar ao topo', 'Back to top')} ↑
          </button>
        </div>
      </div>
    </footer>
  );
}

export function AppRoutes() {
  return (
    <div className="flex min-h-screen flex-col bg-[#FFF7EA]">
      <Header />
      <div className="flex-1">
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/restaurants/:restaurantId" element={<Navigate to="/" replace />} />
          <Route path="/restaurants/:restaurantId/menu" element={<MenuPage />} />
          <Route path="/restaurants/:restaurantId/cart" element={<CartPage />} />
          <Route path="/restaurants/:restaurantId/checkout" element={<CheckoutPage />} />
          <Route path="/restaurants/:restaurantId/reserve" element={<ReservationPage />} />
          <Route path="/reservation/:token" element={<ReservationStatusPage />} />
          <Route path="/qr/session/:sessionId" element={<QrSessionPage />} />
          <Route path="/qr/:restaurantId" element={<QrOrderPage />} />
          <Route path="/order/:reference" element={<TrackingPage />} />
          <Route path="*" element={<HomePage />} />
        </Routes>
      </div>
      <Footer />
    </div>
  );
}

export default function App() {
  return (
    <I18nProvider>
      <CartProvider>
        <AppRoutes />
      </CartProvider>
    </I18nProvider>
  );
}
