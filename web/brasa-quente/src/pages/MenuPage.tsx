import { useCallback, useEffect, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { MenuCatalog } from '../components/MenuCatalog';
import { ProductModal } from '../components/ProductModal';
import { ErrorBlock, LoadingBlock, OpenBadge } from '../components/ui';
import { ApiError, getPublicMenu, getPublicRestaurant } from '../lib/api';
import { cartQuantity, cartSubtotal } from '../lib/cart';
import { useCartFor } from '../lib/CartContext';
import { formatMoney } from '../lib/format';
import {
  activeServicePause,
  openStatusFor,
  servicePauseReason,
  takeawayStatusFor,
  useNow,
} from '../lib/hours';
import { useI18n } from '../lib/i18n';
import type { PublicMenu, PublicProduct, PublicRestaurant } from '../types';

type MenuType = 'takeaway' | 'dine_in';

export function MenuPage() {
  const { restaurantId = '' } = useParams();
  const [searchParams] = useSearchParams();
  const menuType: MenuType = searchParams.get('type') === 'dine_in' ? 'dine_in' : 'takeaway';
  const { t, lang, pick } = useI18n();
  const cart = useCartFor(restaurantId);
  const now = useNow();

  const [restaurant, setRestaurant] = useState<PublicRestaurant | null>(null);
  const [menu, setMenu] = useState<PublicMenu | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [categoryId, setCategoryId] = useState('all');
  const [activeProduct, setActiveProduct] = useState<PublicProduct | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const [rest, menuData] = await Promise.all([
        getPublicRestaurant(restaurantId),
        getPublicMenu(restaurantId, menuType),
      ]);
      setRestaurant(rest);
      setMenu(menuData);
    } catch (err) {
      setError(
        err instanceof ApiError && err.status === 0
          ? t('networkError')
          : err instanceof ApiError && err.status !== 404
            ? err.message
            : t('loadError'),
      );
    } finally {
      setLoading(false);
    }
  }, [restaurantId, menuType, t]);

  useEffect(() => {
    setCategoryId('all');
    setSearch('');
    setActiveProduct(null);
    void load();
  }, [load]);

  if (loading) {
    return (
      <main className="mx-auto w-full max-w-6xl px-4 py-8 sm:px-6">
        <LoadingBlock />
      </main>
    );
  }

  if (error || !restaurant || !menu) {
    return (
      <main className="mx-auto w-full max-w-4xl px-4 py-8 sm:px-6">
        <ErrorBlock message={error || t('loadError')} onRetry={() => void load()} />
        <Link
          to="/"
          className="mt-4 inline-block text-sm font-semibold text-[#8A5A20] no-underline hover:text-[#C1121F]"
        >
          ← {t('back')}
        </Link>
      </main>
    );
  }

  const pause = activeServicePause(
    restaurant,
    menuType === 'takeaway' ? 'takeaway' : 'dine_in',
    now,
  );
  const canOrder = menuType === 'takeaway' && !!restaurant.takeaway_enabled && !pause;
  const count = cartQuantity(cart.cart);
  const subtotal = cartSubtotal(cart.cart);
  const currency = restaurant.currency ?? 'EUR';
  const status = menuType === 'takeaway'
    ? takeawayStatusFor(restaurant, now)
    : openStatusFor(restaurant, now);

  const menuUnavailable = menu.menu_available === false || menu.active === false;
  const menuBase = `/restaurants/${encodeURIComponent(restaurant.id)}/menu`;
  const noMenuTitle = menuType === 'dine_in' ? t('qrMenuUnavailable') : t('noMenu');
  const unavailableNotice = t('menuScheduleUnavailable');
  const menuEmpty = (menu.products ?? []).length === 0;
  const readOnlyLabel =
    menuType === 'dine_in'
      ? pick('Encomende na mesa', 'Order at table')
      : pick('Indisponível', 'Unavailable');

  return (
    <main
      className={`mx-auto w-full max-w-6xl px-4 py-6 sm:px-6 sm:py-8 ${
        count > 0 && canOrder ? 'pb-28' : ''
      }`}
    >
      <Link
        to="/"
        className="inline-flex items-center gap-1.5 text-sm font-semibold text-[#8A5A20] no-underline transition hover:text-[#C1121F]"
      >
        <span aria-hidden="true">←</span>
        {restaurant.name}
      </Link>

      <div className="mt-4 flex flex-wrap items-end justify-between gap-4">
        <div className="min-w-0">
          <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#B45309]">
            {menuType === 'dine_in' ? t('dineIn') : t('takeaway')}
          </p>
          <h1 className="mt-1 font-display text-3xl leading-tight text-[#1B1714] sm:text-4xl">
            {menuType === 'dine_in' ? pick('Menu de sala', 'Dine-in menu') : pick('Menu takeaway', 'Takeaway menu')}
          </h1>
          <p className="mt-1.5 max-w-xl text-sm leading-relaxed text-[#6B5B4B]">
            {menuType === 'dine_in'
              ? pick('Consulte os pratos disponíveis para sala.', 'Browse the dishes available for dine-in.')
              : pick(
                  'Escolha os seus pratos e adicione ao carrinho.',
                  'Choose your dishes and add them to the cart.',
                )}
          </p>
        </div>
        <div className="flex items-center gap-2">
          <OpenBadge status={status} />
        </div>
      </div>

      <div className="mt-5 inline-flex rounded-full border border-[#E9DFD1] bg-[#FFFDF9] p-1">
        <Link
          to={`${menuBase}?type=takeaway`}
          aria-current={menuType === 'takeaway' ? 'page' : undefined}
          className={`inline-flex min-h-10 items-center rounded-full px-4 text-sm font-semibold no-underline transition ${
            menuType === 'takeaway'
              ? 'bg-[#C1121F] text-white'
              : 'text-[#6B5B4B] hover:bg-[#FFF1D6] hover:text-[#C1121F]'
          }`}
        >
          {t('takeaway')}
        </Link>
        <Link
          to={`${menuBase}?type=dine_in`}
          aria-current={menuType === 'dine_in' ? 'page' : undefined}
          className={`inline-flex min-h-10 items-center rounded-full px-4 text-sm font-semibold no-underline transition ${
            menuType === 'dine_in'
              ? 'bg-[#C1121F] text-white'
              : 'text-[#6B5B4B] hover:bg-[#FFF1D6] hover:text-[#C1121F]'
          }`}
        >
          {t('dineIn')}
        </Link>
      </div>

      <div className="space-y-0">
        {menuType === 'dine_in' ? (
          <p className="mt-4 rounded-xl border border-[#E9DFD1] bg-[#F8F0E3] px-4 py-3 text-sm leading-relaxed text-[#8A5A20]">
            {t('dineInOrderNote')}
          </p>
        ) : null}
        {menuType === 'takeaway' && !restaurant.takeaway_enabled ? (
          <p className="mt-4 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm text-[#8A5A20]">
            {t('takeawayUnavailable')}
          </p>
        ) : null}
        {pause ? (
          <p className="mt-4 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm text-[#8A5A20]">
            {menuType === 'takeaway' ? t('takeawayPausedNotice') : t('dineInPausedNotice')}
            {servicePauseReason(pause, lang) ? ` ${servicePauseReason(pause, lang)}` : ''}
          </p>
        ) : null}
        {canOrder && status === 'closed' ? (
          <p className="mt-4 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm text-[#8A5A20]">
            {t('closedNotice')}
          </p>
        ) : null}
        {menuUnavailable ? (
          <p className="mt-4 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm text-[#8A5A20]">
            {unavailableNotice}
          </p>
        ) : null}
      </div>

      <div className="mt-6">
        <MenuCatalog
          menu={menu}
          currency={currency}
          search={search}
          onSearchChange={setSearch}
          categoryId={categoryId}
          onCategoryChange={setCategoryId}
          canOrder={canOrder}
          onSelectProduct={setActiveProduct}
          searchId="menu-search"
          emptyTitle={menuEmpty ? noMenuTitle : t('noProducts')}
          emptyDescription={
            menuEmpty
              ? menuUnavailable
                ? unavailableNotice
                : t('noMenuHint')
              : pick(
                  'Tente pesquisar por outro nome ou escolha outra categoria.',
                  'Try another search term or choose a different category.',
                )
          }
        />
      </div>

      {count > 0 && canOrder ? (
        <div className="fixed inset-x-0 bottom-0 z-30 border-t border-[#E9DFD1] bg-[#FFFDF9]/95 p-3 backdrop-blur">
          <div className="mx-auto flex max-w-6xl items-center justify-between gap-3 px-1 sm:px-6">
            <div className="text-sm">
              <p className="font-semibold text-[#1B1714]">
                {count} {t('items')}
              </p>
              <p className="text-[#8A5A20]">{formatMoney(subtotal, currency, lang)}</p>
            </div>
            <Link
              to={`/restaurants/${encodeURIComponent(restaurant.id)}/cart`}
              className="inline-flex min-h-11 flex-1 items-center justify-center rounded-full bg-[#C1121F] px-4 text-sm font-semibold text-white no-underline transition hover:bg-[#8F0E18] sm:flex-none sm:px-7"
            >
              {t('viewCart')}
            </Link>
          </div>
        </div>
      ) : null}

      {activeProduct ? (
        <ProductModal
          product={activeProduct}
          currency={currency}
          orderable={canOrder}
          readOnlyLabel={readOnlyLabel}
          readOnlyNote={
            menuType === 'dine_in'
              ? t('dineInOrderNote')
              : pause
                ? `${t('takeawayPausedNotice')}${
                    servicePauseReason(pause, lang) ? ` ${servicePauseReason(pause, lang)}` : ''
                  }`
                : t('takeawayUnavailable')
          }
          onClose={() => setActiveProduct(null)}
          onConfirm={(item) => {
            cart.addItem(item);
            setActiveProduct(null);
          }}
        />
      ) : null}
    </main>
  );
}
