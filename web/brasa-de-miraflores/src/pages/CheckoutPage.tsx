import { useCallback, useEffect, useMemo, useState, type FormEvent } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { Card, EmptyState, ErrorBlock, LoadingBlock } from '../components/ui';
import {
  ApiError,
  getPickupSlots,
  getPublicRestaurant,
  submitTakeawayOrder,
} from '../lib/api';
import { cartItemTotal, cartSubtotal, type CartItem } from '../lib/cart';
import { useCartFor } from '../lib/CartContext';
import {
  addDays,
  formatDateLabel,
  formatMoney,
  formatTime,
  todayInTimezone,
} from '../lib/format';
import { activeServicePause, servicePauseReason, useNow } from '../lib/hours';
import { useI18n } from '../lib/i18n';
import { cartFingerprint, clearSubmissionId, getSubmissionId } from '../lib/submission';
import type { PickupSlot, PublicRestaurant } from '../types';

export function CheckoutPage() {
  const { restaurantId = '' } = useParams();
  const navigate = useNavigate();
  const { t, lang, pick } = useI18n();
  const cart = useCartFor(restaurantId);
  const [restaurant, setRestaurant] = useState<PublicRestaurant | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [date, setDate] = useState('');
  const [slots, setSlots] = useState<PickupSlot[]>([]);
  const [slotsLoading, setSlotsLoading] = useState(false);
  const [slotsError, setSlotsError] = useState('');
  const [selectedSlot, setSelectedSlot] = useState('');
  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [email, setEmail] = useState('');
  const [notes, setNotes] = useState('');
  const [formError, setFormError] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const now = useNow();

  const loadRestaurant = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const rest = await getPublicRestaurant(restaurantId);
      setRestaurant(rest);
      setDate((current) => current || todayInTimezone(rest.timezone));
    } catch (err) {
      setError(err instanceof ApiError && err.status === 0 ? t('networkError') : t('loadError'));
    } finally {
      setLoading(false);
    }
  }, [restaurantId, t]);

  useEffect(() => {
    void loadRestaurant();
  }, [loadRestaurant]);

  const loadSlots = useCallback(async () => {
    if (!date) return;
    setSlotsLoading(true);
    setSlotsError('');
    try {
      const data = await getPickupSlots(restaurantId, date);
      setSlots(Array.isArray(data.slots) ? data.slots : []);
    } catch (err) {
      setSlots([]);
      setSlotsError(err instanceof ApiError && err.status === 0 ? t('networkError') : t('loadError'));
    } finally {
      setSlotsLoading(false);
    }
  }, [restaurantId, date, t]);

  useEffect(() => {
    setSelectedSlot('');
    void loadSlots();
  }, [loadSlots]);

  const dates = useMemo(() => {
    if (!restaurant || !date) return [];
    const today = todayInTimezone(restaurant.timezone);
    return Array.from({ length: restaurant.pickup_max_ahead_days + 1 }, (_, i) =>
      addDays(today, i),
    );
  }, [restaurant, date]);

  const items = cart.cart.items;
  const currency = restaurant?.currency ?? 'EUR';
  const subtotal = cartSubtotal(cart.cart);
  const takeawayPause = restaurant ? activeServicePause(restaurant, 'takeaway', now) : null;

  async function submit(event: FormEvent) {
    event.preventDefault();
    if (submitting || !restaurant) return;
    setFormError('');
    if (takeawayPause) {
      setFormError(t('takeawayPausedNotice'));
      return;
    }
    const trimmedName = name.trim();
    const trimmedPhone = phone.trim();
    const trimmedEmail = email.trim();
    if (!trimmedName) {
      setFormError(pick('Indique o seu nome.', 'Enter your name.'));
      return;
    }
    if (!/^[0-9 +\-().]{5,30}$/.test(trimmedPhone)) {
      setFormError(
        pick(
          'Indique um telefone válido (5 a 30 caracteres).',
          'Enter a valid phone number (5 to 30 characters).',
        ),
      );
      return;
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmedEmail) || trimmedEmail.length > 254) {
      setFormError(
        pick('Indique um email válido.', 'Enter a valid email address.'),
      );
      return;
    }
    if (!selectedSlot) {
      setFormError(pick('Escolha uma hora de recolha.', 'Choose a pickup time.'));
      return;
    }
    setSubmitting(true);
    try {
      const fingerprint = cartFingerprint(cart.cart);
      const submissionId = getSubmissionId(restaurantId, fingerprint);
      const order = await submitTakeawayOrder(restaurantId, {
        submission_id: submissionId,
        customer_name: trimmedName,
        customer_phone: trimmedPhone,
        customer_email: trimmedEmail,
        pickup_at: selectedSlot,
        notes: notes.trim(),
        items: items.map((item) => ({
          product_id: item.product_id,
          quantity: item.quantity,
          course: item.station === 'bar' ? 'drink' : 'main',
          notes: item.notes,
          modifier_option_ids: item.modifiers.map((m) => m.option_id),
        })),
      });
      cart.clear();
      clearSubmissionId(restaurantId);
      navigate(`/order/${encodeURIComponent(order.reference)}`, { replace: true });
    } catch (err) {
      if (err instanceof ApiError) {
        setFormError(err.status === 0 ? t('networkError') : err.message);
        if (err.status === 409) void loadSlots();
      } else {
        setFormError(t('networkError'));
      }
    } finally {
      setSubmitting(false);
    }
  }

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
        <ErrorBlock message={error || t('loadError')} onRetry={() => void loadRestaurant()} />
      </main>
    );
  }

  if (items.length === 0) {
    return (
      <main className="mx-auto w-full max-w-4xl px-4 py-8 sm:px-6">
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
      </main>
    );
  }

  if (!restaurant.takeaway_enabled) {
    return (
      <main className="mx-auto w-full max-w-4xl px-4 py-8 sm:px-6">
        <ErrorBlock message={t('takeawayUnavailable')} />
      </main>
    );
  }

  return (
    <main className="mx-auto w-full max-w-4xl px-4 py-6 sm:px-6 sm:py-8">
      <Link
        to={`/restaurants/${encodeURIComponent(restaurant.id)}/cart`}
        className="text-sm font-semibold text-action no-underline"
      >
        ← {t('cart')}
      </Link>
      <h1 className="mt-3 font-display text-3xl leading-tight text-navy sm:text-4xl">
        {t('checkout')}
      </h1>
      <p className="mt-1 text-sm text-muted">{restaurant.name}</p>
      {takeawayPause ? (
        <p className="mt-4 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm text-warning">
          {t('takeawayPausedNotice')}
          {servicePauseReason(takeawayPause, lang) ? ` ${servicePauseReason(takeawayPause, lang)}` : ''}
        </p>
      ) : null}

      <form onSubmit={(event) => void submit(event)} className="mt-5 grid gap-5 lg:grid-cols-[1fr_320px]">
        <div className="space-y-4">
          <Card>
            <h2 className="font-display text-xl text-navy">{t('pickupTime')}</h2>
            <p className="mt-1 text-sm text-muted">{t('pickupHelp')}</p>

            <div className="mt-3 flex gap-2 overflow-x-auto pb-1" role="tablist" aria-label={t('pickupDate')}>
              {dates.map((d) => (
                <button
                  key={d}
                  type="button"
                  onClick={() => setDate(d)}
                  aria-pressed={d === date}
                  className={`min-h-10 shrink-0 rounded-xl px-3 text-xs font-semibold ${
                    d === date
                      ? 'bg-navy text-white'
                      : 'border border-line bg-white text-navy hover:bg-page'
                  }`}
                >
                  {formatDateLabel(d, lang, restaurant.timezone)}
                </button>
              ))}
            </div>

            {slotsLoading ? (
              <p className="mt-3 text-sm text-muted">{t('loading')}</p>
            ) : slotsError ? (
              <div className="mt-3">
                <ErrorBlock message={slotsError} onRetry={() => void loadSlots()} />
              </div>
            ) : slots.length === 0 ? (
              <p className="mt-3 rounded-lg bg-page px-3 py-2 text-sm text-muted">{t('noSlots')}</p>
            ) : (
              <div className="mt-3 grid grid-cols-3 gap-2 sm:grid-cols-5">
                {slots.map((slot) => {
                  const active = selectedSlot === slot.pickup_at;
                  return (
                    <button
                      key={slot.pickup_at}
                      type="button"
                      disabled={!slot.available}
                      aria-pressed={active}
                      onClick={() => {
                        setSelectedSlot(slot.pickup_at);
                        setFormError('');
                      }}
                      className={`min-h-11 rounded-xl border px-2 text-sm font-semibold ${
                        active
                          ? 'border-action bg-action text-white'
                          : slot.available
                            ? 'border-line bg-white text-navy hover:border-action'
                            : 'border-line bg-page text-muted-light'
                      }`}
                    >
                      <span className="block">{slot.label}</span>
                      {!slot.available ? (
                        <span className="block text-[10px] font-medium">{t('slotFull')}</span>
                      ) : null}
                    </button>
                  );
                })}
              </div>
            )}
          </Card>

          <Card>
            <h2 className="font-display text-xl text-navy">{t('yourDetails')}</h2>
            <div className="mt-3 space-y-3">
              <div>
                <label htmlFor="checkout-name" className="mb-1 block text-sm font-medium text-navy">
                  {t('name')}
                </label>
                <input
                  id="checkout-name"
                  value={name}
                  onChange={(event) => setName(event.target.value)}
                  maxLength={120}
                  autoComplete="name"
                  className="min-h-11 w-full rounded-xl border border-line px-3 text-sm text-navy"
                  required
                />
              </div>
              <div>
                <label htmlFor="checkout-phone" className="mb-1 block text-sm font-medium text-navy">
                  {t('phoneNumber')}
                </label>
                <input
                  id="checkout-phone"
                  value={phone}
                  onChange={(event) => setPhone(event.target.value)}
                  maxLength={30}
                  inputMode="tel"
                  autoComplete="tel"
                  className="min-h-11 w-full rounded-xl border border-line px-3 text-sm text-navy"
                  required
                />
              </div>
              <div>
                <label htmlFor="checkout-email" className="mb-1 block text-sm font-medium text-navy">
                  {t('email')}
                </label>
                <input
                  id="checkout-email"
                  type="email"
                  value={email}
                  onChange={(event) => setEmail(event.target.value)}
                  maxLength={254}
                  autoComplete="email"
                  className="min-h-11 w-full rounded-xl border border-line px-3 text-sm text-navy"
                  required
                />
              </div>
              <div>
                <label htmlFor="checkout-notes" className="mb-1 block text-sm font-medium text-navy">
                  {t('orderNotes')}
                </label>
                <textarea
                  id="checkout-notes"
                  value={notes}
                  onChange={(event) => setNotes(event.target.value)}
                  maxLength={500}
                  rows={2}
                  className="w-full rounded-xl border border-line px-3 py-2 text-sm text-navy"
                />
              </div>
            </div>
          </Card>
        </div>

        <aside className="space-y-4 lg:sticky lg:top-20 lg:self-start">
          <Card>
            <h2 className="font-display text-xl text-navy">{t('orderSummary')}</h2>
            <ul className="mt-3 space-y-2">
              {items.map((item: CartItem) => (
                <li key={item.key} className="text-sm">
                  <div className="flex justify-between gap-3">
                    <span className="font-medium text-navy">
                      {item.quantity}× {pick(item.name_pt, item.name_en)}
                    </span>
                    <span className="shrink-0 font-semibold text-navy">
                      {formatMoney(cartItemTotal(item), currency, lang)}
                    </span>
                  </div>
                  {item.modifiers.length > 0 ? (
                    <p className="text-xs text-muted">
                      {item.modifiers.map((m) => pick(m.name_pt, m.name_en)).join(', ')}
                    </p>
                  ) : null}
                  {item.notes ? <p className="text-xs text-muted-light">{item.notes}</p> : null}
                </li>
              ))}
            </ul>
            <div className="mt-3 flex justify-between border-t border-line pt-3 text-sm">
              <span className="text-muted">{t('subtotal')}</span>
              <span className="font-semibold text-navy">{formatMoney(subtotal, currency, lang)}</span>
            </div>
            <div className="mt-1 flex justify-between text-base">
              <span className="font-bold text-navy">{t('total')}</span>
              <span className="font-bold text-navy">{formatMoney(subtotal, currency, lang)}</span>
            </div>
            {selectedSlot ? (
              <p className="mt-3 text-xs text-muted">
                {t('pickupAt')}:{' '}
                <span className="font-semibold text-navy">
                  {formatDateLabel(date, lang, restaurant.timezone)} ·{' '}
                  {formatTime(selectedSlot, restaurant.timezone, lang)}
                </span>
              </p>
            ) : null}
          </Card>

          <div className="rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm font-medium text-action">
            {t('payAtRestaurant')}
          </div>
          <p className="text-xs leading-relaxed text-muted">
            {restaurant.customer_orders_require_approval ? t('approvalNotice') : t('autoAcceptNotice')}
          </p>

          {formError ? (
            <p className="rounded-xl bg-[#FEF2F2] px-3 py-2 text-sm text-danger" role="alert">
              {formError}
            </p>
          ) : null}

          <button
            type="submit"
            disabled={submitting || !!takeawayPause}
            className="inline-flex min-h-12 w-full items-center justify-center rounded-full bg-action px-4 text-sm font-semibold text-white hover:bg-action-dark disabled:cursor-not-allowed disabled:bg-[#D7C7B2]"
          >
            {submitting ? t('submitting') : t('placeOrder')}
          </button>
        </aside>
      </form>
    </main>
  );
}
