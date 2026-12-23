import { Route, Routes } from 'react-router-dom';
import { Header } from './components/Header';
import { CartProvider } from './lib/CartContext';
import { I18nProvider, useI18n } from './lib/i18n';
import { CartPage } from './pages/CartPage';
import { CheckoutPage } from './pages/CheckoutPage';
import { HomePage } from './pages/HomePage';
import { MenuPage } from './pages/MenuPage';
import { ReservationPage } from './pages/ReservationPage';
import { ReservationStatusPage } from './pages/ReservationStatusPage';
import { QrOrderPage } from './pages/QrOrderPage';
import { QrSessionPage } from './pages/QrSessionPage';
import { RestaurantPage } from './pages/RestaurantPage';
import { TrackingPage } from './pages/TrackingPage';
import { site } from './site';

function Footer() {
  const { t } = useI18n();
  return (
    <footer className="mt-12 border-t border-line bg-navy text-white">
      <div className="mx-auto flex w-full max-w-5xl flex-wrap items-center justify-between gap-2 px-4 py-5 text-xs sm:px-6">
        <span className="font-semibold">{site.brand}</span>
        <span className="opacity-75">{t('tagline')}</span>
      </div>
    </footer>
  );
}

export function AppRoutes() {
  return (
    <div className="flex min-h-screen flex-col bg-white">
      <Header />
      <div className="flex-1">
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/restaurants/:restaurantId" element={<RestaurantPage />} />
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
