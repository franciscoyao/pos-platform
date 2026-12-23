import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { ProductModal } from '../components/ProductModal';
import { ProductPhoto } from '../components/ProductPhoto';
import { EmptyState, ErrorBlock, LoadingBlock, OpenBadge } from '../components/ui';
import { ApiError, getPublicMenu, getPublicRestaurant } from '../lib/api';
import { cartQuantity, cartSubtotal } from '../lib/cart';
import { useCartFor } from '../lib/CartContext';
import { formatMoney } from '../lib/format';
import { activeServicePause, openStatusFor, servicePauseReason, takeawayStatusFor, useNow } from '../lib/hours';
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
    void load();
  }, [load]);

  const categories = useMemo(() => {
    const list = [...(menu?.categories ?? [])].sort((a, b) => a.sort_order - b.sort_order);
    return list;
  }, [menu]);

  const products = useMemo(() => {
    const query = search.trim().toLowerCase();
    return [...(menu?.products ?? [])]
      .filter((product) => categoryId === 'all' || product.category_id === categoryId)
      .filter((product) => {
        if (!query) return true;
        return [product.name_pt, product.name_en, product.description_pt, product.description_en]
          .join(' ')
          .toLowerCase()
          .includes(query);
      })
      .sort((a, b) => a.sort_order - b.sort_order);
  }, [menu, categoryId, search]);

  const pause = restaurant
    ? activeServicePause(restaurant, menuType === 'takeaway' ? 'takeaway' : 'dine_in', now)
    : null;
  const canOrder = menuType === 'takeaway' && !!restaurant?.takeaway_enabled && !pause;
  const count = cartQuantity(cart.cart);
  const subtotal = cartSubtotal(cart.cart);
  const currency = restaurant?.currency ?? 'EUR';
  const status = restaurant
    ? menuType === 'takeaway'
      ? takeawayStatusFor(restaurant, now)
      : openStatusFor(restaurant, now)
    : 'closed';

  if (loading) {
    return (
      <main className="mx-auto w-full max-w-5xl px-4 py-8 sm:px-6">
        <LoadingBlock />
      </main>
    );
  }

  if (error || !restaurant || !menu) {
    return (
      <main className="mx-auto w-full max-w-5xl px-4 py-8 sm:px-6">
        <ErrorBlock message={error || t('loadError')} onRetry={() => void load()} />
        <Link
          to={`/restaurants/${encodeURIComponent(restaurantId)}`}
          className="mt-4 inline-block text-sm font-semibold text-action no-underline"
        >
          ← {t('back')}
        </Link>
      </main>
    );
  }

  const menuStatus = menu.status ?? 'published';
  const menuUnpublished = menuStatus === 'draft' || menuStatus === 'archived';
  const menuUnavailable = menu.menu_available === false || menu.active === false || menuUnpublished;
  const menuBase = `/restaurants/${encodeURIComponent(restaurant.id)}/menu`;
  const noMenuTitle = menuType === 'dine_in' ? t('qrMenuUnavailable') : t('noMenu');
  const unavailableNotice =
    menuStatus === 'draft'
      ? t('menuDraftNotice')
      : menuStatus === 'archived'
        ? t('menuArchivedNotice')
        : t('menuScheduleUnavailable');

  return (
    <main className={`mx-auto w-full max-w-5xl px-4 py-6 sm:px-6 sm:py-8 ${count > 0 && canOrder ? 'pb-28' : ''}`}>
      <Link
        to={`/restaurants/${encodeURIComponent(restaurant.id)}`}
        className="text-sm font-semibold text-action no-underline"
      >
        ← {restaurant.name}
      </Link>

      <div className="mt-3 flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-navy sm:text-3xl">
            {menuType === 'dine_in' ? pick('Menu de sala', 'Dine-in menu') : pick('Menu takeaway', 'Takeaway menu')}
          </h1>
          <p className="mt-1 text-sm text-muted">
            {menuType === 'dine_in'
              ? pick('Consulte os pratos disponíveis para sala.', 'Browse the dishes available for dine-in.')
              : pick(
                  'Escolha os seus pratos e adicione ao carrinho.',
                  'Choose your dishes and add them to the cart.',
                )}
          </p>
        </div>
        <OpenBadge status={status} />
      </div>

      <div className="mt-4 flex flex-wrap gap-2">
        <Link
          to={`${menuBase}?type=takeaway`}
          aria-current={menuType === 'takeaway' ? 'page' : undefined}
          className={`inline-flex min-h-10 items-center rounded-xl px-4 text-sm font-semibold no-underline ${
            menuType === 'takeaway'
              ? 'bg-navy text-white'
              : 'border border-line bg-white text-navy hover:bg-page'
          }`}
        >
          {t('takeaway')}
        </Link>
        <Link
          to={`${menuBase}?type=dine_in`}
          aria-current={menuType === 'dine_in' ? 'page' : undefined}
          className={`inline-flex min-h-10 items-center rounded-xl px-4 text-sm font-semibold no-underline ${
            menuType === 'dine_in'
              ? 'bg-navy text-white'
              : 'border border-line bg-white text-navy hover:bg-page'
          }`}
        >
          {t('dineIn')}
        </Link>
      </div>

      {menuType === 'dine_in' ? (
        <p className="mt-4 rounded-xl border border-line bg-page px-4 py-3 text-sm text-muted">
          {t('dineInOrderNote')}
        </p>
      ) : null}
      {menuType === 'takeaway' && !restaurant.takeaway_enabled ? (
        <p className="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {t('takeawayUnavailable')}
        </p>
      ) : null}
      {pause ? (
        <p className="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {menuType === 'takeaway' ? t('takeawayPausedNotice') : t('dineInPausedNotice')}
          {servicePauseReason(pause, lang) ? ` ${servicePauseReason(pause, lang)}` : ''}
        </p>
      ) : null}
      {canOrder && status === 'closed' ? (
        <p className="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {t('closedNotice')}
        </p>
      ) : null}
      {menuUnavailable ? (
        <p className="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {unavailableNotice}
        </p>
      ) : null}

      <div className="mt-5">
        <label htmlFor="menu-search" className="sr-only">
          {t('searchPlaceholder')}
        </label>
        <input
          id="menu-search"
          type="search"
          value={search}
          onChange={(event) => setSearch(event.target.value)}
          placeholder={t('searchPlaceholder')}
          className="min-h-11 w-full rounded-xl border border-line bg-white px-4 text-sm text-navy placeholder:text-muted-light"
        />
      </div>

      {categories.length > 0 ? (
        <div className="mt-3 flex flex-wrap gap-2">
          <button
            type="button"
            onClick={() => setCategoryId('all')}
            className={`min-h-9 rounded-full px-3.5 text-sm font-semibold ${
              categoryId === 'all'
                ? 'bg-navy text-white'
                : 'border border-line bg-white text-navy hover:bg-page'
            }`}
          >
            {t('all')}
          </button>
          {categories.map((category) => (
            <button
              key={category.id}
              type="button"
              onClick={() => setCategoryId(category.id)}
              className={`min-h-9 rounded-full px-3.5 text-sm font-semibold ${
                categoryId === category.id
                  ? 'bg-navy text-white'
                  : 'border border-line bg-white text-navy hover:bg-page'
              }`}
            >
              {pick(category.name_pt, category.name_en)}
            </button>
          ))}
        </div>
      ) : null}

      {products.length === 0 ? (
        <div className="mt-6">
          <EmptyState
            title={menu.products.length === 0 ? noMenuTitle : t('noProducts')}
            description={
              menu.products.length === 0
                ? menuUnpublished
                  ? unavailableNotice
                  : t('noMenuHint')
                : undefined
            }
          />
        </div>
      ) : (
        <div className="mt-5 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {products.map((product) => {
            const unavailable = !product.available || !product.in_stock;
            return (
              <article
                key={product.id}
                className={`flex flex-col overflow-hidden rounded-2xl border border-line bg-white shadow-sm ${
                  unavailable ? 'opacity-80' : ''
                }`}
              >
                <div className="relative">
                  <ProductPhoto product={product} size="thumb" className="aspect-[4/3] w-full" />
                  {product.daily_special ? (
                    <span className="absolute left-2 top-2 rounded-md bg-success px-2 py-0.5 text-xs font-bold text-white">
                      {t('dailySpecial')}
                    </span>
                  ) : null}
                  {unavailable ? (
                    <span className="absolute right-2 top-2 rounded-md bg-danger px-2 py-0.5 text-xs font-bold text-white">
                      {t('soldOut')}
                    </span>
                  ) : null}
                </div>
                <div className="flex flex-1 flex-col p-4">
                  <div className="flex items-start justify-between gap-3">
                    <h2 className="text-base font-bold text-navy">{pick(product.name_pt, product.name_en)}</h2>
                    <span className="shrink-0 text-sm font-bold text-navy">
                      {formatMoney(product.price_cents, currency, lang)}
                    </span>
                  </div>
                  {pick(product.description_pt, product.description_en) ? (
                    <p className="mt-1 line-clamp-2 text-sm leading-relaxed text-muted">
                      {pick(product.description_pt, product.description_en)}
                    </p>
                  ) : null}
                  {product.allergens?.length ? (
                    <p className="mt-2 text-xs text-muted-light">
                      <span className="font-semibold">{t('allergens')}: </span>
                      {product.allergens.join(', ')}
                    </p>
                  ) : null}
                  <div className="mt-auto pt-4">
                    <button
                      type="button"
                      disabled={unavailable || !canOrder}
                      onClick={() => setActiveProduct(product)}
                      className="min-h-10 w-full rounded-xl bg-action px-3 text-sm font-semibold text-white hover:bg-action-dark disabled:cursor-not-allowed disabled:bg-slate-200 disabled:text-muted-light"
                    >
                      {unavailable
                        ? t('soldOut')
                        : canOrder
                          ? t('addToCart')
                          : menuType === 'dine_in'
                            ? pick('Encomende na mesa', 'Order at table')
                            : pick('Indisponível', 'Unavailable')}
                    </button>
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      )}

      {count > 0 && canOrder ? (
        <div className="fixed inset-x-0 bottom-0 z-20 border-t border-line bg-white/95 p-3 backdrop-blur">
          <div className="mx-auto flex max-w-5xl items-center justify-between gap-3 px-1 sm:px-6">
            <div className="text-sm">
              <p className="font-semibold text-navy">
                {count} {t('items')}
              </p>
              <p className="text-muted">{formatMoney(subtotal, currency, lang)}</p>
            </div>
            <Link
              to={`/restaurants/${encodeURIComponent(restaurant.id)}/cart`}
              className="inline-flex min-h-11 flex-1 items-center justify-center rounded-xl bg-action px-4 text-sm font-semibold text-white no-underline hover:bg-action-dark sm:flex-none sm:px-6"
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
