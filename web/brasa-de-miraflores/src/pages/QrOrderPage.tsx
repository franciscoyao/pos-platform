import { useCallback, useEffect, useRef, useState, type FormEvent } from 'react';
import { Link, useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { MenuCatalog } from '../components/MenuCatalog';
import { ProductModal } from '../components/ProductModal';
import { ErrorBlock, LoadingBlock } from '../components/ui';
import {
  ApiError,
  getPublicMenu,
  getPublicQRContext,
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
  const requestSeq = useRef(0);
  const menuSessionRef = useRef('');

  const session = context?.session ?? null;
  const sessionId = session?.id ?? '';

  const load = useCallback(async (showLoader: boolean) => {
    const seq = ++requestSeq.current;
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
      if (seq !== requestSeq.current) return;
      setContext(ctx);
      setError('');
      if (ctx.session) {
        const menuKey = `${restaurantId}:${ctx.session.id}`;
        if (menuSessionRef.current !== menuKey) {
          try {
            const nextMenu = await getPublicMenu(restaurantId, 'dine_in');
            if (seq === requestSeq.current) {
              setMenu(nextMenu);
              menuSessionRef.current = menuKey;
            }
          } catch {
            if (seq === requestSeq.current) {
              setMenu(null);
              menuSessionRef.current = '';
            }
          }
        }
      }
    } catch (err) {
      if (seq !== requestSeq.current) return;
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
      if (showLoader && seq === requestSeq.current) setLoading(false);
    }
  }, [restaurantId, tableToken, t]);

  useEffect(() => {
    void load(true);
    return () => {
      requestSeq.current += 1;
    };
  }, [load]);

  useEffect(() => {
    if (!context?.requires_staff_open) return;
    let cancelled = false;
    let timer: ReturnType<typeof setTimeout> | undefined;
    let inFlight = false;
    let pending = false;

    const hidden = () =>
      typeof document !== 'undefined' && document.visibilityState === 'hidden';

    function schedule() {
      if (cancelled || inFlight || hidden()) return;
      if (timer) clearTimeout(timer);
      timer = setTimeout(() => {
        timer = undefined;
        void poll();
      }, 5000);
    }

    async function poll() {
      if (cancelled) return;
      if (inFlight) {
        pending = true;
        return;
      }
      if (timer) {
        clearTimeout(timer);
        timer = undefined;
      }
      inFlight = true;
      try {
        await load(false);
      } finally {
        inFlight = false;
      }
      if (cancelled) return;
      if (pending) {
        pending = false;
        void poll();
        return;
      }
      schedule();
    }

    function onVisibilityChange() {
      if (hidden()) {
        if (timer) {
          clearTimeout(timer);
          timer = undefined;
        }
        return;
      }
      void poll();
    }

    schedule();
    if (typeof document !== 'undefined') {
      document.addEventListener('visibilitychange', onVisibilityChange);
    }
    return () => {
      cancelled = true;
      if (timer) clearTimeout(timer);
      if (typeof document !== 'undefined') {
        document.removeEventListener('visibilitychange', onVisibilityChange);
      }
    };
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

  const currency = context?.restaurant.currency ?? 'EUR';
  const subtotal = cartSubtotal(cart);
  const sessionOpen = session?.status === 'open';
  const billRequested = session?.status === 'bill_requested';
  const sessionClosed = session?.status === 'closed' || session?.status === 'merged';
  const dineInPause = context
    ? activeServicePause(context.restaurant, 'dine_in', now)
    : null;
  const menuAvailable =
    !!menu &&
    menu.active !== false &&
    menu.menu_available !== false;
  const canOrder =
    !!session &&
    sessionOpen &&
    !!context?.restaurant.qr_ordering_enabled &&
    !dineInPause &&
    menuAvailable;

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
        <div className="rounded-[1.5rem] border border-[#E9DFD1] bg-[#FFFDF9] p-5 shadow-[0_22px_45px_-36px_rgba(61,42,22,0.55)] sm:p-6">
          <h1 className="font-display text-2xl text-[#1B1714]">{t('qrTableClosedTitle')}</h1>
          <p className="mt-2 text-sm leading-relaxed text-[#6B5B4B]">{t('qrTableClosedHint')}</p>
          <p className="mt-3 text-xs text-[#9A8875]">
            {pick(
              'Abra o QR code impresso na mesa para encomendar.',
              'Scan the printed QR code on your table to order.',
            )}
          </p>
        </div>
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
      <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#B45309]">
        {t('qrTable')} {context.table.label}
      </p>
      <h1 className="mt-1 font-display text-3xl leading-tight text-[#1B1714] sm:text-4xl">
        {context.restaurant.name}
      </h1>
      <p className="mt-1.5 text-sm text-[#6B5B4B]">
        {context.table.zone_name ? `${context.table.zone_name} · ` : ''}
        {t('qrDineInMenu')}
      </p>
    </div>
  );

  if (context.requires_staff_open || !session) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-6 sm:px-6 sm:py-8">
        {header}
        <div className="mt-5 rounded-[1.5rem] border border-[#E9DFD1] bg-[#FFFDF9] p-5 shadow-[0_22px_45px_-36px_rgba(61,42,22,0.55)] sm:p-6">
          <h2 className="font-display text-2xl text-[#1B1714]">{t('qrTableClosedTitle')}</h2>
          <p className="mt-2 text-sm leading-relaxed text-[#6B5B4B]">{t('qrTableClosedHint')}</p>
          <button
            type="button"
            onClick={() => void load(true)}
            className="mt-4 inline-flex min-h-11 items-center justify-center rounded-full bg-[#C1121F] px-5 text-sm font-semibold text-white transition hover:bg-[#8F0E18]"
          >
            {t('qrCheckAgain')}
          </button>
        </div>
      </main>
    );
  }

  const redirectToSession = (
    <Link
      to={`/qr/session/${encodeURIComponent(session.id)}?table=${encodeURIComponent(tableToken)}`}
      className="mt-3 inline-flex text-sm font-semibold text-[#8A5A20] no-underline hover:text-[#C1121F]"
    >
      {t('qrViewSession')} →
    </Link>
  );

  if (sessionClosed) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-6 sm:px-6 sm:py-8">
        {header}
        <div className="mt-5 rounded-[1.5rem] border border-[#E9DFD1] bg-[#FFFDF9] p-5 shadow-[0_22px_45px_-36px_rgba(61,42,22,0.55)] sm:p-6">
          <h2 className="font-display text-2xl text-[#1B1714]">{t('qrSessionClosed')}</h2>
          <p className="mt-2 text-sm leading-relaxed text-[#6B5B4B]">{t('qrSessionClosedHint')}</p>
          {redirectToSession}
        </div>
      </main>
    );
  }

  return (
    <main className="mx-auto w-full max-w-6xl px-4 py-6 pb-24 sm:px-6 sm:py-8">
      <div className="flex flex-wrap items-start justify-between gap-3">
        {header}
        <div className="flex flex-col items-end gap-1.5">
          <span className="rounded-full bg-[#EAF2E4] px-3 py-1 text-xs font-semibold text-[#3F6B3A]">
            {t('qrSessionOpen')}
          </span>
          <Link
            to={`/qr/session/${encodeURIComponent(session.id)}?table=${encodeURIComponent(tableToken)}`}
            className="text-sm font-semibold text-[#8A5A20] no-underline hover:text-[#C1121F]"
          >
            {t('qrViewSession')} →
          </Link>
        </div>
      </div>

      {billRequested ? (
        <p className="mt-4 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm font-medium text-[#8A5A20]">
          {t('qrBillRequested')}
        </p>
      ) : (
        <p className="mt-4 rounded-xl border border-[#E9DFD1] bg-[#FFFDF9] px-4 py-3 text-sm text-[#6B5B4B]">
          {session.approval_required ? t('qrApprovalNotice') : t('qrImmediateNotice')}
        </p>
      )}
      <p className="mt-2 text-xs text-[#9A8875]">{t('qrPayAtTable')}</p>
      {dineInPause ? (
        <p className="mt-3 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm font-medium text-[#8A5A20]">
          {t('dineInPausedNotice')}
          {servicePauseReason(dineInPause, lang) ? ` ${servicePauseReason(dineInPause, lang)}` : ''}
        </p>
      ) : null}

      <div className="mt-6 grid gap-6 lg:grid-cols-[1fr_360px]">
        <section>
          {!menu || !menuAvailable ? (
            <p className="rounded-xl border border-[#E9DFD1] bg-[#F8F0E3] px-4 py-3 text-sm text-[#8A5A20]">
              {!menu
                ? t('qrMenuUnavailable')
                : menu.menu_available === false || menu.active === false
                  ? t('menuScheduleUnavailable')
                  : t('qrMenuUnavailable')}
            </p>
          ) : (
            <MenuCatalog
              menu={menu}
              currency={currency}
              search={search}
              onSearchChange={setSearch}
              categoryId={categoryId}
              onCategoryChange={setCategoryId}
              canOrder={canOrder}
              onSelectProduct={setActiveProduct}
              compact
              searchId="qr-menu-search"
              emptyTitle={t('noProducts')}
              emptyDescription={pick(
                'Tente pesquisar por outro nome ou escolha outra categoria.',
                'Try another search term or choose a different category.',
              )}
            />
          )}
        </section>

        <aside className="lg:sticky lg:top-24 lg:self-start">
          <div className="rounded-[1.5rem] border border-[#E9DFD1] bg-[#FFFDF9] p-4 shadow-[0_22px_45px_-36px_rgba(61,42,22,0.55)] sm:p-5">
            <h2 className="font-display text-2xl text-[#1B1714]">{t('qrYourOrder')}</h2>
            {cart.items.length === 0 ? (
              <p className="mt-2 text-sm leading-relaxed text-[#6B5B4B]">{t('qrEmptyOrder')}</p>
            ) : (
              <ul className="mt-3 space-y-3">
                {cart.items.map((item) => (
                  <li key={item.key} className="border-b border-[#E9DFD1] pb-3 last:border-0 last:pb-0">
                    <div className="flex items-start justify-between gap-2">
                      <div className="min-w-0">
                        <p className="text-sm font-semibold text-[#1B1714]">
                          {pick(item.name_pt, item.name_en)}
                        </p>
                        <p className="text-xs text-[#8A5A20]">
                          {formatMoney(modifierUnitCents(item), currency, lang)}
                        </p>
                      </div>
                      <p className="shrink-0 text-sm font-bold text-[#1B1714]">
                        {formatMoney(cartItemTotal(item), currency, lang)}
                      </p>
                    </div>
                    {item.modifiers.length > 0 ? (
                      <ul className="mt-1 text-xs text-[#6B5B4B]">
                        {item.modifiers.map((mod) => (
                          <li key={mod.option_id}>{pick(mod.name_pt, mod.name_en)}</li>
                        ))}
                      </ul>
                    ) : null}
                    {item.notes ? (
                      <p className="mt-1 text-xs text-[#6B5B4B]">
                        {t('notes')}: {item.notes}
                      </p>
                    ) : null}
                    <div className="mt-2 flex items-center justify-between gap-2">
                      <div className="flex items-center gap-2">
                        <button
                          type="button"
                          aria-label={`Decrease quantity ${pick(item.name_pt, item.name_en)}`}
                          onClick={() => mutateCart((c) => updateQRQuantity(c, item.key, item.quantity - 1))}
                          className="h-8 w-8 rounded-full border border-[#DCCDB9] text-base font-semibold text-[#1B1714] transition hover:bg-[#F8F0E3]"
                        >
                          −
                        </button>
                        <span className="w-5 text-center text-sm font-semibold text-[#1B1714]">
                          {item.quantity}
                        </span>
                        <button
                          type="button"
                          aria-label={`Increase quantity ${pick(item.name_pt, item.name_en)}`}
                          onClick={() => mutateCart((c) => updateQRQuantity(c, item.key, item.quantity + 1))}
                          className="h-8 w-8 rounded-full border border-[#DCCDB9] text-base font-semibold text-[#1B1714] transition hover:bg-[#F8F0E3]"
                        >
                          +
                        </button>
                      </div>
                      <button
                        type="button"
                        onClick={() => mutateCart((c) => removeQRItem(c, item.key))}
                        className="text-xs font-semibold text-[#B91C1C] hover:underline"
                      >
                        {t('remove')}
                      </button>
                    </div>
                  </li>
                ))}
              </ul>
            )}

            <div className="mt-3 flex items-center justify-between border-t border-[#E9DFD1] pt-3 text-base">
              <span className="font-semibold text-[#1B1714]">{t('total')}</span>
              <span className="font-display text-xl text-[#1B1714]">
                {formatMoney(subtotal, currency, lang)}
              </span>
            </div>

            <form className="mt-4 space-y-3" onSubmit={(e) => void submit(e)}>
              <div>
                <label htmlFor="qr-guest-name" className="text-xs font-semibold text-[#1B1714]">
                  {t('qrGuestName')}
                </label>
                <input
                  id="qr-guest-name"
                  type="text"
                  value={guestName}
                  maxLength={120}
                  onChange={(event) => setGuestName(event.target.value)}
                  className="mt-1 min-h-10 w-full rounded-xl border border-[#DCCDB9] bg-white px-3 text-sm text-[#1B1714] placeholder:text-[#9A8875]"
                />
              </div>
              <div>
                <label htmlFor="qr-order-notes" className="text-xs font-semibold text-[#1B1714]">
                  {t('orderNotes')}
                </label>
                <textarea
                  id="qr-order-notes"
                  value={orderNotes}
                  maxLength={500}
                  rows={2}
                  onChange={(event) => setOrderNotes(event.target.value)}
                  className="mt-1 w-full rounded-xl border border-[#DCCDB9] bg-white px-3 py-2 text-sm text-[#1B1714] placeholder:text-[#9A8875]"
                />
              </div>
              {formError ? (
                <p role="alert" className="rounded-xl border border-[#FECACA] bg-[#FEF2F2] px-3 py-2 text-xs font-medium text-[#B91C1C]">
                  {formError}
                </p>
              ) : null}
              {billRequested ? (
                <p className="rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-3 py-2 text-xs font-medium text-[#8A5A20]">
                  {t('qrBillRequested')}
                </p>
              ) : null}
              <button
                type="submit"
                disabled={!canOrder || cart.items.length === 0 || submitting}
                className="inline-flex min-h-11 w-full items-center justify-center rounded-full bg-[#C1121F] px-4 text-sm font-semibold text-white transition hover:bg-[#8F0E18] disabled:cursor-not-allowed disabled:bg-[#E5D9C9] disabled:text-[#9A8875]"
              >
                {submitting ? t('submitting') : t('qrSendOrder')}
              </button>
              <p className="text-center text-[11px] leading-relaxed text-[#9A8875]">{t('qrPayAtTable')}</p>
            </form>
          </div>
        </aside>
      </div>

      {activeProduct ? (
        <ProductModal
          product={activeProduct}
          currency={currency}
          orderable={canOrder}
          readOnlyLabel={pick('Indisponível', 'Unavailable')}
          readOnlyNote={
            dineInPause
              ? `${t('dineInPausedNotice')}${
                  servicePauseReason(dineInPause, lang) ? ` ${servicePauseReason(dineInPause, lang)}` : ''
                }`
              : t('qrPayAtTable')
          }
          onClose={() => setActiveProduct(null)}
          onConfirm={addProduct}
        />
      ) : null}
    </main>
  );
}
