import type { ReactNode } from 'react';
import type { OpenStatus } from '../lib/hours';
import { useI18n } from '../lib/i18n';

export function LoadingBlock({ label }: { label?: string }) {
  const { t } = useI18n();
  return (
    <div className="flex items-center justify-center gap-3 py-16 text-sm text-muted" role="status">
      <span className="h-5 w-5 animate-spin rounded-full border-2 border-line border-t-action" />
      {label ?? t('loading')}
    </div>
  );
}

export function ErrorBlock({ message, onRetry }: { message: string; onRetry?: () => void }) {
  const { t } = useI18n();
  return (
    <div className="rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-danger" role="alert">
      <p className="font-medium">{message || t('loadError')}</p>
      {onRetry ? (
        <button
          type="button"
          onClick={onRetry}
          className="mt-3 rounded-lg bg-white px-3 py-1.5 text-sm font-semibold text-danger ring-1 ring-red-200 hover:bg-red-100"
        >
          {t('retry')}
        </button>
      ) : null}
    </div>
  );
}

export function OpenBadge({ status, open }: { status?: OpenStatus; open?: boolean }) {
  const { t } = useI18n();
  const resolved: OpenStatus = status ?? (open ? 'open' : 'closed');
  if (resolved === 'unknown') {
    return (
      <span className="inline-flex items-center gap-1.5 rounded-full bg-slate-100 px-2.5 py-1 text-xs font-semibold text-navy-soft">
        <span className="h-1.5 w-1.5 rounded-full bg-muted-light" />
        {t('hoursPending')}
      </span>
    );
  }
  if (resolved === 'paused') {
    return (
      <span className="inline-flex items-center gap-1.5 rounded-full bg-amber-100 px-2.5 py-1 text-xs font-semibold text-warning">
        <span className="h-1.5 w-1.5 rounded-full bg-warning" />
        {t('pausedNow')}
      </span>
    );
  }
  const isOpen = resolved === 'open';
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold ${
        isOpen ? 'bg-green-100 text-success' : 'bg-amber-100 text-warning'
      }`}
    >
      <span className={`h-1.5 w-1.5 rounded-full ${isOpen ? 'bg-success' : 'bg-warning'}`} />
      {isOpen ? t('openNow') : t('closedNow')}
    </span>
  );
}

export function Card({ children, className = '' }: { children: ReactNode; className?: string }) {
  return (
    <div className={`rounded-2xl border border-line bg-white p-4 shadow-sm sm:p-5 ${className}`}>
      {children}
    </div>
  );
}

export function EmptyState({
  title,
  description,
  action,
}: {
  title: string;
  description?: string;
  action?: ReactNode;
}) {
  return (
    <div className="rounded-2xl border border-dashed border-line bg-page/60 px-5 py-10 text-center">
      <p className="text-base font-semibold text-navy">{title}</p>
      {description ? <p className="mt-1 text-sm text-muted">{description}</p> : null}
      {action ? <div className="mt-4 flex justify-center">{action}</div> : null}
    </div>
  );
}
