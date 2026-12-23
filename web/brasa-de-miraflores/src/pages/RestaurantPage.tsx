import { useCallback, useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { Card, ErrorBlock, LoadingBlock, OpenBadge } from '../components/ui';
import { ApiError, getPublicRestaurant, safeExternalUrl } from '../lib/api';
import { formatDateLabel } from '../lib/format';
import {
  activeServicePause,
  formatPeriod,
  formatPeriods,
  hasWeeklyHours,
  openStatusFor,
  servicePauseReason,
  specialDates,
  takeawayStatusFor,
  todayHours,
  useNow,
  weeklyHours,
} from '../lib/hours';
import { useI18n } from '../lib/i18n';
import { restaurantCoverUrl, restaurantLogoUrl } from '../lib/media';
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

export function RestaurantPage() {
  const { restaurantId = '' } = useParams();
  const { t, lang, pick } = useI18n();
  const [restaurant, setRestaurant] = useState<PublicRestaurant | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const now = useNow();

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      setRestaurant(await getPublicRestaurant(restaurantId));
    } catch (err) {
      setError(
        err instanceof ApiError && err.status === 0
          ? t('networkError')
          : t('loadError'),
      );
    } finally {
      setLoading(false);
    }
  }, [restaurantId, t]);

  useEffect(() => {
    void load();
  }, [load]);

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
        <ErrorBlock message={error || t('loadError')} onRetry={() => void load()} />
        <Link to="/" className="mt-4 inline-block text-sm font-semibold text-action no-underline">
          ← {t('backToRestaurants')}
        </Link>
      </main>
    );
  }

  const status = openStatusFor(restaurant, now);
  const takeawayStatus = takeawayStatusFor(restaurant, now);
  const dineInPause = activeServicePause(restaurant, 'dine_in', now);
  const takeawayPause = activeServicePause(restaurant, 'takeaway', now);
  const reservationPause = activeServicePause(restaurant, 'reservation', now);
  const today = todayHours(restaurant, now);
  const todayTakeaway = todayHours(restaurant, now, 'takeaway');
  const weekly = weeklyHours(restaurant);
  const hasHours = hasWeeklyHours(restaurant);
  const specials = specialDates(restaurant, now);
  const cover = restaurantCoverUrl(restaurant);
  const logo = restaurantLogoUrl(restaurant);
  const description = pick(restaurant.description_pt, restaurant.description_en);
  const about = pick(restaurant.about_pt, restaurant.about_en);
  const hoursNote = pick(restaurant.hours_note_pt, restaurant.hours_note_en);
  const dayNames = lang === 'pt' ? DAY_NAMES_PT : DAY_NAMES_EN;
  const websiteUrl = safeExternalUrl(restaurant.website_url);
  const mapUrl = safeExternalUrl(restaurant.map_url);
  const hasContact =
    !!restaurant.address || !!restaurant.phone || !!restaurant.email || !!websiteUrl || !!mapUrl;

  return (
    <main className="mx-auto w-full max-w-4xl px-4 py-6 sm:px-6 sm:py-10">
      <Link to="/" className="text-sm font-semibold text-action no-underline">
        ← {t('backToRestaurants')}
      </Link>

      {cover ? (
        <img
          src={cover}
          alt=""
          className="mt-4 aspect-[16/7] w-full rounded-2xl border border-line object-cover"
        />
      ) : null}

      <section className={`flex flex-col gap-5 sm:flex-row sm:items-start ${cover ? 'mt-6' : 'mt-4'}`}>
        {logo ? (
          <img
            src={logo}
            alt=""
            className="h-20 w-20 rounded-2xl border border-line object-cover sm:h-24 sm:w-24"
          />
        ) : (
          <div className="flex h-20 w-20 shrink-0 items-center justify-center rounded-2xl bg-navy text-3xl font-bold text-white sm:h-24 sm:w-24">
            {restaurant.name.slice(0, 1).toUpperCase()}
          </div>
        )}
        <div className="min-w-0 flex-1">
          <div className="flex flex-wrap items-center gap-2">
            <h1 className="text-2xl font-bold tracking-tight text-navy sm:text-3xl">{restaurant.name}</h1>
            <OpenBadge status={status} />
          </div>
          {description ? (
            <p className="mt-2 text-base leading-relaxed text-muted">{description}</p>
          ) : null}
          <p className="mt-3 text-sm text-navy">
            <span className="font-semibold">{t('todaysHours')}: </span>
            {restaurant.hours_pending ? (
              <span className="text-muted">{hoursNote || t('hoursPending')}</span>
            ) : today.closed ? (
              <span className="font-medium text-warning">{t('closedDay')}</span>
            ) : (
              <span className="text-muted">{formatPeriods(today.periods)}</span>
            )}
          </p>
        </div>
      </section>

      {status === 'paused' ? (
        <p className="mt-5 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {t('dineInPausedNotice')}
          {servicePauseReason(dineInPause, lang) ? ` ${servicePauseReason(dineInPause, lang)}` : ''}
        </p>
      ) : status === 'closed' ? (
        <p className="mt-5 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {t('closedNotice')}
        </p>
      ) : null}
      {takeawayPause ? (
        <p className="mt-3 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {t('takeawayPausedNotice')}
          {servicePauseReason(takeawayPause, lang) ? ` ${servicePauseReason(takeawayPause, lang)}` : ''}
        </p>
      ) : null}
      {reservationPause ? (
        <p className="mt-3 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {t('reservationPausedNotice')}
          {servicePauseReason(reservationPause, lang) ? ` ${servicePauseReason(reservationPause, lang)}` : ''}
        </p>
      ) : null}

      <div className="mt-6 grid gap-3 sm:grid-cols-4">
        <Link
          to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=dine_in`}
          className="inline-flex min-h-12 items-center justify-center rounded-xl bg-action px-4 text-sm font-semibold text-white no-underline hover:bg-action-dark"
        >
          {t('viewMenu')}
        </Link>
        {restaurant.takeaway_enabled && !takeawayPause ? (
          <Link
            to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=takeaway`}
            className="inline-flex min-h-12 items-center justify-center rounded-xl border border-line bg-white px-4 text-sm font-semibold text-navy no-underline hover:bg-page"
          >
            {t('orderTakeaway')}
          </Link>
        ) : (
          <button
            type="button"
            disabled
            className={`inline-flex min-h-12 items-center justify-center rounded-xl border border-line bg-page px-4 text-sm font-semibold ${
              takeawayPause ? 'text-warning' : 'text-muted-light'
            }`}
          >
            {takeawayPause ? t('takeawayPaused') : t('orderTakeaway')}
          </button>
        )}
        {restaurant.reservations_enabled && !reservationPause ? (
          <Link
            to={`/restaurants/${encodeURIComponent(restaurant.id)}/reserve`}
            className="inline-flex min-h-12 items-center justify-center rounded-xl border border-line bg-white px-4 text-sm font-semibold text-navy no-underline hover:bg-page"
          >
            {t('bookTable')}
          </Link>
        ) : (
          <button
            type="button"
            disabled
            className={`inline-flex min-h-12 items-center justify-center rounded-xl border border-line bg-page px-4 text-sm font-semibold ${
              reservationPause ? 'text-warning' : 'text-muted-light'
            }`}
          >
            {reservationPause ? t('pausedNow') : t('bookTable')}
          </button>
        )}
        <a
          href="#contact"
          className="inline-flex min-h-12 items-center justify-center rounded-xl border border-line bg-white px-4 text-sm font-semibold text-navy no-underline hover:bg-page"
        >
          {t('contact')}
        </a>
      </div>

      {!restaurant.takeaway_enabled ? (
        <p className="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-warning">
          {t('takeawayUnavailable')}
        </p>
      ) : null}

      {about ? (
        <Card className="mt-8">
          <h2 className="text-base font-bold text-navy">{t('about')}</h2>
          <p className="mt-3 whitespace-pre-line text-sm leading-relaxed text-muted">{about}</p>
        </Card>
      ) : null}

      <div className="mt-4 grid gap-4 md:grid-cols-2">
        <Card>
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h2 className="text-base font-bold text-navy">{t('todaysHours')}</h2>
            <OpenBadge status={status} />
          </div>
          {restaurant.hours_pending ? (
            <div className="mt-3 text-sm text-muted">
              <p className="font-medium text-navy">{t('hoursPending')}</p>
              <p className="mt-1">{hoursNote || t('hoursPendingHint')}</p>
            </div>
          ) : today.closed ? (
            <p className="mt-3 text-sm text-warning">
              {today.isOverride ? t('closedAllDay') : t('closedDay')}
              {today.reason ? ` · ${today.reason}` : ''}
            </p>
          ) : (
            <div className="mt-3 text-sm text-muted">
              {today.isOverride ? (
                <p className="mb-1 text-xs font-semibold uppercase tracking-wide text-action">
                  {t('specialHours')}
                  {today.reason ? ` · ${today.reason}` : ''}
                </p>
              ) : null}
              {today.periods.map((period, index) => (
                <p key={index}>{formatPeriod(period)}</p>
              ))}
            </div>
          )}
          {restaurant.takeaway_enabled ? (
            <div className="mt-4 border-t border-line pt-3 text-sm">
              <p className="flex items-center gap-2 font-semibold text-navy">
                {t('takeaway')}
                <span
                  className={`rounded-full px-2 py-0.5 text-[11px] font-semibold ${
                    takeawayStatus === 'open'
                      ? 'bg-green-100 text-success'
                      : takeawayStatus === 'closed'
                        ? 'bg-red-100 text-danger'
                        : takeawayStatus === 'paused'
                          ? 'bg-amber-100 text-warning'
                          : 'bg-slate-100 text-muted'
                  }`}
                >
                  {takeawayStatus === 'open'
                    ? t('takeawayOpen')
                    : takeawayStatus === 'closed'
                      ? t('takeawayClosed')
                      : takeawayStatus === 'paused'
                        ? t('takeawayPaused')
                        : t('takeawayHoursUnknown')}
                </span>
              </p>
              {!restaurant.hours_pending ? (
                <p className="mt-1 text-muted">
                  {todayTakeaway.closed ? t('closedDay') : formatPeriods(todayTakeaway.periods)}
                </p>
              ) : null}
              {restaurant.estimated_prep_minutes && restaurant.estimated_prep_minutes > 0 ? (
                <p className="mt-1 text-xs text-muted">
                  {pick('Preparação estimada', 'Estimated preparation')}: ~{restaurant.estimated_prep_minutes} min
                </p>
              ) : null}
            </div>
          ) : null}
        </Card>

        <Card>
          <h2 className="text-base font-bold text-navy">{t('weeklyHours')}</h2>
          {hasHours ? (
            <dl className="mt-3 space-y-2 text-sm">
              {weekly.map(({ day, periods, closed }) => (
                <div
                  key={day}
                  className={`flex items-start justify-between gap-4 ${
                    today.weekday === day ? 'font-semibold text-navy' : ''
                  }`}
                >
                  <dt>{dayNames[day] ?? String(day)}</dt>
                  <dd className="text-right text-muted">
                    {closed ? (
                      <span className="font-medium text-warning">{t('closedDay')}</span>
                    ) : (
                      periods.map((period, index) => <div key={index}>{formatPeriod(period)}</div>)
                    )}
                  </dd>
                </div>
              ))}
            </dl>
          ) : restaurant.hours_pending ? (
            <p className="mt-3 text-sm text-muted">{hoursNote || t('hoursPendingHint')}</p>
          ) : (
            <p className="mt-3 text-sm text-muted">{t('noHours')}</p>
          )}
        </Card>

        <Card>
          <h2 className="text-base font-bold text-navy">{t('specialDates')}</h2>
          {specials.length === 0 ? (
            <p className="mt-3 text-sm text-muted">—</p>
          ) : (
            <ul className="mt-3 space-y-2 text-sm">
              {specials.slice(0, 8).map((item) => (
                <li key={item.date} className="flex items-start justify-between gap-3">
                  <span className="font-medium text-navy">
                    {formatDateLabel(item.date, lang, restaurant.timezone)}
                  </span>
                  <span className="text-right text-muted">
                    {item.closed ? t('closedAllDay') : formatPeriods(item.periods)}
                    {item.reason ? ` · ${item.reason}` : ''}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </Card>

        <Card>
          <h2 className="text-base font-bold text-navy">{t('menu')}</h2>
          <div className="mt-3 flex flex-col gap-2 text-sm">
            <Link
              to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=dine_in`}
              className="inline-flex min-h-10 items-center justify-between rounded-xl border border-line px-3 font-semibold text-navy no-underline hover:bg-page"
            >
              {t('dineInMenu')}
              <span aria-hidden="true">→</span>
            </Link>
            <Link
              to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=takeaway`}
              className="inline-flex min-h-10 items-center justify-between rounded-xl border border-line px-3 font-semibold text-navy no-underline hover:bg-page"
            >
              {t('takeawayMenu')}
              <span aria-hidden="true">→</span>
            </Link>
          </div>
        </Card>
      </div>

      {hasContact ? (
        <section id="contact" className="mt-4 scroll-mt-20">
          <Card>
            <h2 className="text-base font-bold text-navy">{t('contact')}</h2>
            <div className="mt-3 grid gap-3 text-sm sm:grid-cols-2">
              {restaurant.address ? (
                <p className="text-muted">
                  <span className="block font-semibold text-navy">{t('address')}</span>
                  {restaurant.address}
                </p>
              ) : null}
              {restaurant.phone ? (
                <p className="text-muted">
                  <span className="block font-semibold text-navy">{t('phone')}</span>
                  <a href={`tel:${restaurant.phone}`} className="text-action no-underline">
                    {restaurant.phone}
                  </a>
                </p>
              ) : null}
              {restaurant.email ? (
                <p className="text-muted">
                  <span className="block font-semibold text-navy">{t('email')}</span>
                  <a href={`mailto:${restaurant.email}`} className="text-action no-underline">
                    {restaurant.email}
                  </a>
                </p>
              ) : null}
              {websiteUrl ? (
                <p className="text-muted">
                  <span className="block font-semibold text-navy">{t('website')}</span>
                  <a
                    href={websiteUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="break-all text-action no-underline"
                  >
                    {websiteUrl}
                  </a>
                </p>
              ) : null}
            </div>
            {mapUrl ? (
              <a
                href={mapUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="mt-4 inline-flex min-h-10 items-center justify-center rounded-xl bg-navy px-4 text-sm font-semibold text-white no-underline hover:bg-navy-soft"
              >
                {t('directions')}
              </a>
            ) : null}
          </Card>
        </section>
      ) : null}
    </main>
  );
}
