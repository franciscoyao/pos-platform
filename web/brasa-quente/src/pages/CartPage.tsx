import { useCallback, useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { ProductModal } from '../components/ProductModal';
import { Card, EmptyState, ErrorBlock, LoadingBlock } from '../components/ui';
import { ApiError, getPublicMenu, getPublicRestaurant } from '../lib/api';
import { cartItemTotal, cartSubtotal, modifierUnitCents, type CartItem } from '../lib/cart';
import { useCartFor } from '../lib/CartContext';
import { formatMoney } from '../lib/format';
import { useI18n } from '../lib/i18n';
import type { PublicMenu, PublicProduct, PublicRestaurant } from '../types';

export function CartPage() {
  const { restaurantId = '' } = useParams();
  const { t, lang, pick } = useI18n();
  const cart = useCartFor(restaurantId);
  const [restaurant, setRestaurant] = useState<PublicRestaurant | null>(null);
  const [menu, setMenu] = useState<PublicMenu | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [editing, setEditing] = useState<{ item: CartItem; product: PublicProduct } | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const rest = await getPublicRestaurant(restaurantId);
      setRestaurant(rest);
    } catch (err) {
      setError(err instanceof ApiError && err.status === 0 ? t('networkError') : t('loadError'));
    } finally {
      setLoading(false);
    }
    try {
      setMenu(await getPublicMenu(restaurantId, 'takeaway'));
    } catch {
      setMenu(null);
    }
  }, [restaurantId, t]);

  useEffect(() => {
    void load();
  }, [load]);

  const items = cart.cart.items;
  const currency = restaurant?.currency ?? 'EUR';
  const subtotal = cartSubtotal(cart.cart);
  const canOrder = !!restaurant?.takeaway_enabled;
  const productFor = (item: CartItem) => menu?.products.find((p) => p.id === item.product_id) ?? null;
  const hasUnavailable = items.some((item) => {
    const product = productFor(item);
    return !!product && (!product.available || !product.in_stock);
  });

  if (loading) {
    return (
      <main className="mx-auto w-full max-w-4xl px-4 py-8 sm:px-6">
        <LoadingBlock />
      </main>
    );
  }

  if (error || !restaurant) {
    return (
      <main className="mx-auto w-full max-w-4xl px-4 py-8 sm:px-6">
        <ErrorBlock message={error || t('loadError')} onRetry={() => void load()} />
      </main>
    );
  }

  return (
    <main className="mx-auto w-full max-w-4xl px-4 py-6 sm:px-6 sm:py-8">
      <Link
        to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu`}
        className="text-sm font-semibold text-action no-underline"
      >
        ← {t('menu')}
      </Link>
      <h1 className="mt-3 font-display text-3xl leading-tight text-navy sm:text-4xl">{t('cart')}</h1>
      <p className="mt-1 text-sm text-muted">{restaurant.name}</p>

      {items.length === 0 ? (
        <div className="mt-6">
          <EmptyState
            title={t('emptyCart')}
            description={t('emptyCartHint')}
            action={
              <Link
                to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu`}
                className="inline-flex min-h-10 items-center rounded-full bg-action px-4 text-sm font-semibold text-white no-underline hover:bg-action-dark"
              >
                {t('browseMenu')}
              </Link>
            }
          />
        </div>
      ) : (
        <div className="mt-5 grid gap-4 lg:grid-cols-[1fr_300px]">
          <div className="space-y-3">
            {items.map((item) => {
              const product = productFor(item);
              const unavailable = !!product && (!product.available || !product.in_stock);
              return (
                <Card key={item.key}>
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                      <h2 className="font-display text-xl text-navy">
                        {pick(item.name_pt, item.name_en)}
                      </h2>
                      <p className="mt-0.5 text-sm text-muted">
                        {formatMoney(modifierUnitCents(item), currency, lang)}
                      </p>
                    </div>
                    <p className="shrink-0 font-display text-xl text-navy">
                      {formatMoney(cartItemTotal(item), currency, lang)}
                    </p>
                  </div>

                  {item.modifiers.length > 0 ? (
                    <ul className="mt-2 space-y-1 text-sm text-muted">
                      {item.modifiers.map((mod) => (
                        <li key={mod.option_id} className="flex justify-between gap-3">
                          <span>{pick(mod.name_pt, mod.name_en)}</span>
                          {mod.price_adjustment_cents !== 0 ? (
                            <span>
                              +{formatMoney(mod.price_adjustment_cents, currency, lang)}
                            </span>
                          ) : null}
                        </li>
                      ))}
                    </ul>
                  ) : null}

                  {item.notes ? (
                    <p className="mt-2 rounded-lg bg-page px-2.5 py-1.5 text-xs text-muted">
                      <span className="font-semibold">{t('notes')}: </span>
                      {item.notes}
                    </p>
                  ) : null}

                  {unavailable ? (
                    <p className="mt-2 text-xs font-semibold text-danger">{t('soldOut')}</p>
                  ) : null}

                  <div className="mt-3 flex flex-wrap items-center justify-between gap-2">
                    <div className="flex items-center gap-2">
                      <button
                        type="button"
                        aria-label={`Decrease quantity ${pick(item.name_pt, item.name_en)}`}
                        onClick={() => cart.updateQuantity(item.key, item.quantity - 1)}
                        className="h-9 w-9 rounded-lg border border-line text-lg font-semibold text-navy hover:bg-page"
                      >
                        −
                      </button>
                      <span className="w-6 text-center text-sm font-semibold">{item.quantity}</span>
                      <button
                        type="button"
                        aria-label={`Increase quantity ${pick(item.name_pt, item.name_en)}`}
                        onClick={() => cart.updateQuantity(item.key, item.quantity + 1)}
                        className="h-9 w-9 rounded-lg border border-line text-lg font-semibold text-navy hover:bg-page"
                      >
                        +
                      </button>
                    </div>
                    <div className="flex items-center gap-2">
                      {product ? (
                        <button
                          type="button"
                          onClick={() => setEditing({ item, product })}
                          className="min-h-9 rounded-lg border border-line px-3 text-sm font-semibold text-navy hover:bg-page"
                        >
                          {t('edit')}
                        </button>
                      ) : null}
                      <button
                        type="button"
                        onClick={() => cart.removeItem(item.key)}
                        className="min-h-9 rounded-lg px-3 text-sm font-semibold text-danger hover:bg-[#FEF2F2]"
                      >
                        {t('remove')}
                      </button>
                    </div>
                  </div>
                </Card>
              );
            })}
          </div>

          <aside className="lg:sticky lg:top-20 lg:self-start">
            <Card>
              <div className="flex items-center justify-between text-sm">
                <span className="text-muted">{t('subtotal')}</span>
                <span className="font-semibold text-navy">{formatMoney(subtotal, currency, lang)}</span>
              </div>
              <div className="mt-2 flex items-center justify-between border-t border-line pt-2 text-base">
                <span className="font-semibold text-navy">{t('total')}</span>
                <span className="font-bold text-navy">{formatMoney(subtotal, currency, lang)}</span>
              </div>

              {!canOrder ? (
                <p className="mt-3 rounded-lg bg-[#FFF4E8] px-3 py-2 text-xs font-medium text-warning">
                  {t('takeawayUnavailable')}
                </p>
              ) : null}
              {hasUnavailable ? (
                <p className="mt-3 rounded-lg bg-[#FEF2F2] px-3 py-2 text-xs font-medium text-danger">
                  {t('soldOut')}{' '}
                  {pick(
                    '- remova os artigos esgotados para continuar.',
                    '- remove sold-out items to continue.',
                  )}
                </p>
              ) : null}

              {canOrder && !hasUnavailable ? (
                <Link
                  to={`/restaurants/${encodeURIComponent(restaurant.id)}/checkout`}
                  className="mt-4 inline-flex min-h-11 w-full items-center justify-center rounded-full bg-action px-4 text-sm font-semibold text-white no-underline hover:bg-action-dark"
                >
                  {t('continueCheckout')}
                </Link>
              ) : (
                <button
                  type="button"
                  disabled
                  className="mt-4 inline-flex min-h-11 w-full items-center justify-center rounded-xl bg-[#E5D9C9] px-4 text-sm font-semibold text-muted-light"
                >
                  {t('continueCheckout')}
                </button>
              )}
            </Card>
          </aside>
        </div>
      )}

      {editing ? (
        <ProductModal
          product={editing.product}
          currency={currency}
          initialModifiers={editing.item.modifiers}
          initialQuantity={editing.item.quantity}
          initialNotes={editing.item.notes}
          confirmLabel={t('update')}
          onClose={() => setEditing(null)}
          onConfirm={(updated) => {
            cart.replaceItem(editing.item.key, updated);
            setEditing(null);
          }}
        />
      ) : null}
    </main>
  );
}
