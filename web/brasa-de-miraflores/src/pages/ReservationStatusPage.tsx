import { useCallback, useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { Card, ErrorBlock, LoadingBlock } from '../components/ui';
import {
  ApiError,
  cancelPublicReservation,
  getPublicReservation,
} from '../lib/api';
import { formatDateTime } from '../lib/format';
import { useI18n } from '../lib/i18n';
import type { PublicReservation, ReservationStatus } from '../types';

const STATUS_STYLES: Record<ReservationStatus, string> = {
  pending: 'bg-amber-100 text-warning',
  confirmed: 'bg-green-100 text-success',
  seated: 'bg-blue-100 text-action',
  completed: 'bg-page text-muted',
  cancelled: 'bg-red-100 text-danger',
  no_show: 'bg-red-100 text-danger',
};

export function ReservationStatusPage() {
  const { token = '' } = useParams();
  const { t, lang } = useI18n();
  const [reservation, setReservation] = useState<PublicReservation | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [cancelling, setCancelling] = useState(false);
  const [cancelError, setCancelError] = useState('');

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      setReservation(await getPublicReservation(token));
    } catch (err) {
      setError(
        err instanceof ApiError && err.status === 404 ? t('reservationUnavailable') : t('loadError'),
      );
    } finally {
      setLoading(false);
    }
  }, [token, t]);

  useEffect(() => {
    void load();
  }, [load]);

  async function cancel() {
    if (!reservation || cancelling) return;
    setCancelling(true);
    setCancelError('');
    try {
      setReservation(await cancelPublicReservation(token));
    } catch (err) {
      setCancelError(
        err instanceof ApiError && err.status === 0
          ? t('networkError')
          : err instanceof ApiError
            ? err.message
            : t('reservationCancelError'),
      );
    } finally {
      setCancelling(false);
    }
  }

  if (loading) {
    return (
      <main className="mx-auto w-full max-w-2xl px-4 py-8 sm:px-6">
        <LoadingBlock />
      </main>
    );
  }

  if (error || !reservation) {
    return (
      <main className="mx-auto w-full max-w-2xl px-4 py-8 sm:px-6">
        <ErrorBlock message={error || t('loadError')} onRetry={() => void load()} />
      </main>
    );
  }

  const statusKey: Record<ReservationStatus, Parameters<typeof t>[0]> = {
    pending: 'reservationStatusPending',
    confirmed: 'reservationStatusConfirmed',
    seated: 'reservationStatusSeated',
    completed: 'reservationStatusCompleted',
    cancelled: 'reservationStatusCancelled',
    no_show: 'reservationStatusNoShow',
  };
  const titleKey = ({
    pending: 'reservationPendingTitle',
    confirmed: 'reservationConfirmedTitle',
    seated: 'reservationSeatedTitle',
    completed: 'reservationCompletedTitle',
    cancelled: 'reservationCancelledTitle',
    no_show: 'reservationNoShowTitle',
  } as const)[reservation.status];
  const hintKey = ({
    pending: 'reservationPendingHint',
    confirmed: 'reservationConfirmedHint',
    seated: 'reservationSeatedHint',
    completed: 'reservationCompletedHint',
    cancelled: 'reservationCancelledHint',
    no_show: 'reservationNoShowHint',
  } as const)[reservation.status];
  const canCancel = reservation.status === 'pending' || reservation.status === 'confirmed';

  return (
    <main className="mx-auto w-full max-w-2xl px-4 py-6 sm:px-6 sm:py-8">
      <Link
        to={`/restaurants/${encodeURIComponent(reservation.restaurant_id)}`}
        className="text-sm font-semibold text-action no-underline"
      >
        ← {t('reservationBackToRestaurant')}
      </Link>
      <Card className="mt-4">
        <p className="text-xs font-semibold uppercase tracking-widest text-action">
          {reservation.restaurant_name}
        </p>
        <div className="mt-2 flex flex-wrap items-center justify-between gap-2">
          <h1 className="text-2xl font-bold tracking-tight text-navy">{t(titleKey)}</h1>
          <span
            className={`inline-flex rounded-full px-2.5 py-1 text-xs font-semibold ${STATUS_STYLES[reservation.status]}`}
          >
            {t(statusKey[reservation.status])}
          </span>
        </div>
        <p className="mt-2 text-sm text-muted">{t(hintKey)}</p>

        <dl className="mt-5 space-y-2 text-sm">
          <div className="flex justify-between gap-4">
            <dt className="text-muted">{t('reservationReference')}</dt>
            <dd className="font-mono font-semibold text-navy">{reservation.reference}</dd>
          </div>
          <div className="flex justify-between gap-4">
            <dt className="text-muted">{t('reservationDate')}</dt>
            <dd className="text-right font-medium text-navy">
              {formatDateTime(reservation.starts_at, reservation.restaurant_timezone, lang)}
            </dd>
          </div>
          <div className="flex justify-between gap-4">
            <dt className="text-muted">{t('reservationPartySize')}</dt>
            <dd className="font-medium text-navy">
              {reservation.party_size} {t('reservationGuests')}
            </dd>
          </div>
          {reservation.table_label && reservation.status !== 'cancelled' && reservation.status !== 'no_show' ? (
            <div className="flex justify-between gap-4">
              <dt className="text-muted">{t('reservationTable')}</dt>
              <dd className="font-medium text-navy">{reservation.table_label}</dd>
            </div>
          ) : null}
          <div className="flex justify-between gap-4">
            <dt className="text-muted">{t('reservationName')}</dt>
            <dd className="font-medium text-navy">{reservation.customer_name}</dd>
          </div>
          {reservation.phone ? (
            <div className="flex justify-between gap-4">
              <dt className="text-muted">{t('reservationPhone')}</dt>
              <dd className="font-medium text-navy">{reservation.phone}</dd>
            </div>
          ) : null}
          {reservation.notes ? (
            <div className="flex justify-between gap-4">
              <dt className="text-muted">{t('reservationNotes')}</dt>
              <dd className="max-w-[60%] text-right font-medium text-navy">{reservation.notes}</dd>
            </div>
          ) : null}
          {reservation.cancellation_reason ? (
            <div className="rounded-xl border border-line bg-page/60 px-3 py-2 text-sm text-muted">
              {reservation.cancellation_reason}
            </div>
          ) : null}
        </dl>

        {cancelError ? (
          <p className="mt-4 rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-sm text-danger" role="alert">
            {cancelError}
          </p>
        ) : null}
        {canCancel ? (
          <button
            type="button"
            onClick={() => void cancel()}
            disabled={cancelling}
            className="mt-5 inline-flex min-h-11 w-full items-center justify-center rounded-xl border border-red-200 bg-white px-4 text-sm font-semibold text-danger transition hover:bg-red-50 disabled:opacity-60"
          >
            {cancelling ? t('reservationCancelling') : t('reservationCancel')}
          </button>
        ) : null}
      </Card>
    </main>
  );
}
