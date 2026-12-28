import { useCallback, useEffect, useState, type ReactNode } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { EmptyState, ErrorBlock, LoadingBlock } from '../components/ui';
import { ApiError, listPublicRestaurants, safeExternalUrl } from '../lib/api';
import { formatDateLabel } from '../lib/format';
import {
  formatPeriod,
  formatPeriods,
  hasWeeklyHours,
  openStatusFor,
  specialDates,
  takeawayStatusFor,
  todayHours,
  useNow,
  weeklyHours,
  type DayPeriod,
  type OpenStatus,
} from '../lib/hours';
import { useI18n } from '../lib/i18n';
import { galleryImages, isSiteRestaurant, site } from '../site';
import type { PublicRestaurant } from '../types';

const DAY_NAMES_PT = [
  'Domingo',
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
];
const DAY_NAMES_EN = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

const primaryPill =
  'inline-flex min-h-12 w-full items-center justify-center gap-2 rounded-full bg-[#C1121F] px-6 text-sm font-bold text-white no-underline shadow-[0_16px_35px_-20px_rgba(193,18,31,0.9)] transition hover:bg-[#8F0E18] sm:w-auto';
const secondaryPill =
  'inline-flex min-h-12 w-full items-center justify-center gap-2 rounded-full border border-[#E4C9A8] bg-white/80 px-6 text-sm font-bold text-[#12100E] no-underline transition hover:border-[#C1121F] hover:bg-white hover:text-[#C1121F] sm:w-auto';
const disabledPill =
  'inline-flex min-h-12 w-full cursor-not-allowed items-center justify-center rounded-full border border-[#EADBC8] bg-white/45 px-6 text-sm font-bold text-[#A09382] sm:w-auto';

type Tone = 'open' | 'closed' | 'paused' | 'neutral';

function splitParagraphs(text: string): string[] {
  return text
    .split(/\n\s*\n/)
    .map((paragraph) => paragraph.trim())
    .filter(Boolean);
}

function uniquePeriods(periods: DayPeriod[]): DayPeriod[] {
  const seen = new Set<string>();
  return periods.filter((period) => {
    const key = `${period.opens_at}-${period.closes_at}`;
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

function statusLabel(
  status: OpenStatus,
  t: (key: 'openNow' | 'closedNow' | 'pausedNow' | 'hoursPending') => string,
): string {
  if (status === 'open') return t('openNow');
  if (status === 'closed') return t('closedNow');
  if (status === 'paused') return t('pausedNow');
  return t('hoursPending');
}

function statusTone(status: OpenStatus): Tone {
  if (status === 'open') return 'open';
  if (status === 'paused') return 'paused';
  if (status === 'closed') return 'closed';
  return 'neutral';
}

type IconProps = { className?: string };

function ArrowIcon({ className = 'h-5 w-5' }: IconProps) {
  return (
    <svg viewBox="0 0 24 24" fill="none" className={className} aria-hidden="true">
      <path d="M5 12h13M13 6.5l5.5 5.5-5.5 5.5" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function PinIcon({ className = 'h-4 w-4' }: IconProps) {
  return (
    <svg viewBox="0 0 24 24" fill="none" className={className} aria-hidden="true">
      <path d="M12 21s6.5-5.6 6.5-10.5a6.5 6.5 0 1 0-13 0C5.5 15.4 12 21 12 21Z" stroke="currentColor" strokeWidth="1.7" strokeLinejoin="round" />
      <circle cx="12" cy="10.5" r="2.2" stroke="currentColor" strokeWidth="1.7" />
    </svg>
  );
}

function PhoneIcon({ className = 'h-4 w-4' }: IconProps) {
  return (
    <svg viewBox="0 0 24 24" fill="none" className={className} aria-hidden="true">
      <path d="M7.5 4.5h3l1.3 3.5-2 1.5a11.5 11.5 0 0 0 4.7 4.7l1.5-2 3.5 1.3v3c0 .8-.7 1.5-1.5 1.5C10.3 18 6 13.7 6 6c0-.8.7-1.5 1.5-1.5Z" stroke="currentColor" strokeWidth="1.7" strokeLinejoin="round" />
    </svg>
  );
}

function GlobeIcon({ className = 'h-4 w-4' }: IconProps) {
  return (
    <svg viewBox="0 0 24 24" fill="none" className={className} aria-hidden="true">
      <circle cx="12" cy="12" r="8.5" stroke="currentColor" strokeWidth="1.7" />
      <path d="M3.5 12h17M12 3.5c2.7 2.4 4 5.3 4 8.5s-1.3 6.1-4 8.5c-2.7-2.4-4-5.3-4-8.5s1.3-6.1 4-8.5Z" stroke="currentColor" strokeWidth="1.5" />
    </svg>
  );
}

function CameraIcon({ className = 'h-5 w-5' }: IconProps) {
  return (
    <svg viewBox="0 0 24 24" fill="none" className={className} aria-hidden="true">
      <path
        d="M4.5 8.5h3l1.2-2h6.6l1.2 2h3v10h-15v-10Z"
        stroke="currentColor"
        strokeWidth="1.7"
        strokeLinejoin="round"
      />
      <circle cx="12" cy="13.5" r="3" stroke="currentColor" strokeWidth="1.7" />
    </svg>
  );
}

function MiniStatus({ label, tone = 'neutral' }: { label: string; tone?: Tone }) {
  const dot =
    tone === 'open'
      ? 'bg-[#65A30D]'
      : tone === 'paused'
        ? 'bg-[#D97706]'
        : tone === 'closed'
          ? 'bg-[#C1121F]'
          : 'bg-[#A8A29E]';
  return (
    <span className="inline-flex items-center gap-1.5 rounded-full border border-[#E8D5BC] bg-white px-2.5 py-1 text-[11px] font-semibold text-[#3B2A1D]">
      <span className={`h-1.5 w-1.5 rounded-full ${dot}`} />
      {label}
    </span>
  );
}

const accentStyles = {
  red: {
    text: 'text-[#C1121F]',
    arrow: 'group-hover:border-[#C1121F] group-hover:bg-[#C1121F] group-hover:text-white',
  },
  orange: {
    text: 'text-[#C2410C]',
    arrow: 'group-hover:border-[#EA580C] group-hover:bg-[#EA580C] group-hover:text-white',
  },
  olive: {
    text: 'text-[#4D7C0F]',
    arrow: 'group-hover:border-[#4D7C0F] group-hover:bg-[#4D7C0F] group-hover:text-white',
  },
} as const;

function ActionRow({
  index,
  title,
  description,
  badge,
  to,
  disabled = false,
  accent = 'red',
}: {
  index: string;
  title: string;
  description: ReactNode;
  badge?: ReactNode;
  to?: string;
  disabled?: boolean;
  accent?: keyof typeof accentStyles;
}) {
  const accentStyle = accentStyles[accent];
  const content = (
    <>
      <div className={`flex min-w-0 items-start gap-4 sm:gap-8 ${disabled ? 'opacity-50' : ''}`}>
        <span className={`mt-1.5 w-7 shrink-0 text-xs font-bold tracking-[0.16em] ${accentStyle.text}`}>
          {index}
        </span>
        <div className="min-w-0">
          <div className="flex flex-wrap items-center gap-x-3 gap-y-2">
            <h3 className="text-[2rem] font-black leading-none tracking-[-0.05em] text-[#12100E] sm:text-[3.1rem]">
              {title}
            </h3>
            {badge}
          </div>
          <div className="mt-2.5 max-w-xl text-sm leading-relaxed text-[#6B5140] sm:text-base">
            {description}
          </div>
        </div>
      </div>
      <span
        className={`flex h-11 w-11 shrink-0 items-center justify-center self-end rounded-full border sm:h-12 sm:w-12 sm:self-center ${
          disabled
            ? 'border-[#E4D6C4] text-[#B4A696]'
            : `border-[#E4D6C4] bg-white text-[#12100E] transition ${accentStyle.arrow}`
        }`}
      >
        <ArrowIcon className="h-5 w-5" />
      </span>
    </>
  );

  if (disabled || !to) {
    return (
      <div
        className="flex flex-col gap-4 border-b border-[#E6D4BC] py-6 sm:flex-row sm:items-center sm:justify-between sm:gap-8"
        aria-disabled="true"
      >
        {content}
      </div>
    );
  }

  return (
    <Link
      to={to}
      className="group flex flex-col gap-4 border-b border-[#E6D4BC] py-6 no-underline sm:flex-row sm:items-center sm:justify-between sm:gap-8"
    >
      {content}
    </Link>
  );
}

export function HomePage() {
  const { t, lang, pick } = useI18n();
  const location = useLocation();
  const [restaurants, setRestaurants] = useState<PublicRestaurant[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const now = useNow();

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const data = await listPublicRestaurants();
      setRestaurants((Array.isArray(data) ? data : []).filter(isSiteRestaurant));
    } catch (err) {
      setError(err instanceof ApiError && err.status === 0 ? t('networkError') : t('loadError'));
    } finally {
      setLoading(false);
    }
  }, [t]);

  useEffect(() => {
    void load();
  }, [load]);

  useEffect(() => {
    if (!location.hash) return;
    const id = location.hash.slice(1);
    const handle = window.setTimeout(() => {
      document.getElementById(id)?.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }, 120);
    return () => window.clearTimeout(handle);
  }, [location.hash, restaurants.length]);

  if (loading) {
    return (
      <main className="min-h-[60vh] bg-[#FFF7EA]">
        <div className="mx-auto w-full max-w-7xl px-4 py-12 sm:px-6 sm:py-16">
          <div className="rounded-[2rem] border border-black/10 bg-white">
            <LoadingBlock />
          </div>
        </div>
      </main>
    );
  }

  if (error) {
    return (
      <main className="min-h-[60vh] bg-[#FFF7EA]">
        <div className="mx-auto w-full max-w-7xl px-4 py-12 sm:px-6 sm:py-16">
          <ErrorBlock message={error} onRetry={() => void load()} />
        </div>
      </main>
    );
  }

  if (restaurants.length === 0) {
    return (
      <main className="min-h-[60vh] bg-[#FFF7EA]">
        <div className="mx-auto w-full max-w-7xl px-4 py-12 sm:px-6 sm:py-16">
          <EmptyState title={t('noRestaurants')} description={t('noRestaurantsHint')} />
        </div>
      </main>
    );
  }

  const restaurant = restaurants[0];
  const status = openStatusFor(restaurant, now);
  const takeawayStatus = takeawayStatusFor(restaurant, now);
  const reservationPaused = openStatusFor(restaurant, now, 'reservation') === 'paused';
  const today = todayHours(restaurant, now);
  const todayPeriods = uniquePeriods(today.periods);
  const weekly = weeklyHours(restaurant).map((day) => ({
    ...day,
    periods: uniquePeriods(day.periods),
  }));
  const hasHours = hasWeeklyHours(restaurant);
  const specials = specialDates(restaurant, now);
  const description = pick(restaurant.description_pt, restaurant.description_en);
  const about = pick(restaurant.about_pt, restaurant.about_en);
  const descriptionParagraphs = splitParagraphs(description);
  const aboutParagraphs = about !== description ? splitParagraphs(about) : [];
  const hoursNote = pick(restaurant.hours_note_pt, restaurant.hours_note_en);
  const dayNames = lang === 'pt' ? DAY_NAMES_PT : DAY_NAMES_EN;
  const websiteUrl = safeExternalUrl(restaurant.website_url);
  const mapUrl = safeExternalUrl(restaurant.map_url) ?? safeExternalUrl(site.content.mapsUrl);
  const services = [
    pick('Sala', 'Dine-in'),
    ...(restaurant.takeaway_enabled ? [t('takeaway')] : []),
    ...(restaurant.reservations_enabled ? [pick('Reservas', 'Reservations')] : []),
  ];
  const todaySummary = restaurant.hours_pending
    ? hoursNote || t('hoursPending')
    : today.closed
      ? t('closedDay')
      : formatPeriods(todayPeriods);
  const prepMinutes = restaurant.estimated_prep_minutes ?? 0;
  const reservationRange =
    restaurant.reservation_min_party_size === restaurant.reservation_max_party_size
      ? String(restaurant.reservation_min_party_size)
      : `${restaurant.reservation_min_party_size}–${restaurant.reservation_max_party_size}`;
  const menuHref = `/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=dine_in`;
  const words = restaurant.name.trim().split(/\s+/);
  const titleLines =
    words.length > 1 ? [words.slice(0, -1).join(' '), words[words.length - 1]] : [restaurant.name];

  const gallerySlots = [
    {
      label: pick('Grelhados na brasa', 'From the grill'),
      sub: pick('Foto do prato', 'Dish photo'),
      bg: 'from-[#B31218] via-[#C1121F] to-[#EA580C]',
      span: 'col-span-2 row-span-2',
    },
    {
      label: pick('À mesa', 'At the table'),
      sub: pick('Sala', 'Dine-in'),
      bg: 'from-[#3F6212] via-[#4D7C0F] to-[#84CC16]',
      span: 'col-span-1',
    },
    {
      label: pick('Takeaway', 'Takeaway'),
      sub: pick('Para levar', 'To go'),
      bg: 'from-[#92400E] via-[#C2410C] to-[#F59E0B]',
      span: 'col-span-1',
    },
    {
      label: pick('Sabor da casa', 'House flavour'),
      sub: pick('Brasa & aroma', 'Fire & aroma'),
      bg: 'from-[#7C2D12] via-[#C2410C] to-[#F97316]',
      span: 'col-span-2',
    },
  ];

  return (
    <main className="bg-[#FFF7EA] text-[#12100E]">
      <section className="warm-hero relative overflow-hidden bg-[#FFF7EA]">
        <div className="mx-auto w-full max-w-7xl px-4 pt-8 sm:px-6 sm:pt-12 lg:pt-14">
          <div className="mx-auto max-w-5xl text-center">
            <p className="mx-auto max-w-3xl text-[11px] font-black uppercase tracking-[0.18em] text-[#C1121F] sm:text-[13px]">
              {pick(site.content.taglinePt, site.content.taglineEn)}
            </p>
            <p className="mt-2 text-[10px] font-bold uppercase tracking-[0.24em] text-[#8A6A4F] sm:text-[11px]">
              {services.join(' · ')}
            </p>
            <h1 aria-label={restaurant.name} className="mt-4 font-sans text-[clamp(3.4rem,11vw,8.8rem)] font-black leading-[0.82] tracking-[-0.07em] text-[#12100E]">
              {titleLines.map((line, index) => (
                <span
                  key={`${line}-${index}`}
                  className={`block ${index === titleLines.length - 1 ? 'text-[#C1121F]' : 'text-[#12100E]'}`}
                >
                  {line}
                </span>
              ))}
            </h1>

            <div className="mt-7 flex flex-col items-stretch justify-center gap-2.5 sm:flex-row sm:flex-wrap sm:items-center">
              <Link to={menuHref} className={primaryPill}>
                {t('viewMenu')}
                <ArrowIcon className="h-4 w-4" />
              </Link>
              {restaurant.takeaway_enabled ? (
                takeawayStatus === 'paused' ? (
                  <button type="button" disabled className={disabledPill}>
                    {t('takeawayPaused')}
                  </button>
                ) : (
                  <Link
                    to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=takeaway`}
                    className={secondaryPill}
                  >
                    {t('orderTakeaway')}
                  </Link>
                )
              ) : null}
              {restaurant.reservations_enabled ? (
                reservationPaused ? (
                  <button type="button" disabled className={disabledPill}>
                    {t('pausedNow')}
                  </button>
                ) : (
                  <Link
                    to={`/restaurants/${encodeURIComponent(restaurant.id)}/reserve`}
                    className={secondaryPill}
                  >
                    {pick('Reservar Mesa', 'Book Table')}
                  </Link>
                )
              ) : null}
            </div>
            <p className="mt-4 text-sm font-semibold text-[#5B4636] sm:text-base">
              {pick(site.content.pickupPt, site.content.pickupEn)}
            </p>
          </div>
        </div>

        <div className="mx-auto mt-8 w-full max-w-[1500px] px-4 sm:mt-10 sm:px-6">
          <div className="relative overflow-hidden rounded-[1.75rem] bg-[#D9D4CE] shadow-[0_35px_90px_-50px_rgba(0,0,0,0.7)] sm:rounded-[2.5rem]">
            <img
              src={site.hero}
              alt={restaurant.name}
              fetchPriority="high"
              decoding="async"
              className="aspect-[4/4.4] w-full object-cover sm:aspect-[16/8.5] lg:aspect-[16/7.5]"
            />
            <div className="pointer-events-none absolute inset-0 bg-gradient-to-t from-black/45 via-transparent to-transparent" />

            <div className="absolute inset-x-3 bottom-3 overflow-hidden rounded-[1.5rem] bg-gradient-to-br from-[#C1121F] via-[#B31218] to-[#D9480F] p-4 text-white shadow-[0_30px_70px_-28px_rgba(0,0,0,0.65)] sm:inset-x-auto sm:bottom-7 sm:left-7 sm:w-[min(600px,calc(100%-3.5rem))] sm:rounded-[1.9rem] sm:p-6">
              <div className="flex items-center justify-between gap-4">
                <span className="text-[10px] font-semibold uppercase tracking-[0.2em] text-[#FFE08A] sm:text-[11px]">
                  {pick('Hoje', 'Today')}
                </span>
                <span className="text-[10px] font-semibold uppercase tracking-[0.16em] text-white/85 sm:text-[11px]">
                  {statusLabel(status, t)}
                </span>
              </div>

              <div className="mt-2 overflow-hidden">
                <div className="marquee-track flex w-max">
                  {[0, 1].map((copy) => (
                    <span
                      key={copy}
                      className="flex shrink-0 items-center whitespace-nowrap pr-5 text-[2rem] font-black leading-none tracking-[-0.055em] sm:text-5xl"
                      aria-hidden={copy === 1}
                    >
                      {[0, 1, 2].map((item) => (
                        <span key={item} className="flex items-center">
                          {restaurant.name}
                          <span className="mx-4 inline-block h-2.5 w-2.5 rounded-full bg-[#FFD166] sm:mx-6 sm:h-3 sm:w-3" />
                        </span>
                      ))}
                    </span>
                  ))}
                </div>
              </div>

              <div className="mt-3 flex flex-wrap items-center justify-between gap-x-4 gap-y-1 border-t border-white/15 pt-3 text-[11px] text-white/80 sm:text-xs">
                <span>{todaySummary}</span>
                {restaurant.address ? (
                  <span className="hidden max-w-[45%] truncate sm:inline">{restaurant.address}</span>
                ) : null}
              </div>
            </div>
          </div>
        </div>
      </section>

      {description || about ? (
        <section className="bg-[#FFF7EA]">
          <div className="mx-auto w-full max-w-6xl px-4 py-14 sm:px-6 sm:py-20 lg:py-24">
            <p className="text-[11px] font-bold uppercase tracking-[0.24em] text-[#C1121F]">
              {t('about')}
            </p>
            <h2 className="mt-3 text-5xl font-black leading-[0.9] tracking-[-0.055em] text-[#12100E] sm:text-6xl lg:text-7xl">
              {pick(`Sobre ${restaurant.name}`, `About ${restaurant.name}`)}
            </h2>
            {descriptionParagraphs.length > 0 ? (
              <div className="mt-6 max-w-4xl space-y-4 text-[1.55rem] font-medium leading-[1.16] tracking-[-0.035em] text-[#12100E] sm:text-[2rem] lg:text-[2.5rem]">
                {descriptionParagraphs.map((paragraph) => (
                  <p key={paragraph}>{paragraph}</p>
                ))}
              </div>
            ) : null}
            {aboutParagraphs.length > 0 ? (
              <div className="mt-7 max-w-3xl space-y-4 text-base leading-relaxed text-[#4A3526] sm:text-lg">
                {aboutParagraphs.map((paragraph) => (
                  <p key={paragraph}>{paragraph}</p>
                ))}
              </div>
            ) : null}
          </div>
        </section>
      ) : null}

      <section
        id="ementa"
        className="scroll-mt-32 border-y border-[#EAD9C2] bg-[#FFFDF8] py-14 md:scroll-mt-24 sm:py-20"
      >
        <div className="mx-auto w-full max-w-7xl px-4 sm:px-6">
          <div className="flex flex-col gap-5 lg:flex-row lg:items-end lg:justify-between">
            <div>
              <p className="text-[11px] font-bold uppercase tracking-[0.24em] text-[#C1121F]">
                {pick('Ementa', 'Menu')}
              </p>
              <h2 className="mt-2 max-w-3xl text-5xl font-black leading-[0.9] tracking-[-0.055em] text-[#12100E] sm:text-6xl lg:text-7xl">
                {pick('Escolha como quer comer', 'Choose how to dine')}
              </h2>
            </div>
            <p className="max-w-sm text-sm leading-relaxed text-[#6B5140] sm:text-base">
              {pick(
                'Consulte a ementa de sala, encomende takeaway ou reserve a sua mesa.',
                'Browse the dine-in menu, order takeaway or book your table.',
              )}
            </p>
          </div>

          <div className="mt-9 border-t border-[#E6D4BC]">
            <ActionRow
              index="01"
              title={pick('Ementa', 'Menu')}
              description={pick(
                'Consulte a ementa de sala e a ementa de takeaway.',
                'Browse the dine-in menu and the takeaway menu.',
              )}
              to={menuHref}
              accent="red"
            />

            <ActionRow
              index="02"
              title={t('takeaway')}
              badge={
                restaurant.takeaway_enabled ? (
                  <MiniStatus
                    label={statusLabel(takeawayStatus, t)}
                    tone={statusTone(takeawayStatus)}
                  />
                ) : undefined
              }
              description={
                restaurant.takeaway_enabled
                  ? prepMinutes > 0
                    ? pick(
                        `Encomende para recolha. Preparação estimada: ~${prepMinutes} min.`,
                        `Order for pickup. Estimated preparation: ~${prepMinutes} min.`,
                      )
                    : t('pickupHelp')
                  : t('takeawayUnavailable')
              }
              to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=takeaway`}
              disabled={!restaurant.takeaway_enabled || takeawayStatus === 'paused'}
              accent="orange"
            />

            <ActionRow
              index="03"
              title={pick('Reservas', 'Reservations')}
              badge={
                restaurant.reservations_enabled && reservationPaused ? (
                  <MiniStatus label={t('pausedNow')} tone="paused" />
                ) : undefined
              }
              description={
                restaurant.reservations_enabled
                  ? pick(
                      `Mesas para ${reservationRange} pessoas · duração ${restaurant.reservation_duration_minutes} min.`,
                      `Tables for ${reservationRange} guests · ${restaurant.reservation_duration_minutes} min.`,
                    )
                  : t('reservationUnavailable')
              }
              to={`/restaurants/${encodeURIComponent(restaurant.id)}/reserve`}
              disabled={!restaurant.reservations_enabled || reservationPaused}
              accent="olive"
            />
          </div>
          <p className="mt-7 flex items-start gap-3 rounded-2xl border border-[#EAD9C2] bg-[#FFF7EA] px-4 py-3 text-xs font-semibold leading-relaxed text-[#6B5140] sm:text-sm">
            <span
              className="mt-0.5 inline-flex h-5 w-5 shrink-0 items-center justify-center rounded-full bg-[#FBBF24] text-[11px] font-black text-[#2B120D]"
              aria-hidden="true"
            >
              !
            </span>
            <span>{pick(site.content.priceNotePt, site.content.priceNoteEn)}</span>
          </p>
        </div>
      </section>

      <section
        id="pedidos-online"
        className="scroll-mt-32 border-b border-[#EAD9C2] bg-[#FFF3D6] py-8 md:scroll-mt-24 sm:py-10"
      >
        <div className="mx-auto w-full max-w-7xl px-4 sm:px-6">
          <div className="relative overflow-hidden rounded-[2rem] bg-gradient-to-br from-[#C1121F] via-[#B31218] to-[#EA580C] p-6 text-white shadow-[0_35px_85px_-48px_rgba(0,0,0,0.8)] sm:rounded-[2.5rem] sm:p-10 lg:p-12">
            <div className="home-hero-grid absolute inset-0 opacity-25" />
            <div className="relative grid gap-8 lg:grid-cols-[1.3fr_0.7fr] lg:items-end">
              <div>
                <span className="inline-flex items-center rounded-full bg-[#FFD166] px-3 py-1 text-[11px] font-black uppercase tracking-[0.16em] text-[#2B120D]">
                  {pick(site.content.onlineBadgePt, site.content.onlineBadgeEn)}
                </span>
                <h2 className="mt-4 text-5xl font-black leading-[0.9] tracking-[-0.055em] text-white sm:text-6xl">
                  {pick(site.content.onlineTitlePt, site.content.onlineTitleEn)}
                </h2>
                <p className="mt-4 max-w-2xl text-sm leading-relaxed text-white/90 sm:text-base">
                  {pick(site.content.onlinePt, site.content.onlineEn)}
                </p>
              </div>
              <div className="flex flex-col gap-3 sm:flex-row lg:flex-col">
                {restaurant.takeaway_enabled && takeawayStatus !== 'paused' ? (
                  <Link
                    to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=takeaway`}
                    className="inline-flex min-h-12 w-full items-center justify-center gap-2 rounded-full bg-[#FBBF24] px-6 text-sm font-bold text-[#2B120D] no-underline transition hover:bg-[#FDE68A]"
                  >
                    {t('orderTakeaway')}
                    <ArrowIcon className="h-4 w-4" />
                  </Link>
                ) : null}
                <Link
                  to={menuHref}
                  className="inline-flex min-h-12 w-full items-center justify-center gap-2 rounded-full border border-white/40 bg-white/10 px-6 text-sm font-bold text-white no-underline transition hover:bg-white/20"
                >
                  {t('viewMenu')}
                  <ArrowIcon className="h-4 w-4" />
                </Link>
              </div>
            </div>
          </div>
        </div>
      </section>

      <section
        id="entrega"
        className="scroll-mt-32 border-b border-[#EAD9C2] bg-[#FFFDF8] py-14 md:scroll-mt-24 sm:py-20"
      >
        <div className="mx-auto w-full max-w-7xl px-4 sm:px-6">
          <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <p className="text-[11px] font-bold uppercase tracking-[0.24em] text-[#C1121F]">
                {pick('Entrega & Localização', 'Delivery & Location')}
              </p>
              <h2 className="mt-2 max-w-3xl text-5xl font-black leading-[0.9] tracking-[-0.055em] text-[#12100E] sm:text-6xl">
                {pick('Em casa ou connosco', 'At home or with us')}
              </h2>
            </div>
            <p className="max-w-sm text-sm leading-relaxed text-[#6B5140] sm:text-base">
              {pick(
                'Peça em casa através das nossas plataformas de entrega ou encontre-nos no mapa.',
                'Order at home through our delivery partners or find us on the map.',
              )}
            </p>
          </div>

          <div className="mt-8 grid gap-5 lg:grid-cols-[1.15fr_0.85fr]">
            <div className="rounded-[2rem] border border-[#EAD9C2] bg-[#FFF7EA] p-5 sm:p-7">
              <p className="text-[11px] font-bold uppercase tracking-[0.22em] text-[#C1121F]">
                {pick('Entrega ao domicílio', 'Home delivery')}
              </p>
              <div
                className={`mt-5 grid gap-4 ${
                  site.content.delivery.length > 1 ? 'sm:grid-cols-3' : 'grid-cols-1'
                }`}
              >
                {site.content.delivery.map((platform) => {
                  const multiple = site.content.delivery.length > 1;
                  const arrow = (
                    <span
                      className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full border border-[#E4D6C4] bg-white text-[#12100E] transition group-hover:border-[#C1121F] group-hover:bg-[#C1121F] group-hover:text-white"
                    >
                      <ArrowIcon className="h-4 w-4" />
                    </span>
                  );
                  return (
                    <a
                      key={platform.name}
                      href={platform.url}
                      target="_blank"
                      rel="noopener noreferrer"
                      className={`group flex rounded-[1.5rem] border border-[#EAD9C2] bg-white p-4 no-underline shadow-[0_22px_45px_-36px_rgba(61,42,22,0.55)] transition hover:-translate-y-0.5 hover:border-[#C1121F] hover:shadow-[0_28px_50px_-34px_rgba(61,42,22,0.6)] ${
                        multiple ? 'flex-col items-stretch gap-5' : 'items-center gap-4'
                      }`}
                    >
                      <span className={`flex items-start justify-between gap-3 ${multiple ? '' : 'contents'}`}>
                        <span
                          className={`flex h-16 w-16 shrink-0 items-center justify-center rounded-[1.15rem] border border-[#EDE0CD] ${platform.tileClass}`}
                        >
                          <img
                            src={platform.logo}
                            alt={`${platform.name} logo`}
                            loading="lazy"
                            decoding="async"
                            className={`object-contain ${platform.logoClass}`}
                          />
                        </span>
                        {multiple ? arrow : null}
                      </span>
                      <span className="min-w-0 flex-1">
                        <span className="block text-xl font-black leading-none tracking-[-0.04em] text-[#12100E]">
                          {platform.name}
                        </span>
                        <span className="mt-2 block text-[10px] font-bold uppercase tracking-[0.14em] text-[#8A6A4F]">
                          {pick('Encomendar online', 'Order online')}
                        </span>
                      </span>
                      {multiple ? null : arrow}
                    </a>
                  );
                })}
              </div>
            </div>

            <div
              id="localizacao"
              className="relative scroll-mt-32 overflow-hidden rounded-[2rem] bg-gradient-to-br from-[#FBBF24] via-[#F59E0B] to-[#EA580C] p-6 text-[#2B120D] shadow-[0_35px_85px_-48px_rgba(0,0,0,0.6)] md:scroll-mt-24 sm:p-8"
            >
              <div className="brand-dots absolute inset-0 opacity-30" />
              <div className="relative flex h-full flex-col">
                <span className="inline-flex h-12 w-12 items-center justify-center rounded-2xl bg-[#2B120D] text-[#FBBF24]">
                  <PinIcon className="h-6 w-6" />
                </span>
                <p className="mt-5 text-[11px] font-bold uppercase tracking-[0.22em] text-[#4A2008]">
                  {pick('Localização', 'Location')}
                </p>
                <h3 className="mt-2 text-3xl font-black leading-[0.95] tracking-[-0.05em] text-[#2B120D] sm:text-4xl">
                  {pick('Venha ter connosco', 'Come visit us')}
                </h3>
                {restaurant.address ? (
                  <p className="mt-4 text-base font-semibold leading-snug text-[#3A1D0A] sm:text-lg">
                    {restaurant.address}
                  </p>
                ) : null}
                {mapUrl ? (
                  <a
                    href={mapUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="mt-6 inline-flex min-h-12 w-full items-center justify-center gap-2 rounded-full bg-[#2B120D] px-6 text-sm font-bold text-white no-underline transition hover:bg-[#4A1A10] sm:w-auto"
                  >
                    {pick('Abrir no Google Maps', 'Open in Google Maps')}
                    <ArrowIcon className="h-4 w-4" />
                  </a>
                ) : null}
              </div>
            </div>
          </div>
        </div>
      </section>

      <section
        id="galeria"
        className="scroll-mt-32 border-b border-[#EAD9C2] bg-[#FFF9EE] py-14 md:scroll-mt-24 sm:py-20"
      >
        <div className="mx-auto w-full max-w-7xl px-4 sm:px-6">
          <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <p className="text-[11px] font-bold uppercase tracking-[0.24em] text-[#C1121F]">
                {pick('Galeria', 'Gallery')}
              </p>
              <h2 className="mt-2 text-5xl font-black leading-[0.9] tracking-[-0.055em] text-[#12100E] sm:text-6xl">
                {pick('Sabores da casa', 'Flavours of the house')}
              </h2>
            </div>
            <p className="max-w-sm text-sm leading-relaxed text-[#6B5140] sm:text-base">
              {pick(
                'Pratos, brasa e momentos à mesa.',
                'Dishes, fire and moments at the table.',
              )}
            </p>
          </div>

          <div className="mt-8 grid auto-rows-[145px] grid-cols-2 gap-3 sm:auto-rows-[195px] sm:gap-4 lg:auto-rows-[225px] lg:grid-cols-4">
            {gallerySlots.map((slot, index) => {
              const image = galleryImages[index];
              return (
                <div
                  key={slot.label}
                  className={`group relative overflow-hidden rounded-[1.5rem] border border-white/10 shadow-[0_24px_55px_-42px_rgba(50,20,5,0.6)] sm:rounded-[2rem] ${slot.span}`}
                >
                  {image ? (
                    <img
                      src={image}
                      alt={`${restaurant.name} — ${slot.label}`}
                      loading="lazy"
                      decoding="async"
                      className="h-full w-full object-cover transition duration-500 group-hover:scale-[1.04]"
                    />
                  ) : (
                    <div
                      className={`flex h-full w-full flex-col justify-between bg-gradient-to-br p-4 text-white sm:p-5 ${slot.bg}`}
                    >
                      <div className="flex items-center justify-between">
                        <span className="rounded-full border border-white/25 bg-white/10 px-2.5 py-1 text-[10px] font-bold uppercase tracking-[0.16em] text-white/85">
                          {String(index + 1).padStart(2, '0')}
                        </span>
                        <CameraIcon className="h-5 w-5 text-white/70" />
                      </div>
                      <div>
                        <p className="text-2xl font-black leading-[0.95] tracking-[-0.045em] sm:text-3xl">
                          {slot.label}
                        </p>
                        <p className="mt-1.5 text-xs font-medium text-white/80">{slot.sub}</p>
                      </div>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        </div>
      </section>

      <section
        id="horarios"
        className="scroll-mt-32 bg-[#FFF3D6] py-14 md:scroll-mt-24 sm:py-20 lg:py-24"
      >
        <div className="mx-auto w-full max-w-7xl px-4 sm:px-6">
          <div className="grid gap-10 lg:grid-cols-[1.05fr_0.95fr] lg:gap-14">
            <div>
              <div className="flex flex-wrap items-center justify-between gap-3">
                <p className="text-[11px] font-bold uppercase tracking-[0.24em] text-[#C1121F]">
                  {pick('Horários', 'Hours')}
                </p>
                <MiniStatus label={statusLabel(status, t)} tone={statusTone(status)} />
              </div>
              <h2 className="mt-3 text-5xl font-black leading-[0.9] tracking-[-0.055em] text-[#12100E] sm:text-6xl lg:text-7xl">
                {pick('Quando abrimos', 'When we open')}
              </h2>

              {restaurant.hours_pending ? (
                <div className="mt-6 rounded-2xl border border-[#EAD9C2] bg-white p-4 text-sm text-[#6B5140]">
                  <p className="font-bold text-[#12100E]">{t('hoursPending')}</p>
                  <p className="mt-1">{hoursNote || t('hoursPendingHint')}</p>
                </div>
              ) : null}

              {hasHours ? (
                <>
                  {!restaurant.hours_pending ? (
                    <div className="mt-7 flex flex-wrap items-center gap-x-3 gap-y-2">
                      <span className="rounded-full bg-[#C1121F] px-3 py-1 text-[10px] font-bold uppercase tracking-[0.18em] text-white">
                        {t('today')}
                      </span>
                      <span className="text-sm font-semibold text-[#12100E] sm:text-base">
                        {today.closed ? t('closedDay') : formatPeriods(todayPeriods)}
                      </span>
                    </div>
                  ) : null}

                  <dl className="mt-5 border-t border-[#E2CBB0] text-sm sm:text-base">
                    {weekly.map(({ day, periods, closed }) => {
                      const current = !restaurant.hours_pending && day === today.weekday;
                      return (
                        <div
                          key={day}
                          className={`flex items-start justify-between gap-6 border-b border-[#EAD9C2] py-3.5 ${
                            current ? 'font-bold text-[#12100E]' : 'text-[#5B4636]'
                          }`}
                        >
                          <dt className="flex items-center gap-2.5">
                            <span
                              className={`h-1.5 w-1.5 rounded-full ${
                                current ? 'bg-[#C1121F]' : 'bg-transparent'
                              }`}
                            />
                            {dayNames[day] ?? String(day)}
                          </dt>
                          <dd className="text-right tabular-nums">
                            {closed ? (
                              <span className="font-semibold text-[#C1121F]">{t('closedDay')}</span>
                            ) : (
                              periods.map((period, index) => (
                                <div key={`${period.opens_at}-${period.closes_at}-${index}`}>
                                  {formatPeriod(period)}
                                </div>
                              ))
                            )}
                          </dd>
                        </div>
                      );
                    })}
                  </dl>
                </>
              ) : restaurant.hours_pending ? null : (
                <p className="mt-6 text-sm text-[#6B5140] sm:text-base">{t('noHours')}</p>
              )}

              {specials.length > 0 ? (
                <div className="mt-8">
                  <p className="text-[11px] font-bold uppercase tracking-[0.22em] text-[#C1121F]">
                    {t('specialDates')}
                  </p>
                  <ul className="mt-3 space-y-2.5 text-sm text-[#5B4636]">
                    {specials.slice(0, 3).map((item) => (
                      <li key={item.date} className="flex items-start justify-between gap-4">
                        <span className="font-semibold text-[#12100E]">
                          {formatDateLabel(item.date, lang, restaurant.timezone)}
                        </span>
                        <span className="text-right">
                          {item.closed ? t('closedAllDay') : formatPeriods(uniquePeriods(item.periods))}
                          {item.reason ? ` · ${item.reason}` : ''}
                        </span>
                      </li>
                    ))}
                  </ul>
                </div>
              ) : null}
            </div>

            <div id="contactos" className="scroll-mt-32 md:scroll-mt-24">
              <div className="relative overflow-hidden rounded-[2rem] bg-gradient-to-br from-[#2B120D] via-[#4A1A10] to-[#B45309] p-6 text-white shadow-[0_35px_85px_-48px_rgba(0,0,0,0.8)] sm:rounded-[2.5rem] sm:p-10">
                <div className="home-hero-grid absolute inset-0 opacity-30" />
                <div className="relative">
                  <div className="flex items-center gap-3">
                    <span className="rounded-2xl bg-white p-1 shadow-lg">
                      <img
                        src={site.logo}
                        alt=""
                        decoding="async"
                        className="h-10 w-10 rounded-[0.85rem] object-cover sm:h-11 sm:w-11"
                      />
                    </span>
                    <p className="text-[11px] font-bold uppercase tracking-[0.24em] text-[#FCD34D]">
                      {t('contact')}
                    </p>
                  </div>

                  <h2 className="mt-6 text-4xl font-black leading-[0.95] tracking-[-0.05em] text-white sm:text-5xl lg:text-6xl">
                    {restaurant.name}
                  </h2>

                  {restaurant.address ? (
                    <p className="mt-5 flex items-start gap-3 text-lg leading-snug text-white/85 sm:text-xl">
                      <PinIcon className="mt-1 h-5 w-5 shrink-0 text-[#FBBF24]" />
                      {restaurant.address}
                    </p>
                  ) : null}

                  {restaurant.phone || websiteUrl ? (
                    <div className="mt-7 space-y-1 border-t border-white/15 pt-5 text-sm sm:text-base">
                      {restaurant.phone ? (
                        <a
                          href={`tel:${restaurant.phone}`}
                          className="group flex items-center justify-between gap-4 py-2.5 text-white no-underline transition hover:text-[#FDE68A]"
                        >
                          <span className="flex min-w-0 items-center gap-3">
                            <PhoneIcon className="h-4 w-4 shrink-0 text-[#FBBF24]" />
                            <span className="truncate">{restaurant.phone}</span>
                          </span>
                          <ArrowIcon className="h-4 w-4 shrink-0 -rotate-45 opacity-50 transition group-hover:opacity-100" />
                        </a>
                      ) : null}
                      {websiteUrl ? (
                        <a
                          href={websiteUrl}
                          target="_blank"
                          rel="noopener noreferrer"
                          className="group flex items-center justify-between gap-4 py-2.5 text-white no-underline transition hover:text-[#FDE68A]"
                        >
                          <span className="flex min-w-0 items-center gap-3">
                            <GlobeIcon className="h-4 w-4 shrink-0 text-[#FBBF24]" />
                            <span className="truncate">{websiteUrl}</span>
                          </span>
                          <ArrowIcon className="h-4 w-4 shrink-0 -rotate-45 opacity-50 transition group-hover:opacity-100" />
                        </a>
                      ) : null}
                    </div>
                  ) : null}

                  {mapUrl ? (
                    <a
                      href={mapUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="mt-7 inline-flex min-h-12 w-full items-center justify-center gap-2 rounded-full bg-[#FBBF24] px-6 text-sm font-bold text-[#2B120D] no-underline transition hover:bg-[#FDE68A] sm:w-auto"
                    >
                      {t('directions')}
                      <ArrowIcon className="h-4 w-4" />
                    </a>
                  ) : restaurant.reservations_enabled && !reservationPaused ? (
                    <Link
                      to={`/restaurants/${encodeURIComponent(restaurant.id)}/reserve`}
                      className="mt-7 inline-flex min-h-12 w-full items-center justify-center gap-2 rounded-full bg-[#FBBF24] px-6 text-sm font-bold text-[#2B120D] no-underline transition hover:bg-[#FDE68A] sm:w-auto"
                    >
                      {pick('Reservar Mesa', 'Book Table')}
                      <ArrowIcon className="h-4 w-4" />
                    </Link>
                  ) : null}
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}
