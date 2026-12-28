import { useCallback, useEffect, useRef, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { Card, EmptyState, ErrorBlock, LoadingBlock } from '../components/ui';
import { ApiError, getPublicOrder } from '../lib/api';
import { formatDateTime, formatMoney, formatTime } from '../lib/format';
import { useI18n } from '../lib/i18n';
import type { CustomerOrderStatus, PublicOrder } from '../types';

const STEPS: CustomerOrderStatus[] = ['received', 'accepted', 'preparing', 'ready', 'collected'];
const TERMINAL: CustomerOrderStatus[] = ['collected', 'rejected', 'cancelled', 'no_show'];

export function TrackingPage() {
  const { reference = '' } = useParams();
  const { t, lang, pick } = useI18n();
  const [order, setOrder] = useState<PublicOrder | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [refreshWarning, setRefreshWarning] = useState(false);
  const [reloadKey, setReloadKey] = useState(0);
  const loadedRef = useRef(false);

  const retry = useCallback(() => {
    loadedRef.current = false;
    setLoading(true);
    setError('');
    setRefreshWarning(false);
    setReloadKey((k) => k + 1);
  }, []);

  useEffect(() => {
    let cancelled = false;
    let timer: ReturnType<typeof setTimeout> | undefined;
    let stopped = false;
    let inFlight = false;
    let pending = false;

    const hidden = () =>
      typeof document !== 'undefined' && document.visibilityState === 'hidden';

    function schedule() {
      if (cancelled || stopped || inFlight || hidden()) return;
      if (timer) clearTimeout(timer);
      timer = setTimeout(() => {
        timer = undefined;
        void tick();
      }, 5000);
    }

    async function tick() {
      if (cancelled || stopped) return;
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
        const data = await getPublicOrder(reference);
        if (cancelled) return;
        loadedRef.current = true;
        setOrder(data);
        setError('');
        setRefreshWarning(false);
        setLoading(false);
        if (TERMINAL.includes(data.status)) {
          stopped = true;
        }
      } catch (err) {
        if (cancelled) return;
        if (!loadedRef.current) {
          setError(
            err instanceof ApiError && err.status === 0
              ? t('networkError')
              : err instanceof ApiError && err.status === 404
                ? t('orderNotFound')
                : t('loadError'),
          );
          setLoading(false);
          stopped = true;
        } else {
          setRefreshWarning(true);
        }
      } finally {
        inFlight = false;
      }
      if (cancelled || stopped) return;
      if (pending) {
        pending = false;
        void tick();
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
      void tick();
    }

    void tick();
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
  }, [reference, reloadKey, t]);

  if (loading) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-8 sm:px-6">
        <LoadingBlock />
      </main>
    );
  }

  if (error && !order) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-8 sm:px-6">
        {error === t('orderNotFound') ? (
          <EmptyState
            title={t('orderNotFound')}
            description={t('orderNotFoundHint')}
            action={
              <Link to="/" className="text-sm font-semibold text-action no-underline">
                {t('backToRestaurants')}
              </Link>
            }
          />
        ) : (
          <ErrorBlock message={error} onRetry={retry} />
        )}
      </main>
    );
  }

  if (!order) return null;

  const timezone = order.restaurant_timezone || 'UTC';
  const rejected = order.status === 'rejected' || order.status === 'cancelled';
  const noShow = order.status === 'no_show' || order.no_show === true;
  const currentIndex = STEPS.indexOf(order.status);

  const statusLabel: Record<CustomerOrderStatus, string> = {
    received: t('statusReceived'),
    accepted: t('statusAccepted'),
    preparing: t('statusPreparing'),
    ready: t('statusReady'),
    collected: t('statusCollected'),
    rejected: t('statusRejected'),
    cancelled: t('statusCancelled'),
    no_show: t('statusNoShow'),
  };

  return (
    <main className="mx-auto w-full max-w-3xl px-4 py-6 sm:px-6 sm:py-8">
      <Link to="/" className="text-sm font-semibold text-action no-underline">
        ← {t('backToRestaurants')}
      </Link>

      <div className="mt-3 flex flex-wrap items-start justify-between gap-3">
        <div>
          <p className="text-xs font-semibold uppercase tracking-widest text-action">
            {t('orderTracking')}
          </p>
          <h1 className="mt-1 font-display text-3xl leading-tight text-navy sm:text-4xl">
            {order.restaurant_name}
          </h1>
          <p className="mt-1 text-sm text-muted">
            {t('reference')}: <span className="font-mono font-semibold text-navy">{order.reference}</span>
          </p>
        </div>
        <span
          data-testid="order-status"
          className={`rounded-full px-3 py-1.5 text-sm font-semibold ${
            order.status === 'ready'
              ? 'bg-[#EAF2E4] text-success'
              : rejected || noShow
                ? 'bg-[#FEE2E2] text-danger'
                : order.status === 'collected'
                  ? 'bg-[#EAF2E4] text-success'
                  : 'bg-[#FDE8D2] text-action'
          }`}
        >
          {statusLabel[order.status] ?? order.status}
        </span>
      </div>

      <Card className="mt-5">
        {rejected || noShow ? (
          <div className="rounded-xl border border-[#FECACA] bg-[#FEF2F2] p-4">
            <p className="font-semibold text-danger">
              {noShow ? t('statusNoShow') : statusLabel[order.status]}
            </p>
            {noShow ? (
              <p className="mt-1 text-sm text-danger">
                {pick(
                  'O pedido não foi recolhido no horário previsto. Contacte o restaurante.',
                  'The order was not collected within the pickup window. Please contact the restaurant.',
                )}
              </p>
            ) : null}
            {order.rejection_reason ? (
              <p className="mt-1 text-sm text-danger">
                {t('rejectedReason')}: {order.rejection_reason}
              </p>
            ) : null}
          </div>
        ) : (
          <ol className="flex gap-2 overflow-x-auto pb-1" aria-label={t('orderTracking')}>
            {STEPS.map((step, idx) => {
              const done = currentIndex >= idx;
              const current = currentIndex === idx;
              return (
                <li key={step} className="flex min-w-0 flex-1 flex-col items-center text-center">
                  <span
                    className={`flex h-8 w-8 items-center justify-center rounded-full text-xs font-bold ${
                      done
                        ? 'bg-action text-white'
                        : 'border-2 border-line bg-white text-muted-light'
                    } ${current ? 'ring-4 ring-[#FDE8D2]' : ''}`}
                    aria-current={current ? 'step' : undefined}
                  >
                    {done ? '✓' : idx + 1}
                  </span>
                  <span
                    className={`mt-1.5 text-[11px] leading-tight sm:text-xs ${
                      done ? 'font-semibold text-navy' : 'text-muted-light'
                    }`}
                  >
                    {statusLabel[step]}
                  </span>
                </li>
              );
            })}
          </ol>
        )}
        {!rejected && !noShow && order.status !== 'collected' ? (
          <p className="mt-3 text-center text-xs text-muted">{t('trackingHelp')}</p>
        ) : null}
        {refreshWarning ? (
          <p className="mt-3 rounded-lg bg-[#FFF4E8] px-3 py-2 text-center text-xs text-warning">
            {t('pollingPaused')}
          </p>
        ) : null}
      </Card>

      <div className="mt-4 grid gap-4 sm:grid-cols-2">
        <Card>
          <h2 className="font-display text-xl text-navy">{t('orderDetails')}</h2>
          <dl className="mt-3 space-y-2 text-sm">
            {order.pickup_number !== null ? (
              <div className="flex justify-between gap-3">
                <dt className="text-muted">{t('pickupNumber')}</dt>
                <dd className="font-bold text-navy">#{order.pickup_number}</dd>
              </div>
            ) : null}
            {order.estimated_pickup_at && order.status !== 'collected' ? (
              <div className="flex justify-between gap-3">
                <dt className="text-muted">{t('estimatedReadyTime')}</dt>
                <dd className="text-right font-semibold text-navy">
                  {formatTime(order.estimated_pickup_at, timezone, lang)}
                </dd>
              </div>
            ) : null}
            {order.pickup_at ? (
              <>
                <div className="flex justify-between gap-3">
                  <dt className="text-muted">{t('pickupAt')}</dt>
                  <dd className="text-right font-semibold text-navy">
                    {formatDateTime(order.pickup_at, timezone, lang)}
                  </dd>
                </div>
                <div className="flex justify-between gap-3">
                  <dt className="text-muted">{t('pickupTime')}</dt>
                  <dd className="font-semibold text-navy">
                    {formatTime(order.pickup_at, timezone, lang)}
                  </dd>
                </div>
              </>
            ) : null}
            <div className="flex justify-between gap-3">
              <dt className="text-muted">{t('name')}</dt>
              <dd className="text-right font-medium text-navy">{order.customer_name}</dd>
            </div>
            <div className="flex justify-between gap-3">
              <dt className="text-muted">{t('date')}</dt>
              <dd className="text-right text-muted">
                {formatDateTime(order.created_at, timezone, lang)}
              </dd>
            </div>
          </dl>
          {order.notes ? (
            <p className="mt-3 rounded-lg bg-page px-3 py-2 text-xs text-muted">
              <span className="font-semibold">{t('notes')}: </span>
              {order.notes}
            </p>
          ) : null}
        </Card>

        <Card>
          <h2 className="font-display text-xl text-navy">{t('orderSummary')}</h2>
          <ul className="mt-3 space-y-2">
            {order.items.map((item) => (
              <li key={item.id} className="text-sm">
                <div className="flex justify-between gap-3">
                  <span className="font-medium text-navy">
                    {item.quantity}× {pick(item.name_pt, item.name_en)}
                  </span>
                  <span className="shrink-0 font-semibold text-navy">
                    {formatMoney(item.line_total_cents, order.currency, lang)}
                  </span>
                </div>
                {item.modifiers.length > 0 ? (
                  <p className="text-xs text-muted">
                    {item.modifiers.map((m) => pick(m.option_name_pt, m.option_name_en)).join(', ')}
                  </p>
                ) : null}
                {item.notes ? <p className="text-xs text-muted-light">{item.notes}</p> : null}
              </li>
            ))}
          </ul>
          <div className="mt-3 flex justify-between border-t border-line pt-3 text-base">
            <span className="font-bold text-navy">{t('total')}</span>
            <span className="font-bold text-navy">
              {formatMoney(order.total_cents, order.currency, lang)}
            </span>
          </div>
          <p className="mt-3 rounded-lg bg-[#FFF4E8] px-3 py-2 text-xs font-medium text-action">
            {t('payAtRestaurant')}
          </p>
        </Card>
      </div>
    </main>
  );
}
