import { useCallback, useEffect, useRef, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { Card, ErrorBlock, LoadingBlock } from '../components/ui';
import {
  ApiError,
  getPublicQRSession,
  publicSessionSocketUrl,
  requestPublicQRBill,
} from '../lib/api';
import { formatMoney } from '../lib/format';
import { useI18n } from '../lib/i18n';
import type { PublicOrder, PublicQRSession } from '../types';

export function QrSessionPage() {
  const { sessionId = '' } = useParams();
  const [searchParams] = useSearchParams();
  const tableToken = (searchParams.get('table') ?? '').trim();
  const placed = searchParams.get('placed') ?? '';
  const { t, lang, pick } = useI18n();

  const [session, setSession] = useState<PublicQRSession | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [refreshWarning, setRefreshWarning] = useState(false);
  const [live, setLive] = useState(false);
  const [requesting, setRequesting] = useState(false);
  const [actionError, setActionError] = useState('');
  const loadedRef = useRef(false);
  const lastEventIdRef = useRef(0);
  const requestSeq = useRef(0);
  const sessionIdRef = useRef(sessionId);
  sessionIdRef.current = sessionId;

  const load = useCallback(async (initial: boolean) => {
    if (!sessionId) return;
    const targetId = sessionId;
    const seq = ++requestSeq.current;
    if (initial) {
      setLoading(true);
      setError('');
    }
    try {
      const data = await getPublicQRSession(targetId);
      if (seq !== requestSeq.current || sessionIdRef.current !== targetId) {
        return;
      }
      loadedRef.current = true;
      setSession(data);
      setError('');
      setRefreshWarning(false);
    } catch (err) {
      if (seq !== requestSeq.current || sessionIdRef.current !== targetId) {
        return;
      }
      if (!loadedRef.current) {
        setError(
          err instanceof ApiError && err.status === 0
            ? t('networkError')
            : err instanceof ApiError && err.status === 404
              ? t('orderNotFound')
              : t('loadError'),
        );
      } else {
        setRefreshWarning(true);
      }
    } finally {
      if (seq === requestSeq.current && sessionIdRef.current === targetId) {
        setLoading(false);
      }
    }
  }, [sessionId, t]);

  useEffect(() => {
    loadedRef.current = false;
    lastEventIdRef.current = 0;
    requestSeq.current += 1;
    void load(true);
    return () => {
      requestSeq.current += 1;
    };
  }, [load]);

  useEffect(() => {
    if (!sessionId) return;
    let cancelled = false;
    let timer: ReturnType<typeof setTimeout> | undefined;
    let inFlight = false;
    let pending = false;
    const interval = live ? 60000 : 5000;

    const hidden = () =>
      typeof document !== 'undefined' && document.visibilityState === 'hidden';

    function schedule() {
      if (cancelled || inFlight || hidden()) return;
      if (timer) clearTimeout(timer);
      timer = setTimeout(() => {
        timer = undefined;
        void poll();
      }, interval);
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
      if (hidden()) return;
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
  }, [live, load, sessionId]);

  useEffect(() => {
    if (!sessionId || typeof WebSocket === 'undefined') return;
    let disposed = false;
    let socket: WebSocket | null = null;
    let reconnectTimer: ReturnType<typeof setTimeout> | undefined;
    let refreshTimer: ReturnType<typeof setTimeout> | undefined;

    const hidden = () =>
      typeof document !== 'undefined' && document.visibilityState === 'hidden';

    function scheduleRefresh() {
      if (disposed || refreshTimer || hidden()) return;
      refreshTimer = setTimeout(() => {
        refreshTimer = undefined;
        if (!disposed) void load(false);
      }, 120);
    }

    function connect() {
      if (disposed) return;
      try {
        socket = new WebSocket(publicSessionSocketUrl(sessionId, lastEventIdRef.current));
      } catch {
        setLive(false);
        reconnectTimer = setTimeout(connect, 2000);
        return;
      }
      socket.onopen = () => {
        if (disposed) return;
        setLive(true);
        // Close the gap between the previous HTTP load and this socket's
        // cursor; the server replays session events after the cursor too.
        void load(false);
      };
      socket.onmessage = (event) => {
        if (disposed) return;
        try {
          const msg = JSON.parse(String(event.data)) as {
            id?: number;
            event?: string;
            type?: string;
          };
          if (typeof msg.id === 'number' && msg.id > 0) {
            if (msg.id <= lastEventIdRef.current) return;
            lastEventIdRef.current = msg.id;
          }
          if (msg.type === 'resync') {
            scheduleRefresh();
            return;
          }
          if (msg.event && msg.event !== 'connected' && msg.event !== 'pong') {
            scheduleRefresh();
          }
        } catch {
          // ignore malformed frames
        }
      };
      socket.onerror = () => {
        if (!disposed) setLive(false);
      };
      socket.onclose = () => {
        if (disposed) return;
        setLive(false);
        reconnectTimer = setTimeout(connect, 2000);
      };
    }

    connect();
    return () => {
      disposed = true;
      setLive(false);
      if (reconnectTimer) clearTimeout(reconnectTimer);
      if (refreshTimer) clearTimeout(refreshTimer);
      if (socket) {
        socket.onopen = null;
        socket.onmessage = null;
        socket.onerror = null;
        socket.onclose = null;
        socket.close();
      }
    };
  }, [sessionId, load]);

  async function requestBill() {
    if (requesting) return;
    setRequesting(true);
    setActionError('');
    try {
      const data = await requestPublicQRBill(sessionId);
      if (sessionIdRef.current !== sessionId) return;
      requestSeq.current += 1;
      setSession(data);
    } catch (err) {
      setActionError(
        err instanceof ApiError
          ? err.status === 0
            ? t('networkError')
            : err.message
          : t('networkError'),
      );
    } finally {
      setRequesting(false);
    }
  }

  if (loading) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-8 sm:px-6">
        <LoadingBlock />
      </main>
    );
  }

  if (error || !session) {
    return (
      <main className="mx-auto w-full max-w-3xl px-4 py-8 sm:px-6">
        <ErrorBlock message={error || t('loadError')} onRetry={() => void load(true)} />
      </main>
    );
  }

  const currency = session.currency || 'EUR';
  const statusText: Record<string, string> = {
    open: t('qrTableStatusOpen'),
    bill_requested: t('qrTableStatusBillRequested'),
    closed: t('qrTableStatusClosed'),
    merged: t('qrTableStatusMerged'),
  };
  const orderStatusText: Record<string, string> = {
    received: t('statusReceived'),
    accepted: t('statusAccepted'),
    preparing: t('statusPreparing'),
    ready: t('qrStatusReady'),
    collected: t('statusCollected'),
    rejected: t('statusRejected'),
    cancelled: t('statusCancelled'),
  };
  const sortedOrders = [...session.orders].sort(
    (a, b) => (a.round_number ?? 0) - (b.round_number ?? 0),
  );
  const reopenedLink =
    session.status === 'open' && tableToken
      ? `/qr/${encodeURIComponent(session.restaurant_id)}?table=${encodeURIComponent(tableToken)}`
      : '';
  const statusTone =
    session.status === 'closed' || session.status === 'merged'
      ? 'bg-[#F8F0E3] text-muted'
      : session.status === 'bill_requested'
        ? 'bg-[#FDE8D2] text-warning'
        : 'bg-[#EAF2E4] text-success';

  return (
    <main className="mx-auto w-full max-w-3xl px-4 py-6 sm:px-6 sm:py-8">
      <Link
        to={reopenedLink || '/'}
        className="text-sm font-semibold text-action no-underline"
      >
        ← {reopenedLink ? t('qrBackToTable') : t('backToRestaurants')}
      </Link>

      <div className="mt-3 flex flex-wrap items-start justify-between gap-3">
        <div>
          <p className="text-xs font-semibold uppercase tracking-widest text-action">
            {t('qrTable')} {session.table_label}
            {session.zone_name ? ` · ${session.zone_name}` : ''}
          </p>
          <h1 className="mt-1 font-display text-3xl leading-tight text-navy sm:text-4xl">
            {session.restaurant_name}
          </h1>
        </div>
        <div className="flex flex-col items-end gap-1.5">
          <span
            data-testid="qr-session-status"
            className={`rounded-full px-3 py-1 text-xs font-semibold ${statusTone}`}
          >
            {statusText[session.status] ?? session.status}
          </span>
          {live ? (
            <span className="text-[11px] font-semibold text-success">● {t('qrLive')}</span>
          ) : null}
        </div>
      </div>

      {placed ? (
        <p className="mt-4 rounded-xl border border-[#C9DEBF] bg-[#F1F7EC] px-4 py-3 text-sm font-semibold text-success">
          {t('qrOrderSent')} · <span className="font-mono">{placed}</span>
        </p>
      ) : null}

      {session.status === 'bill_requested' ? (
        <p className="mt-4 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-3 text-sm font-medium text-warning">
          {t('qrBillRequested')}
        </p>
      ) : null}

      {session.status === 'closed' || session.status === 'merged' ? (
        <p className="mt-4 rounded-xl border border-line bg-page px-4 py-3 text-sm text-muted">
          {t('qrSessionClosed')}
        </p>
      ) : null}

      {refreshWarning ? (
        <p
          data-testid="qr-ws-warning"
          className="mt-4 rounded-xl border border-[#F3D3AD] bg-[#FFF4E8] px-4 py-2 text-xs font-medium text-warning"
        >
          {t('qrReconnecting')}
        </p>
      ) : null}

      <Card className="mt-5">
        <h2 className="font-display text-xl text-navy">{t('qrSharedBill')}</h2>
        {session.bill ? (
          <>
            <dl className="mt-3 space-y-2 text-sm">
              <div className="flex justify-between gap-3">
                <dt className="text-muted">{t('subtotal')}</dt>
                <dd className="font-medium text-navy">
                  {formatMoney(session.bill.subtotal_cents, currency, lang)}
                </dd>
              </div>
              {session.bill.discount_cents > 0 ? (
                <div className="flex justify-between gap-3">
                  <dt className="text-muted">{t('qrBillTotal')}</dt>
                  <dd className="font-medium text-navy">
                    −{formatMoney(session.bill.discount_cents, currency, lang)}
                  </dd>
                </div>
              ) : null}
              <div className="flex justify-between gap-3">
                <dt className="text-muted">{t('qrVat')}</dt>
                <dd className="font-medium text-navy">
                  {formatMoney(session.bill.vat_cents, currency, lang)}
                </dd>
              </div>
              <div className="flex justify-between gap-3 border-t border-line pt-2 text-base">
                <dt className="font-semibold text-navy">{t('total')}</dt>
                <dd data-testid="qr-bill-total" className="font-bold text-navy">
                  {formatMoney(session.bill.total_cents, currency, lang)}
                </dd>
              </div>
              <div className="flex justify-between gap-3">
                <dt className="text-muted">{t('qrBillPaid')}</dt>
                <dd className="font-medium text-success">
                  {formatMoney(session.bill.paid_cents, currency, lang)}
                </dd>
              </div>
              <div className="flex justify-between gap-3">
                <dt className="text-muted">{t('qrBillRemaining')}</dt>
                <dd data-testid="qr-bill-remaining" className="font-semibold text-navy">
                  {formatMoney(session.bill.remaining_cents, currency, lang)}
                </dd>
              </div>
            </dl>
            <p className="mt-3 text-xs text-muted-light">{t('qrPayAtTable')}</p>
          </>
        ) : (
          <p className="mt-2 text-sm text-muted">{t('qrNoBillYet')}</p>
        )}

        {session.status === 'open' ? (
          <div className="mt-4 flex flex-col gap-2 sm:flex-row">
            <button
              type="button"
              disabled={requesting}
              onClick={() => void requestBill()}
              className="inline-flex min-h-11 flex-1 items-center justify-center rounded-xl border border-navy px-4 text-sm font-semibold text-navy hover:bg-page disabled:cursor-not-allowed disabled:opacity-60"
            >
              {requesting ? t('qrRequestingBill') : t('qrRequestBill')}
            </button>
            {reopenedLink ? (
              <Link
                to={reopenedLink}
                className="inline-flex min-h-11 flex-1 items-center justify-center rounded-full bg-action px-4 text-sm font-semibold text-white no-underline hover:bg-action-dark"
              >
                {t('qrOrderMore')}
              </Link>
            ) : null}
          </div>
        ) : null}
        {actionError ? (
          <p role="alert" className="mt-3 rounded-lg bg-[#FEF2F2] px-3 py-2 text-xs font-medium text-danger">
            {actionError}
          </p>
        ) : null}
        {reopenedLink ? (
          <p className="mt-3 text-xs text-muted-light">{t('qrOrderMoreHint')}</p>
        ) : null}
      </Card>

      <section className="mt-5">
        <h2 className="font-display text-xl text-navy">{t('qrYourOrder')}</h2>
        {sortedOrders.length === 0 ? (
          <p className="mt-2 text-sm text-muted">{t('qrNoBillYet')}</p>
        ) : (
          <div className="mt-3 space-y-4">
            {sortedOrders.map((order: PublicOrder) => (
              <OrderCard
                key={order.reference}
                order={order}
                currency={currency}
                statusText={orderStatusText}
                pick={pick}
                t={t}
                lang={lang}
              />
            ))}
          </div>
        )}
      </section>
    </main>
  );
}

function OrderCard({
  order,
  currency,
  statusText,
  pick,
  t,
  lang,
}: {
  order: PublicOrder;
  currency: string;
  statusText: Record<string, string>;
  pick: (pt: string, en: string) => string;
  t: ReturnType<typeof useI18n>['t'];
  lang: 'pt' | 'en';
}) {
  const rejected = order.status === 'rejected' || order.status === 'cancelled';
  return (
    <Card>
      <div className="flex flex-wrap items-start justify-between gap-2">
        <div>
          <p className="text-sm font-bold text-navy">
            {t('qrRound')} {order.round_number ?? 1} · {order.customer_name || t('qrGuest')}
          </p>
          <p className="text-xs text-muted">
            <span className="font-mono">{order.reference}</span>
          </p>
        </div>
        <span
          data-testid={`qr-order-status-${order.reference}`}
          className={`rounded-full px-2.5 py-1 text-xs font-semibold ${
            rejected
              ? 'bg-[#FEE2E2] text-danger'
              : order.status === 'ready' || order.status === 'collected'
                ? 'bg-[#EAF2E4] text-success'
                : 'bg-[#FDE8D2] text-action'
          }`}
        >
          {statusText[order.status] ?? order.status}
        </span>
      </div>
      {rejected && order.rejection_reason ? (
        <p className="mt-2 text-xs text-danger">
          {t('rejectedReason')}: {order.rejection_reason}
        </p>
      ) : null}
      <ul className="mt-3 space-y-2">
        {order.items.map((item) => (
          <li key={item.id} className="text-sm">
            <div className="flex justify-between gap-3">
              <span className="font-medium text-navy">
                {item.quantity}× {pick(item.name_pt, item.name_en)}
              </span>
              <span className="shrink-0 font-semibold text-navy">
                {formatMoney(item.line_total_cents, currency, lang)}
              </span>
            </div>
            {item.modifiers.length > 0 ? (
              <ul className="mt-0.5 text-xs text-muted">
                {item.modifiers.map((mod) => (
                  <li key={mod.id}>
                    {pick(mod.group_name_pt, mod.group_name_en)}: {pick(mod.option_name_pt, mod.option_name_en)}
                  </li>
                ))}
              </ul>
            ) : null}
            {item.notes ? <p className="mt-0.5 text-xs text-muted">{t('notes')}: {item.notes}</p> : null}
          </li>
        ))}
      </ul>
      <div className="mt-3 flex justify-between border-t border-line pt-2 text-sm">
        <span className="text-muted">{t('total')}</span>
        <span className="font-bold text-navy">{formatMoney(order.total_cents, currency, lang)}</span>
      </div>
    </Card>
  );
}
