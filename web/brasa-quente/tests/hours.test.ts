import { afterEach, describe, expect, it, vi } from 'vitest';
import {
  activeServicePause,
  formatPeriod,
  formatPeriods,
  hasWeeklyHours,
  isOpenAt,
  openStatusFor,
  resolveDay,
  servicePauseReason,
  specialDates,
  takeawayStatusFor,
  todayHours,
  weeklyHours,
} from '../src/lib/hours';
import type {
  Closure,
  DateOverride,
  OpeningPeriod,
  PublicRestaurant,
  ServicePause,
} from '../src/types';

function makeRestaurant(overrides: Partial<PublicRestaurant> = {}): PublicRestaurant {
  return {
    id: 'r1',
    name: 'Test Bistro',
    currency: 'EUR',
    timezone: 'UTC',
    takeaway_enabled: true,
    reservations_enabled: true,
    qr_ordering_enabled: false,
    open_now: false,
    open_status: 'closed',
    takeaway_open_status: undefined,
    dine_in_paused: false,
    takeaway_paused: false,
    reservation_paused: false,
    service_pauses: [],
    opening_hours: [],
    closures: [],
    opening_periods: [],
    date_overrides: [],
    hours_pending: false,
    ...overrides,
  } as unknown as PublicRestaurant;
}

function period(
  day: number,
  opens: string,
  closes: string,
  service = 'all',
  sortOrder = 0,
): OpeningPeriod {
  return {
    id: `${day}-${service}-${opens}-${closes}`,
    service,
    day_of_week: day,
    opens_at: opens,
    closes_at: closes,
    sort_order: sortOrder,
  };
}

function override(
  date: string,
  closed: boolean,
  opens = '',
  closes = '',
  service = 'all',
  reason = '',
): DateOverride {
  return {
    id: `${date}-${service}-${closed}`,
    service,
    date,
    closed,
    opens_at: opens,
    closes_at: closes,
    reason,
    sort_order: 0,
  };
}

function closure(date: string, reason = 'Feriado'): Closure {
  return { id: date, closure_date: date, reason, created_at: '2026-01-01T00:00:00Z' };
}

function pause(overrides: Partial<ServicePause> = {}): ServicePause {
  return {
    id: 'pause-1',
    restaurant_id: 'r1',
    service: 'all',
    reason_pt: 'Pausa',
    reason_en: 'Break',
    starts_at: '2026-12-27T10:00:00Z',
    ends_at: '2026-12-27T12:00:00Z',
    ended_at: null,
    created_at: '2026-12-27T09:00:00Z',
    active: true,
    ...overrides,
  };
}

const saturday = new Date('2026-12-26T12:00:00Z');
const sunday = new Date('2026-12-27T12:00:00Z');

afterEach(() => {
  vi.useRealTimers();
});

describe('resolveDay', () => {
  it('sorts weekly periods and uses the requested weekday', () => {
    const restaurant = makeRestaurant({
      opening_periods: [
        period(6, '18:00', '22:30', 'all', 1),
        period(6, '11:30', '15:00', 'all', 0),
        period(0, '12:00', '16:00'),
      ],
    });

    const day = resolveDay(restaurant, '2026-12-26');
    expect(day.weekday).toBe(6);
    expect(day.closed).toBe(false);
    expect(day.isOverride).toBe(false);
    expect(day.periods).toEqual([
      { opens_at: '11:30', closes_at: '15:00' },
      { opens_at: '18:00', closes_at: '22:30' },
    ]);

    const closedDay = resolveDay(restaurant, '2026-12-28');
    expect(closedDay.closed).toBe(true);
    expect(closedDay.periods).toEqual([]);
  });

  it('prefers service-specific rows and falls back to all', () => {
    const restaurant = makeRestaurant({
      opening_periods: [
        period(6, '11:30', '15:00', 'all'),
        period(6, '09:00', '10:00', 'takeaway'),
      ],
    });

    expect(resolveDay(restaurant, '2026-12-26', 6, 'takeaway').periods).toEqual([
      { opens_at: '09:00', closes_at: '10:00' },
    ]);
    expect(resolveDay(restaurant, '2026-12-26', 6, 'dine_in').periods).toEqual([
      { opens_at: '11:30', closes_at: '15:00' },
    ]);
    expect(resolveDay(restaurant, '2026-12-26', 6, 'reservation').periods).toEqual([
      { opens_at: '11:30', closes_at: '15:00' },
    ]);
  });

  it('falls back to legacy opening_hours when periods are absent', () => {
    const restaurant = makeRestaurant({
      opening_hours: [
        {
          day_of_week: 6,
          service: 'lunch',
          opens_at: '12:00',
          closes_at: '15:00',
          closed: false,
        },
        {
          day_of_week: 6,
          service: 'dinner',
          opens_at: '19:00',
          closes_at: '23:00',
          closed: false,
        },
        {
          day_of_week: 6,
          service: 'closed',
          opens_at: '00:00',
          closes_at: '00:00',
          closed: true,
        },
      ],
    });
    const day = resolveDay(restaurant, '2026-12-26');
    expect(day.periods).toEqual([
      { opens_at: '12:00', closes_at: '15:00' },
      { opens_at: '19:00', closes_at: '23:00' },
    ]);
  });

  it('applies closed and special date overrides', () => {
    const restaurant = makeRestaurant({
      opening_periods: [period(5, '11:30', '15:00')],
      date_overrides: [
        override('2026-12-25', true, '', '', 'all', 'Natal'),
        override('2026-12-26', false, '18:00', '23:00', 'all', 'Especial'),
      ],
    });

    const closed = resolveDay(restaurant, '2026-12-25', 5);
    expect(closed).toMatchObject({
      closed: true,
      isOverride: true,
      periods: [],
      reason: 'Natal',
    });

    const special = resolveDay(restaurant, '2026-12-26', 6);
    expect(special).toMatchObject({
      closed: false,
      isOverride: true,
      reason: 'Especial',
    });
    expect(special.periods).toEqual([{ opens_at: '18:00', closes_at: '23:00' }]);
  });

  it('honors legacy closures for dine-in/all but not takeaway', () => {
    const restaurant = makeRestaurant({
      opening_periods: [period(5, '11:30', '15:00', 'takeaway')],
      closures: [closure('2026-12-25')],
    });
    expect(resolveDay(restaurant, '2026-12-25', 5, 'dine_in').closed).toBe(true);
    expect(resolveDay(restaurant, '2026-12-25', 5, 'takeaway').closed).toBe(false);
  });
});

describe('isOpenAt', () => {
  const restaurant = makeRestaurant({
    opening_periods: [
      period(6, '11:30', '15:00'),
      period(6, '18:00', '22:30'),
      period(6, '22:00', '02:00'),
    ],
  });

  it('treats closing time as exclusive', () => {
    expect(isOpenAt(restaurant, new Date('2026-12-26T11:29:00Z'))).toBe(false);
    expect(isOpenAt(restaurant, new Date('2026-12-26T11:30:00Z'))).toBe(true);
    expect(isOpenAt(restaurant, new Date('2026-12-26T14:59:00Z'))).toBe(true);
    expect(isOpenAt(restaurant, new Date('2026-12-26T15:00:00Z'))).toBe(false);
  });

  it('handles overnight periods into the next day', () => {
    expect(isOpenAt(restaurant, new Date('2026-12-26T23:00:00Z'))).toBe(true);
    expect(isOpenAt(restaurant, new Date('2026-12-27T01:30:00Z'))).toBe(true);
    expect(isOpenAt(restaurant, new Date('2026-12-27T02:00:00Z'))).toBe(false);
    expect(isOpenAt(restaurant, new Date('2026-12-27T21:30:00Z'))).toBe(false);
  });

  it('uses the restaurant timezone', () => {
    const tokyo = makeRestaurant({
      timezone: 'Asia/Tokyo',
      opening_periods: [period(0, '11:30', '15:00', 'all')],
    });
    // 2026-12-27 03:00 UTC is Sunday 12:00 in Tokyo.
    expect(isOpenAt(tokyo, new Date('2026-12-27T03:00:00Z'))).toBe(true);
    // 2026-12-27 07:00 UTC is Sunday 16:00 in Tokyo.
    expect(isOpenAt(tokyo, new Date('2026-12-27T07:00:00Z'))).toBe(false);
  });

  it('returns false while hours are pending', () => {
    expect(isOpenAt({ ...restaurant, hours_pending: true }, saturday)).toBe(false);
  });
});

describe('openStatusFor and takeawayStatusFor', () => {
  it('reports paused states before evaluating schedules', () => {
    expect(
      openStatusFor(makeRestaurant({ dine_in_paused: true, opening_periods: [period(6, '00:00', '23:59')] }), saturday),
    ).toBe('paused');
    expect(
      openStatusFor(
        makeRestaurant({ takeaway_paused: true, opening_periods: [period(6, '00:00', '23:59')] }),
        saturday,
        'takeaway',
      ),
    ).toBe('paused');
    expect(
      openStatusFor(
        makeRestaurant({ reservation_paused: true, opening_periods: [period(6, '00:00', '23:59')] }),
        saturday,
        'reservation',
      ),
    ).toBe('paused');
    expect(openStatusFor(makeRestaurant({ hours_pending: true }), saturday)).toBe('unknown');
  });

  it('uses server takeaway status when explicit', () => {
    const base = makeRestaurant({ opening_periods: [period(6, '11:30', '15:00')] });
    expect(
      takeawayStatusFor({ ...base, takeaway_open_status: 'open' }, new Date('2026-12-26T20:00:00Z')),
    ).toBe('open');
    expect(
      takeawayStatusFor({ ...base, takeaway_open_status: 'closed' }, saturday),
    ).toBe('closed');
    expect(
      takeawayStatusFor({ ...base, takeaway_open_status: 'paused' }, saturday),
    ).toBe('paused');
  });

  it('evaluates takeaway schedules and shared fallback', () => {
    const withTakeaway = makeRestaurant({
      opening_periods: [
        period(6, '11:30', '15:00', 'all'),
        period(6, '09:00', '10:00', 'takeaway'),
      ],
    });
    expect(takeawayStatusFor(withTakeaway, new Date('2026-12-26T09:30:00Z'))).toBe('open');
    expect(takeawayStatusFor(withTakeaway, saturday)).toBe('closed');

    const sharedOnly = makeRestaurant({
      opening_periods: [period(6, '11:30', '15:00', 'all')],
      takeaway_open_status: 'unknown',
    });
    expect(takeawayStatusFor(sharedOnly, saturday)).toBe('open');
    expect(takeawayStatusFor(sharedOnly, new Date('2026-12-26T20:00:00Z'))).toBe('closed');
  });

  it('falls back to server flags when no schedule exists', () => {
    expect(openStatusFor(makeRestaurant({ open_status: 'open' }), saturday)).toBe('open');
    expect(openStatusFor(makeRestaurant({ open_status: 'closed', open_now: true }), saturday)).toBe('closed');
    expect(openStatusFor(makeRestaurant({ open_status: 'unknown', open_now: true }), saturday)).toBe('open');
    expect(openStatusFor(makeRestaurant({ open_status: 'unknown', open_now: false }), saturday)).toBe('closed');
  });
});

describe('weekly and today hours', () => {
  it('orders weekdays Monday first and applies service selection', () => {
    const restaurant = makeRestaurant({
      opening_periods: [
        period(0, '09:00', '12:00'),
        period(1, '11:30', '15:00'),
        period(1, '18:00', '22:00', 'takeaway'),
      ],
    });
    const week = weeklyHours(restaurant, 'dine_in');
    expect(week.map((d) => d.day)).toEqual([1, 2, 3, 4, 5, 6, 0]);
    expect(week[0].periods).toEqual([{ opens_at: '11:30', closes_at: '15:00' }]);
    expect(week[1].closed).toBe(true);
    expect(week[6].periods).toEqual([{ opens_at: '09:00', closes_at: '12:00' }]);
    expect(hasWeeklyHours(restaurant, 'dine_in')).toBe(true);
    expect(hasWeeklyHours(makeRestaurant(), 'dine_in')).toBe(false);
  });

  it('resolves today in the restaurant timezone', () => {
    const tokyo = makeRestaurant({
      timezone: 'Asia/Tokyo',
      opening_periods: [period(0, '11:30', '15:00')],
    });
    // 2026-12-26 23:30 UTC is Sunday 08:30 in Tokyo.
    const today = todayHours(tokyo, new Date('2026-12-26T23:30:00Z'));
    expect(today.date).toBe('2026-12-27');
    expect(today.weekday).toBe(0);
    expect(today.periods).toEqual([{ opens_at: '11:30', closes_at: '15:00' }]);
  });

  it('formats periods for display', () => {
    expect(formatPeriod({ opens_at: '11:30', closes_at: '15:00' })).toBe('11:30 – 15:00');
    expect(formatPeriods([])).toBe('');
    expect(
      formatPeriods([
        { opens_at: '11:30', closes_at: '15:00' },
        { opens_at: '18:00', closes_at: '22:30' },
      ]),
    ).toBe('11:30 – 15:00 · 18:00 – 22:30');
  });
});

describe('service pauses', () => {
  it('matches active pauses at the start boundary and excludes the end', () => {
    const restaurant = makeRestaurant({ service_pauses: [pause()] });
    expect(activeServicePause(restaurant, 'dine_in', new Date('2026-12-27T09:59:59Z'))).toBeNull();
    expect(activeServicePause(restaurant, 'dine_in', new Date('2026-12-27T10:00:00Z'))?.id).toBe('pause-1');
    expect(activeServicePause(restaurant, 'dine_in', new Date('2026-12-27T11:59:59Z'))?.id).toBe('pause-1');
    expect(activeServicePause(restaurant, 'dine_in', new Date('2026-12-27T12:00:00Z'))).toBeNull();
  });

  it('respects service scope and ended pauses', () => {
    const at = new Date('2026-12-27T11:00:00Z');
    const takeawayPause = makeRestaurant({
      service_pauses: [pause({ service: 'takeaway' })],
    });
    expect(activeServicePause(takeawayPause, 'takeaway', at)?.id).toBe('pause-1');
    expect(activeServicePause(takeawayPause, 'dine_in', at)).toBeNull();
    expect(activeServicePause(takeawayPause, 'all', at)?.id).toBe('pause-1');

    const ended = makeRestaurant({
      service_pauses: [pause({ ended_at: '2026-12-27T10:30:00Z' })],
    });
    expect(activeServicePause(ended, 'takeaway', at)).toBeNull();

    const invalid = makeRestaurant({
      service_pauses: [pause({ starts_at: 'not-a-date' })],
    });
    expect(activeServicePause(invalid, 'takeaway', at)).toBeNull();
  });

  it('returns the reason in the requested language with fallback', () => {
    expect(servicePauseReason(pause(), 'pt')).toBe('Pausa');
    expect(servicePauseReason(pause(), 'en')).toBe('Break');
    expect(servicePauseReason(pause({ reason_pt: '' }), 'pt')).toBe('Break');
    expect(servicePauseReason(pause({ reason_en: '' }), 'en')).toBe('Pausa');
    expect(servicePauseReason(null, 'en')).toBe('');
  });
});

describe('specialDates', () => {
  it('filters to upcoming dates and groups override periods per date', () => {
    vi.useFakeTimers();
    vi.setSystemTime(new Date('2026-12-27T12:00:00Z'));
    const restaurant = makeRestaurant({
      timezone: 'UTC',
      date_overrides: [
        override('2026-12-24', true, '', '', 'all', 'Passado'),
        override('2026-12-31', false, '18:00', '23:00', 'all', 'Réveillon'),
        override('2026-12-28', false, '18:00', '23:00', 'all', 'Especial'),
        override('2026-12-28', false, '12:00', '15:00', 'all', 'Especial'),
        override('2026-12-28', false, '19:00', '21:00', 'takeaway', 'Especial'),
        override('2027-01-02', true, '', '', 'all', ''),
      ],
    });
    const dates = specialDates(restaurant);
    expect(dates.map((d) => d.date)).toEqual(['2026-12-28', '2026-12-31', '2027-01-02']);
    expect(dates[0].periods).toEqual([
      { opens_at: '12:00', closes_at: '15:00' },
      { opens_at: '18:00', closes_at: '23:00' },
      { opens_at: '19:00', closes_at: '21:00' },
    ]);
    expect(dates[0].closed).toBe(false);
    expect(dates[0].reason).toBe('Especial');
    expect(dates[2].closed).toBe(true);
  });

  it('a closed override wins over open periods on the same date', () => {
    vi.useFakeTimers();
    vi.setSystemTime(new Date('2026-12-27T12:00:00Z'));
    const restaurant = makeRestaurant({
      date_overrides: [
        override('2026-12-28', false, '18:00', '23:00', 'all', 'Aberto'),
        override('2026-12-28', true, '', '', 'all', 'Fechado'),
      ],
    });
    const [date] = specialDates(restaurant);
    expect(date.closed).toBe(true);
    expect(date.periods).toEqual([]);
    expect(date.reason).toBe('Fechado');
  });

  it('falls back to legacy closures when no overrides exist', () => {
    vi.useFakeTimers();
    vi.setSystemTime(new Date('2026-12-27T12:00:00Z'));
    const restaurant = makeRestaurant({
      closures: [closure('2026-12-25', 'Natal'), closure('2027-01-01', 'Ano Novo')],
    });
    const dates = specialDates(restaurant);
    expect(dates).toHaveLength(1);
    expect(dates[0]).toMatchObject({
      date: '2027-01-01',
      closed: true,
      periods: [],
      reason: 'Ano Novo',
    });
  });

  it('handles empty and malformed entries', () => {
    vi.useFakeTimers();
    vi.setSystemTime(new Date('2026-12-27T12:00:00Z'));
    expect(specialDates(makeRestaurant())).toEqual([]);
    const restaurant = makeRestaurant({
      date_overrides: [
        override('', true),
        override('2026-12-28', false, '', '', 'all', 'Vazio'),
      ],
    });
    const dates = specialDates(restaurant);
    expect(dates).toHaveLength(1);
    expect(dates[0].closed).toBe(true);
    expect(dates[0].periods).toEqual([]);
  });
});
