import type { ReactNode } from 'react';
import type { OpenStatus } from '../lib/hours';
import { useI18n } from '../lib/i18n';

export function LoadingBlock({ label }: { label?: string }) {
  const { t } = useI18n();
  return (
    <div className="flex items-center justify-center gap-3 py-16 text-sm text-[#6B5B4B]" role="status">
      <span className="h-5 w-5 animate-spin rounded-full border-2 border-[#E9DFD1] border-t-[#C1121F]" />
      {label ?? t('loading')}
    </div>
  );
}

export function ErrorBlock({ message, onRetry }: { message: string; onRetry?: () => void }) {
  const { t } = useI18n();
  return (
    <div
      className="rounded-2xl border border-[#FECACA] bg-[#FEF2F2] p-4 text-sm text-[#B91C1C]"
      role="alert"
    >
      <p className="font-medium">{message || t('loadError')}</p>
      {onRetry ? (
        <button
          type="button"
          onClick={onRetry}
          className="mt-3 rounded-full bg-white px-4 py-1.5 text-sm font-semibold text-[#B91C1C] ring-1 ring-[#FECACA] transition hover:bg-[#FEE2E2]"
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
      <span className="inline-flex items-center gap-1.5 rounded-full bg-[#F8F0E3] px-2.5 py-1 text-xs font-semibold text-[#8A5A20]">
        <span className="h-1.5 w-1.5 rounded-full bg-[#C8A77E]" />
        {t('hoursPending')}
      </span>
    );
  }
  if (resolved === 'paused') {
    return (
      <span className="inline-flex items-center gap-1.5 rounded-full bg-[#FFF4E8] px-2.5 py-1 text-xs font-semibold text-[#B45309]">
        <span className="h-1.5 w-1.5 rounded-full bg-[#B45309]" />
        {t('pausedNow')}
      </span>
    );
  }
  const isOpen = resolved === 'open';
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold ${
        isOpen ? 'bg-[#EAF2E4] text-[#3F6B3A]' : 'bg-[#FFF4E8] text-[#B45309]'
      }`}
    >
      <span
        className={`h-1.5 w-1.5 rounded-full ${isOpen ? 'bg-[#3F6B3A]' : 'bg-[#B45309]'}`}
      />
      {isOpen ? t('openNow') : t('closedNow')}
    </span>
  );
}

export function Card({ children, className = '' }: { children: ReactNode; className?: string }) {
  return (
    <div
      className={`rounded-[1.5rem] border border-[#E9DFD1] bg-[#FFFDF9] p-4 shadow-[0_22px_45px_-36px_rgba(61,42,22,0.55)] sm:p-5 ${className}`}
    >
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
    <div className="rounded-[1.5rem] border border-dashed border-[#DFD2C0] bg-white/60 px-5 py-10 text-center">
      <p className="font-display text-xl text-[#1B1714]">{title}</p>
      {description ? (
        <p className="mx-auto mt-2 max-w-md text-sm leading-relaxed text-[#6B5B4B]">
          {description}
        </p>
      ) : null}
      {action ? <div className="mt-4 flex justify-center">{action}</div> : null}
    </div>
  );
}
