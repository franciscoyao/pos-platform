import { useCallback, useEffect, useMemo, useState, type FormEvent } from 'react';
import { Link, useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { ProductModal } from '../components/ProductModal';
import { Card, ErrorBlock, LoadingBlock } from '../components/ui';
import {
  ApiError,
  getPublicMenu,
  getPublicQRContext,
  productPhotoUrl,
  submitQROrder,
} from '../lib/api';
import { cartItemTotal, cartSubtotal, modifierUnitCents, type Cart, type CartItem } from '../lib/cart';
import { formatMoney } from '../lib/format';
import { activeServicePause, servicePauseReason, useNow } from '../lib/hours';
import { useI18n } from '../lib/i18n';
import {
  clearQRCart,
  loadQRCart,
  loadQRGuestName,
  removeQRItem,
  saveQRCart,
  saveQRGuestName,
  updateQRQuantity,
  upsertQRItem,
} from '../lib/qrCart';
import { cartFingerprint, clearScopedSubmissionId, getScopedSubmissionId } from '../lib/submission';
import type { PublicMenu, PublicProduct, PublicQRContext } from '../types';

export function QrOrderPage() {
  const { restaurantId = '' } = useParams();
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const tableToken = (searchParams.get('table') ?? '').trim();
  const { t, lang, pick } = useI18n();
  const now = useNow();

  const [context, setContext] = useState<PublicQRContext | null>(null);
  const [menu, setMenu] = useState<PublicMenu | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [search, setSearch] = useState('');
  const [categoryId, setCategoryId] = useState('all');
  const [activeProduct, setActiveProduct] = useState<PublicProduct | null>(null);
  const [cart, setCart] = useState<Cart>({ restaurant_id: '', items: [] });
  const [guestName, setGuestName] = useState('');
  const [orderNotes, setOrderNotes] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState('');

  const session = context?.session ?? null;
  const sessionId = session?.id ?? '';

  const load = useCallback(async (showLoader: boolean) => {
    if (!tableToken) {
      setError('');
      setContext(null);
      setLoading(false);
      return;
    }
    if (showLoader) {
      setLoading(true);
      setError('');
    }
    try {
      const ctx = await getPublicQRContext(restaurantId, tableToken);
      setContext(ctx);
      setError('');
      if (ctx.session) {
        try {
          setMenu(await getPublicMenu(restaurantId, 'dine_in'));
        } catch {
          setMenu(null);
        }
      }
    } catch (err) {
      if (showLoader) {
        setError(
          err instanceof ApiError
            ? err.status === 0
              ? t('networkError')
              : err.message || t('loadError')
            : t('loadError'),
        );
      }
    } finally {
      if (showLoader) setLoading(false);
    }
  }, [restaurantId, tableToken, t]);

  useEffect(() => {
    void load(true);
  }, [load]);

  useEffect(() => {
    if (!context?.requires_staff_open) return;
    const timer = setInterval(() => void load(false), 5000);
    return () => clearInterval(timer);
  }, [context?.requires_staff_open, load]);

  useEffect(() => {
    if (!sessionId) return;
    setCart(loadQRCart(sessionId));
    setGuestName(loadQRGuestName(sessionId));
  }, [sessionId]);

  const mutateCart = useCallback((fn: (current: Cart) => Cart) => {
    setCart((prev) => {
      const next = fn(prev);
      if (sessionId) saveQRCart(sessionId, next);
      return next;
    });
  }, [sessionId]);

  const categories = useMemo(
    () => [...(menu?.categories ?? [])].sort((a, b) => a.sort_order - b.sort_order),
    [menu],
  );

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

  const currency = context?.restaurant.currency ?? 'EUR';
  const subtotal = cartSubtotal(cart);
  const sessionOpen = session?.status === 'open';
  const billRequested = session?.status === 'bill_requested';
  const sessionClosed = session?.status === 'closed' || session?.status === 'merged';
  const dineInPause = context
    ? activeServicePause(context.restaurant, 'dine_in', now)
    : null;
  const menuPublished =
    !!menu &&
    menu.status !== 'draft' &&
    menu.status !== 'archived' &&
    menu.active !== false &&
    menu.menu_available !== false;
  const canOrder =
    !!session &&
    sessionOpen &&
    !!context?.restaurant.qr_ordering_enabled &&
    !dineInPause &&
    menuPublished;

  function addProduct(item: CartItem) {
    mutateCart((current) => upsertQRItem(current, item));
    setActiveProduct(null);
  }

  async function submit(event: FormEvent) {
    event.preventDefault();
    if (submitting || !session || !context) return;
    if (cart.items.length === 0) {
      setFormError(t('qrEmptyOrder'));
      return;
    }
    setFormError('');
    setSubmitting(true);
    const trimmedGuest = guestName.trim();
    saveQRGuestName(session.id, trimmedGuest);
    try {
      const fingerprint = cartFingerprint(cart);
      const submissionId = getScopedSubmissionId(session.id, fingerprint);
      const order = await submitQROrder(restaurantId, {
        submission_id: submissionId,
        table_token: tableToken,
        session_id: session.id,
        guest_name: trimmedGuest,
        notes: orderNotes.trim(),
        items: cart.items.map((item) => ({
          product_id: item.product_id,
          quantity: item.quantity,
          course: item.station === 'bar' ? 'drink' : 'main',
          notes: item.notes,
          modifier_option_ids: item.modifiers.map((m) => m.option_id),
        })),
      });
      clearQRCart(session.id);
      clearScopedSubmissionId(session.id);
      setCart({ restaurant_id: '', items: [] });
      setOrderNotes('');
      navigate(
        `/qr/session/${encodeURIComponent(session.id)}?table=${encodeURIComponent(tableToken)}&placed=${encodeURIComponent(order.reference)}`,
        { replace: true },
      );
    } catch (err) {
      if (err instanceof ApiError) {
        setFormError(err.status === 0 ? t('networkError') : err.message);
        if (err.status === 409 || err.status === 404) void load(false);
      } else {
        setFormError(t('networkError'));
      }
    } finally {
      setSubmitting(false);
    }
  }

  if (loading) {
    return (
      <main className="mx-auto w-full max-w-5xl px-4 py-8 sm:px-6">
        <LoadingBlock />
      </main>
    );
  }

  if (!tableToken) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-8 sm:px-6">
        <Card>
          <h1 className="text-lg font-bold text-navy">{t('qrTableClosedTitle')}</h1>
          <p className="mt-2 text-sm text-muted">{t('qrTableClosedHint')}</p>
          <p className="mt-3 text-xs text-muted-light">
            {pick(
              'Abra o QR code impresso na mesa para encomendar.',
              'Scan the printed QR code on your table to order.',
            )}
          </p>
        </Card>
      </main>
    );
  }

  if (error || !context) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-8 sm:px-6">
        <ErrorBlock message={error || t('loadError')} onRetry={() => void load(true)} />
      </main>
    );
  }

  const header = (
    <div>
      <p className="text-xs font-semibold uppercase tracking-widest text-action">
        {t('qrTable')} {context.table.label}
      </p>
      <h1 className="mt-1 text-2xl font-bold tracking-tight text-navy sm:text-3xl">
        {context.restaurant.name}
      </h1>
      <p className="mt-1 text-sm text-muted">
        {context.table.zone_name ? `${context.table.zone_name} · ` : ''}
        {t('qrDineInMenu')}
      </p>
    </div>
  );

  if (context.requires_staff_open || !session) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-6 sm:px-6 sm:py-8">
        {header}
        <Card className="mt-5">
          <h2 className="text-lg font-bold text-navy">{t('qrTableClosedTitle')}</h2>
          <p className="mt-2 text-sm leading-relaxed text-muted">{t('qrTableClosedHint')}</p>
          <button
            type="button"
            onClick={() => void load(true)}
            className="mt-4 inline-flex min-h-11 items-center justify-center rounded-xl bg-action px-4 text-sm font-semibold text-white hover:bg-action-dark"
          >
            {t('qrCheckAgain')}
          </button>
        </Card>
      </main>
    );
  }

  const redirectToSession = (
    <Link
      to={`/qr/session/${encodeURIComponent(session.id)}?table=${encodeURIComponent(tableToken)}`}
      className="mt-3 inline-flex text-sm font-semibold text-action no-underline"
    >
      {t('qrViewSession')} →
    </Link>
  );

  if (sessionClosed) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-6 sm:px-6 sm:py-8">
        {header}
        <Card className="mt-5">
          <h2 className="text-lg font-bold text-navy">{t('qrSessionClosed')}</h2>
          <p className="mt-2 text-sm text-muted">{t('qrSessionClosedHint')}</p>
          {redirectToSession}
        </Card>
      </main>
    );
  }

  return (
    <main className="mx-auto w-full max-w-5xl px-4 py-6 pb-24 sm:px-6 sm:py-8">
      <div className="flex flex-wrap items-start justify-between gap-3">
        {header}
        <div className="flex flex-col items-end gap-1">
          <span className="rounded-full bg-green-100 px-3 py-1 text-xs font-semibold text-success">
            {t('qrSessionOpen')}
          </span>
          <Link
            to={`/qr/session/${encodeURIComponent(session.id)}?table=${encodeURIComponent(tableToken)}`}
            className="text-sm font-semibold text-action no-underline"
          >
            {t('qrViewSession')} →
          </Link>
        </div>
      </div>

      {billRequested ? (
        <p className="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm font-medium text-warning">
          {t('qrBillRequested')}
        </p>
      ) : (
        <p className="mt-4 rounded-xl border border-blue-200 bg-blue-50 px-4 py-3 text-sm text-action">
          {session.approval_required ? t('qrApprovalNotice') : t('qrImmediateNotice')}
        </p>
      )}
      <p className="mt-2 text-xs text-muted-light">{t('qrPayAtTable')}</p>
      {dineInPause ? (
        <p className="mt-3 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm font-medium text-warning">
          {t('dineInPausedNotice')}
          {servicePauseReason(dineInPause, lang) ? ` ${servicePauseReason(dineInPause, lang)}` : ''}
        </p>
      ) : null}

      <div className="mt-5 grid gap-6 lg:grid-cols-[1fr_360px]">
        <section>
          <div className="flex items-center justify-between gap-3">
            <h2 className="text-lg font-bold text-navy">{t('qrDineInMenu')}</h2>
          </div>
          <div className="mt-3">
            <label htmlFor="qr-menu-search" className="sr-only">
              {t('searchPlaceholder')}
            </label>
            <input
              id="qr-menu-search"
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

          {!menu || !menuPublished ? (
            <p className="mt-4 rounded-xl border border-line bg-page px-4 py-3 text-sm text-muted">
              {menu?.status === 'draft'
                ? t('menuDraftNotice')
                : menu?.status === 'archived'
                  ? t('menuArchivedNotice')
                  : t('qrMenuUnavailable')}
            </p>
          ) : products.length === 0 ? (
            <p className="mt-4 text-sm text-muted">{t('noProducts')}</p>
          ) : (
            <div className="mt-4 grid gap-3 sm:grid-cols-2">
              {products.map((product) => {
                const unavailable = !product.available || !product.in_stock;
                return (
                  <article
                    key={product.id}
                    className={`flex gap-3 rounded-2xl border border-line bg-white p-3 shadow-sm ${
                      unavailable ? 'opacity-80' : ''
                    }`}
                  >
                    {product.has_photo ? (
                      <img
                        src={productPhotoUrl(product.id, 'thumb')}
                        alt=""
                        loading="lazy"
                        className="h-20 w-20 shrink-0 rounded-xl object-cover"
                      />
                    ) : null}
                    <div className="flex min-w-0 flex-1 flex-col">
                      <div className="flex items-start justify-between gap-2">
                        <h3 className="text-sm font-bold text-navy">
                          {pick(product.name_pt, product.name_en)}
                        </h3>
                        <span className="shrink-0 text-sm font-bold text-navy">
                          {formatMoney(product.price_cents, currency, lang)}
                        </span>
                      </div>
                      {pick(product.description_pt, product.description_en) ? (
                        <p className="mt-0.5 line-clamp-2 text-xs text-muted">
                          {pick(product.description_pt, product.description_en)}
                        </p>
                      ) : null}
                      {product.allergens?.length ? (
                        <p className="mt-1 text-[11px] text-muted-light">
                          {t('allergens')}: {product.allergens.join(', ')}
                        </p>
                      ) : null}
                      <div className="mt-auto pt-2">
                        <button
                          type="button"
                          disabled={unavailable || !canOrder}
                          onClick={() => setActiveProduct(product)}
                          className="min-h-9 w-full rounded-lg bg-action px-3 text-xs font-semibold text-white hover:bg-action-dark disabled:cursor-not-allowed disabled:bg-slate-200 disabled:text-muted-light"
                        >
                          {unavailable ? t('soldOut') : t('addToCart')}
                        </button>
                      </div>
                    </div>
                  </article>
                );
              })}
            </div>
          )}
        </section>

        <aside className="lg:sticky lg:top-20 lg:self-start">
          <Card>
            <h2 className="text-lg font-bold text-navy">{t('qrYourOrder')}</h2>
            {cart.items.length === 0 ? (
              <p className="mt-2 text-sm text-muted">{t('qrEmptyOrder')}</p>
            ) : (
              <ul className="mt-3 space-y-3">
                {cart.items.map((item) => (
                  <li key={item.key} className="border-b border-line pb-3 last:border-0 last:pb-0">
                    <div className="flex items-start justify-between gap-2">
                      <div className="min-w-0">
                        <p className="text-sm font-semibold text-navy">
                          {pick(item.name_pt, item.name_en)}
                        </p>
                        <p className="text-xs text-muted">
                          {formatMoney(modifierUnitCents(item), currency, lang)}
                        </p>
                      </div>
                      <p className="shrink-0 text-sm font-bold text-navy">
                        {formatMoney(cartItemTotal(item), currency, lang)}
                      </p>
                    </div>
                    {item.modifiers.length > 0 ? (
                      <ul className="mt-1 text-xs text-muted">
                        {item.modifiers.map((mod) => (
                          <li key={mod.option_id}>{pick(mod.name_pt, mod.name_en)}</li>
                        ))}
                      </ul>
                    ) : null}
                    {item.notes ? (
                      <p className="mt-1 text-xs text-muted">
                        {t('notes')}: {item.notes}
                      </p>
                    ) : null}
                    <div className="mt-2 flex items-center justify-between gap-2">
                      <div className="flex items-center gap-2">
                        <button
                          type="button"
                          aria-label={`Decrease quantity ${pick(item.name_pt, item.name_en)}`}
                          onClick={() => mutateCart((c) => updateQRQuantity(c, item.key, item.quantity - 1))}
                          className="h-8 w-8 rounded-lg border border-line text-base font-semibold text-navy hover:bg-page"
                        >
                          −
                        </button>
                        <span className="w-5 text-center text-sm font-semibold">{item.quantity}</span>
                        <button
                          type="button"
                          aria-label={`Increase quantity ${pick(item.name_pt, item.name_en)}`}
                          onClick={() => mutateCart((c) => updateQRQuantity(c, item.key, item.quantity + 1))}
                          className="h-8 w-8 rounded-lg border border-line text-base font-semibold text-navy hover:bg-page"
                        >
                          +
                        </button>
                      </div>
                      <button
                        type="button"
                        onClick={() => mutateCart((c) => removeQRItem(c, item.key))}
                        className="text-xs font-semibold text-danger hover:underline"
                      >
                        {t('remove')}
                      </button>
                    </div>
                  </li>
                ))}
              </ul>
            )}

            <div className="mt-3 flex items-center justify-between border-t border-line pt-3 text-base">
              <span className="font-semibold text-navy">{t('total')}</span>
              <span className="font-bold text-navy">{formatMoney(subtotal, currency, lang)}</span>
            </div>

            <form className="mt-4 space-y-3" onSubmit={(e) => void submit(e)}>
              <div>
                <label htmlFor="qr-guest-name" className="text-xs font-semibold text-navy">
                  {t('qrGuestName')}
                </label>
                <input
                  id="qr-guest-name"
                  type="text"
                  value={guestName}
                  maxLength={120}
                  onChange={(event) => setGuestName(event.target.value)}
                  className="mt-1 min-h-10 w-full rounded-lg border border-line px-3 text-sm text-navy"
                />
              </div>
              <div>
                <label htmlFor="qr-order-notes" className="text-xs font-semibold text-navy">
                  {t('orderNotes')}
                </label>
                <textarea
                  id="qr-order-notes"
                  value={orderNotes}
                  maxLength={500}
                  rows={2}
                  onChange={(event) => setOrderNotes(event.target.value)}
                  className="mt-1 w-full rounded-lg border border-line px-3 py-2 text-sm text-navy"
                />
              </div>
              {formError ? (
                <p role="alert" className="rounded-lg bg-red-50 px-3 py-2 text-xs font-medium text-danger">
                  {formError}
                </p>
              ) : null}
              {billRequested ? (
                <p className="rounded-lg bg-amber-50 px-3 py-2 text-xs font-medium text-warning">
                  {t('qrBillRequested')}
                </p>
              ) : null}
              <button
                type="submit"
                disabled={!canOrder || cart.items.length === 0 || submitting}
                className="inline-flex min-h-11 w-full items-center justify-center rounded-xl bg-action px-4 text-sm font-semibold text-white hover:bg-action-dark disabled:cursor-not-allowed disabled:bg-slate-200 disabled:text-muted-light"
              >
                {submitting ? t('submitting') : t('qrSendOrder')}
              </button>
              <p className="text-center text-[11px] text-muted-light">{t('qrPayAtTable')}</p>
            </form>
          </Card>
        </aside>
      </div>

      {activeProduct ? (
        <ProductModal
          product={activeProduct}
          currency={currency}
          onClose={() => setActiveProduct(null)}
          onConfirm={addProduct}
        />
      ) : null}
    </main>
  );
}
