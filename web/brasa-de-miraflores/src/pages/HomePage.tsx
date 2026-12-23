import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Card, EmptyState, ErrorBlock, LoadingBlock, OpenBadge } from '../components/ui';
import { ApiError, listPublicRestaurants } from '../lib/api';
import { formatPeriods, openStatusFor, takeawayStatusFor, todayHours, useNow } from '../lib/hours';
import { useI18n } from '../lib/i18n';
import { restaurantCoverUrl, restaurantLogoUrl } from '../lib/media';
import { isSiteRestaurant, site } from '../site';
import type { PublicRestaurant } from '../types';

export function HomePage() {
  const { t, pick } = useI18n();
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

  return (
    <main className="mx-auto w-full max-w-5xl px-4 py-8 sm:px-6 sm:py-12">
      <section className="mb-8">
        <p className="mb-2 text-xs font-semibold uppercase tracking-widest text-action">
          {t('takeaway')}
        </p>
        <h1 className="text-3xl font-bold tracking-tight text-navy sm:text-4xl">
          {site.brand}
        </h1>
        <p className="mt-2 max-w-2xl text-base leading-relaxed text-muted">
          {t('homeSubtitle')}
        </p>
      </section>

      {loading ? <LoadingBlock /> : null}
      {!loading && error ? <ErrorBlock message={error} onRetry={() => void load()} /> : null}

      {!loading && !error && restaurants.length === 0 ? (
        <EmptyState title={t('noRestaurants')} description={t('noRestaurantsHint')} />
      ) : null}

      {!loading && !error && restaurants.length > 0 ? (
        <div className="grid gap-5 sm:grid-cols-2">
          {restaurants.map((restaurant) => {
            const status = openStatusFor(restaurant, now);
            const takeawayStatus = takeawayStatusFor(restaurant, now);
            const reservationPaused = openStatusFor(restaurant, now, 'reservation') === 'paused';
            const today = todayHours(restaurant, now);
            const cover = restaurantCoverUrl(restaurant);
            const logo = restaurantLogoUrl(restaurant);
            const description = pick(restaurant.description_pt, restaurant.description_en);
            const hoursNote = pick(restaurant.hours_note_pt, restaurant.hours_note_en);
            return (
              <Card key={restaurant.id} className="flex flex-col overflow-hidden p-0">
                {cover ? (
                  <img
                    src={cover}
                    alt=""
                    loading="lazy"
                    className="aspect-[16/7] w-full object-cover"
                  />
                ) : null}
                <div className="flex flex-1 flex-col p-4 sm:p-5">
                  <div className="flex items-start gap-4">
                    {logo ? (
                      <img
                        src={logo}
                        alt=""
                        loading="lazy"
                        className="h-14 w-14 shrink-0 rounded-xl border border-line object-cover"
                      />
                    ) : (
                      <div className="flex h-14 w-14 shrink-0 items-center justify-center rounded-xl bg-navy text-xl font-bold text-white">
                        {restaurant.name.slice(0, 1).toUpperCase()}
                      </div>
                    )}
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <h2 className="text-lg font-bold text-navy">{restaurant.name}</h2>
                        <OpenBadge status={status} />
                      </div>
                      {description ? (
                        <p className="mt-1 text-sm leading-relaxed text-muted">{description}</p>
                      ) : null}
                      {restaurant.address ? (
                        <p className="mt-1.5 text-sm text-muted">{restaurant.address}</p>
                      ) : null}
                      {restaurant.phone ? (
                        <p className="mt-0.5 text-sm text-muted">{restaurant.phone}</p>
                      ) : null}
                    </div>
                  </div>

                  <p className="mt-3 text-xs text-muted">
                    <span className="font-semibold text-navy">{t('todaysHours')}: </span>
                    {restaurant.hours_pending ? (
                      hoursNote || t('hoursPending')
                    ) : today.closed ? (
                      <span className="font-medium text-warning">{t('closedDay')}</span>
                    ) : (
                      formatPeriods(today.periods)
                    )}
                  </p>

                  {restaurant.takeaway_enabled ? (
                    <p className="mt-1.5 flex items-center gap-2 text-xs text-muted">
                      <span
                        className={`inline-block h-2 w-2 rounded-full ${
                          takeawayStatus === 'open'
                            ? 'bg-success'
                            : takeawayStatus === 'closed'
                              ? 'bg-danger'
                              : 'bg-muted-light'
                        }`}
                      />
                      {takeawayStatus === 'open'
                        ? t('takeawayOpen')
                        : takeawayStatus === 'closed'
                          ? t('takeawayClosed')
                          : takeawayStatus === 'paused'
                            ? t('takeawayPaused')
                            : t('takeawayHoursUnknown')}
                    </p>
                  ) : (
                    <p className="mt-3 rounded-lg bg-amber-50 px-3 py-2 text-xs font-medium text-warning">
                      {t('takeawayUnavailable')}
                    </p>
                  )}

                  <div className="mt-4 flex flex-wrap gap-2">
                    <Link
                      to={`/restaurants/${encodeURIComponent(restaurant.id)}`}
                      className="inline-flex min-h-10 items-center justify-center rounded-xl bg-action px-3.5 text-sm font-semibold text-white no-underline hover:bg-action-dark"
                    >
                      {pick('Ver Menu', 'View Menu')}
                    </Link>
                    {restaurant.takeaway_enabled ? (

                      takeawayStatus === 'paused' ? (

                        <button

                          type="button"

                          disabled

                          className="inline-flex min-h-10 items-center justify-center rounded-xl border border-line bg-page px-3.5 text-sm font-semibold text-warning"

                        >

                          {t('takeawayPaused')}

                        </button>

                      ) : (

                        <Link

                          to={`/restaurants/${encodeURIComponent(restaurant.id)}/menu?type=takeaway`}

                          className="inline-flex min-h-10 items-center justify-center rounded-xl border border-line px-3.5 text-sm font-semibold text-navy no-underline hover:bg-page"

                        >

                          {pick('Encomendar Takeaway', 'Order Takeaway')}

                        </Link>

                      )

                    ) : null}
                    {restaurant.reservations_enabled ? (

                      reservationPaused ? (

                        <button

                          type="button"

                          disabled

                          className="inline-flex min-h-10 items-center justify-center rounded-xl border border-line bg-page px-3.5 text-sm font-semibold text-warning"

                        >

                          {t('pausedNow')}

                        </button>

                      ) : (

                        <Link

                          to={`/restaurants/${encodeURIComponent(restaurant.id)}/reserve`}

                          className="inline-flex min-h-10 items-center justify-center rounded-xl border border-line px-3.5 text-sm font-semibold text-navy no-underline hover:bg-page"

                        >

                          {pick('Reservar Mesa', 'Book Table')}

                        </Link>

                      )

                    ) : null}
                  </div>
                </div>
              </Card>
            );
          })}
        </div>
      ) : null}
    </main>
  );
}
