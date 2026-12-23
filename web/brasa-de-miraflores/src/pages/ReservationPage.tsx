import { useCallback, useEffect, useState, type FormEvent } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { Card, ErrorBlock, LoadingBlock } from '../components/ui';
import {
  ApiError,
  createPublicReservation,
  getPublicRestaurant,
  getReservationAvailability,
} from '../lib/api';
import { addDays, formatDateLabel, todayInTimezone } from '../lib/format';
import { activeServicePause, servicePauseReason, useNow } from '../lib/hours';
import { useI18n } from '../lib/i18n';
import type { PublicRestaurant, ReservationAvailability } from '../types';

export function ReservationPage() {
  const { restaurantId = '' } = useParams();
  const navigate = useNavigate();
  const { t, lang, pick } = useI18n();
  const [restaurant, setRestaurant] = useState<PublicRestaurant | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [date, setDate] = useState('');
  const [partySize, setPartySize] = useState(2);
  const [availability, setAvailability] = useState<ReservationAvailability | null>(null);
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

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const rest = await getPublicRestaurant(restaurantId);
      setRestaurant(rest);
      const minParty = Math.max(1, rest.reservation_min_party_size || 1);
      const maxParty = Math.max(minParty, rest.reservation_max_party_size || 20);
      setPartySize(Math.min(Math.max(2, minParty), maxParty));
      setDate(todayInTimezone(rest.timezone));
    } catch (err) {
      setError(err instanceof ApiError && err.status === 0 ? t('networkError') : t('loadError'));
    } finally {
      setLoading(false);
    }
  }, [restaurantId, t]);

  useEffect(() => {
    void load();
  }, [load]);

  const loadAvailability = useCallback(async () => {
    if (!restaurant || !date || !restaurant.reservations_enabled) return;
    setSlotsLoading(true);
    setSlotsError('');
    setSelectedSlot('');
    try {
      const data = await getReservationAvailability(restaurant.id, date, partySize);
      setAvailability(data);
    } catch (err) {
      setAvailability(null);
      setSlotsError(err instanceof ApiError && err.status === 0 ? t('networkError') : t('loadError'));
    } finally {
      setSlotsLoading(false);
    }
  }, [restaurant, date, partySize, t]);

  useEffect(() => {
    void loadAvailability();
  }, [loadAvailability]);

  if (loading) {
    return (
      <main className="mx-auto w-full max-w-2xl px-4 py-8 sm:px-6">
        <LoadingBlock />
      </main>
    );
  }

  if (error || !restaurant) {
    return (
      <main className="mx-auto w-full max-w-2xl px-4 py-8 sm:px-6">
        <ErrorBlock message={error || t('loadError')} onRetry={() => void load()} />
      </main>
    );
  }

  if (!restaurant.reservations_enabled) {
    return (
      <main className="mx-auto w-full max-w-2xl px-4 py-8 sm:px-6">
        <Link
          to={`/restaurants/${encodeURIComponent(restaurant.id)}`}
          className="text-sm font-semibold text-action no-underline"
        >
          ← {restaurant.name}
        </Link>
        <Card className="mt-4">
          <h1 className="text-xl font-bold text-navy">{t('bookTable')}</h1>
          <p className="mt-2 text-sm text-muted">{t('reservationUnavailable')}</p>
          <p className="mt-1 text-sm text-muted">{t('reservationUnavailableHint')}</p>
          {restaurant.phone ? (
            <a
              href={`tel:${restaurant.phone}`}
              className="mt-4 inline-flex min-h-10 items-center rounded-xl bg-action px-4 text-sm font-semibold text-white no-underline hover:bg-action-dark"
            >
              {pick('Ligar', 'Call')} {restaurant.phone}
            </a>
          ) : null}
        </Card>
      </main>
    );
  }

  const today = todayInTimezone(restaurant.timezone);
  const maxDate = addDays(today, restaurant.reservation_max_ahead_days || 30);
  const minParty = Math.max(1, restaurant.reservation_min_party_size || 1);
  const maxParty = Math.max(minParty, restaurant.reservation_max_party_size || 20);
  const slots = availability?.slots ?? [];
  const reservationPause = activeServicePause(restaurant, 'reservation', now);

  async function submit(event: FormEvent) {
    event.preventDefault();
    if (submitting || !restaurant) return;
    setFormError('');
    if (reservationPause) {
      setFormError(t('reservationPausedNotice'));
      return;
    }
    const trimmedName = name.trim();
    const trimmedPhone = phone.trim();
    const trimmedEmail = email.trim();
    if (!trimmedName) {
      setFormError(t('reservationNameRequired'));
      return;
    }
    if (!/^[0-9 +\-().]{5,40}$/.test(trimmedPhone)) {
      setFormError(t('reservationPhoneRequired'));
      return;
    }
    if (trimmedEmail && !trimmedEmail.includes('@')) {
      setFormError(pick('Indique um email válido.', 'Enter a valid email address.'));
      return;
    }
    if (!selectedSlot) {
      setFormError(t('reservationSlotRequired'));
      return;
    }
    if (partySize < minParty || partySize > maxParty) {
      setFormError(
        pick(
          `O número de pessoas deve estar entre ${minParty} e ${maxParty}.`,
          `Party size must be between ${minParty} and ${maxParty}.`,
        ),
      );
      return;
    }
    setSubmitting(true);
    try {
      const reservation = await createPublicReservation(restaurant.id, {
        customer_name: trimmedName,
        phone: trimmedPhone,
        email: trimmedEmail,
        party_size: partySize,
        starts_at: selectedSlot,
        notes: notes.trim(),
      });
      navigate(`/reservation/${encodeURIComponent(reservation.cancel_token ?? '')}`, {
        replace: true,
      });
    } catch (err) {
      if (err instanceof ApiError) {
        setFormError(err.status === 0 ? t('networkError') : err.message);
        if (err.status === 409) void loadAvailability();
      } else {
        setFormError(t('networkError'));
      }
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <main className="mx-auto w-full max-w-2xl px-4 py-6 sm:px-6 sm:py-8">
      <Link
        to={`/restaurants/${encodeURIComponent(restaurant.id)}`}
        className="text-sm font-semibold text-action no-underline"
      >
        ← {restaurant.name}
      </Link>
      <h1 className="mt-3 text-2xl font-bold tracking-tight text-navy sm:text-3xl">
        {t('bookTable')}
      </h1>
      <p className="mt-2 text-sm text-muted">{t('reservationSubtitle')}</p>
      {reservationPause ? (
        <p className="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {t('reservationPausedNotice')}
          {servicePauseReason(reservationPause, lang) ? ` ${servicePauseReason(reservationPause, lang)}` : ''}
        </p>
      ) : null}

      <Card className="mt-5">
        <div className="grid gap-4 sm:grid-cols-2">
          <label className="block text-sm font-medium text-navy">
            {t('reservationDate')}
            <input
              type="date"
              value={date}
              min={today}
              max={maxDate}
              onChange={(event) => setDate(event.target.value)}
              className="mt-1 min-h-11 w-full rounded-xl border border-line px-3 text-base text-navy outline-none focus:border-action"
            />
          </label>
          <label className="block text-sm font-medium text-navy">
            {t('reservationPartySize')}
            <input
              type="number"
              inputMode="numeric"
              min={minParty}
              max={maxParty}
              value={partySize}
              onChange={(event) => setPartySize(Math.max(minParty, Number(event.target.value) || minParty))}
              className="mt-1 min-h-11 w-full rounded-xl border border-line px-3 text-base text-navy outline-none focus:border-action"
            />
          </label>
        </div>

        <div className="mt-5">
          <h2 className="text-sm font-semibold text-navy">{t('reservationSlots')}</h2>
          {date ? (
            <p className="mt-1 text-xs text-muted">{formatDateLabel(date, lang, restaurant.timezone)}</p>
          ) : null}
          {slotsLoading ? <p className="mt-3 text-sm text-muted">{t('reservationLoadingSlots')}</p> : null}
          {!slotsLoading && slotsError ? (
            <div className="mt-3">
              <ErrorBlock message={slotsError} onRetry={() => void loadAvailability()} />
            </div>
          ) : null}
          {!slotsLoading && !slotsError && slots.length === 0 ? (
            <p className="mt-3 rounded-xl border border-dashed border-line bg-page/60 px-4 py-4 text-sm text-muted">
              {t('reservationNoSlots')}
            </p>
          ) : null}
          {!slotsLoading && !slotsError && slots.length > 0 ? (
            <div className="mt-3 grid grid-cols-3 gap-2 sm:grid-cols-4">
              {slots.map((slot) => {
                const active = selectedSlot === slot.starts_at;
                return (
                  <button
                    key={slot.starts_at}
                    type="button"
                    disabled={!slot.available}
                    aria-pressed={active}
                    onClick={() => setSelectedSlot(slot.starts_at)}
                    className={`min-h-11 rounded-xl border px-2 text-sm font-semibold transition ${
                      active
                        ? 'border-action bg-action text-white'
                        : slot.available
                          ? 'border-line bg-white text-navy hover:border-action hover:text-action'
                          : 'cursor-not-allowed border-line bg-page text-muted-light line-through'
                    }`}
                  >
                    {slot.label}
                  </button>
                );
              })}
            </div>
          ) : null}
        </div>
      </Card>

      <Card className="mt-4">
        <form onSubmit={submit} className="space-y-4">
          <div className="grid gap-4 sm:grid-cols-2">
            <label className="block text-sm font-medium text-navy">
              {t('reservationName')}
              <input
                type="text"
                autoComplete="name"
                value={name}
                onChange={(event) => setName(event.target.value)}
                maxLength={120}
                className="mt-1 min-h-11 w-full rounded-xl border border-line px-3 text-base text-navy outline-none focus:border-action"
              />
            </label>
            <label className="block text-sm font-medium text-navy">
              {t('reservationPhone')}
              <input
                type="tel"
                autoComplete="tel"
                value={phone}
                onChange={(event) => setPhone(event.target.value)}
                maxLength={40}
                className="mt-1 min-h-11 w-full rounded-xl border border-line px-3 text-base text-navy outline-none focus:border-action"
              />
            </label>
          </div>
          <label className="block text-sm font-medium text-navy">
            {t('reservationEmail')}
            <input
              type="email"
              autoComplete="email"
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              maxLength={160}
              className="mt-1 min-h-11 w-full rounded-xl border border-line px-3 text-base text-navy outline-none focus:border-action"
            />
          </label>
          <label className="block text-sm font-medium text-navy">
            {t('reservationNotes')}
            <textarea
              value={notes}
              onChange={(event) => setNotes(event.target.value)}
              rows={3}
              maxLength={500}
              className="mt-1 w-full rounded-xl border border-line px-3 py-2 text-base text-navy outline-none focus:border-action"
            />
          </label>
          {formError ? (
            <p className="rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-sm text-danger" role="alert">
              {formError}
            </p>
          ) : null}
          <button
            type="submit"
            disabled={submitting || !selectedSlot || !!reservationPause}
            className="inline-flex min-h-12 w-full items-center justify-center rounded-xl bg-action px-4 text-base font-semibold text-white transition hover:bg-action-dark disabled:cursor-not-allowed disabled:opacity-60"
          >
            {submitting ? t('reservationSubmitting') : t('reservationSubmit')}
          </button>
          {!selectedSlot ? (
            <p className="text-center text-xs text-muted">{t('reservationSlotRequired')}</p>
          ) : null}
        </form>
      </Card>
    </main>
  );
}
