import { useEffect, useState } from 'react';
import { addDays, todayInTimezone } from './format';
import type { OpeningPeriod, PublicRestaurant, ServicePause } from '../types';

export type OpenStatus = 'open' | 'closed' | 'unknown' | 'paused';

export interface DayPeriod {
  opens_at: string;
  closes_at: string;
}

export interface DaySchedule {
  date: string;
  weekday: number;
  periods: DayPeriod[];
  closed: boolean;
  isOverride: boolean;
  reason: string;
}

export interface WeeklyDay {
  day: number;
  periods: DayPeriod[];
  closed: boolean;
}

export interface SpecialDate {
  date: string;
  closed: boolean;
  periods: DayPeriod[];
  reason: string;
}

export const WEEKDAY_ORDER = [1, 2, 3, 4, 5, 6, 0];

function parseMinutes(value: string): number | null {
  const match = /^(\d{1,2}):(\d{2})/.exec((value ?? '').trim());
  if (!match) return null;
  const hours = Number(match[1]);
  const minutes = Number(match[2]);
  if (hours < 0 || hours > 23 || minutes < 0 || minutes > 59) return null;
  return hours * 60 + minutes;
}

function weekdayOf(dateIso: string): number {
  const [y, m, d] = dateIso.split('-').map(Number);
  return new Date(Date.UTC(y, (m || 1) - 1, d || 1, 12)).getUTCDay();
}

interface LocalNow {
  date: string;
  minutes: number;
}

function localNow(timezone: string, at: Date): LocalNow {
  try {
    const parts = new Intl.DateTimeFormat('en-CA', {
      timeZone: timezone || undefined,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      hourCycle: 'h23',
    }).formatToParts(at);
    const get = (type: string) => parts.find((part) => part.type === type)?.value ?? '';
    const year = get('year');
    const month = get('month');
    const day = get('day');
    const hour = Number(get('hour'));
    const minute = Number(get('minute'));
    if (!year || !month || !day || Number.isNaN(hour) || Number.isNaN(minute)) {
      throw new Error('invalid parts');
    }
    return { date: `${year}-${month}-${day}`, minutes: hour * 60 + minute };
  } catch {
    const hour = at.getHours();
    const minute = at.getMinutes();
    const year = at.getFullYear();
    const month = String(at.getMonth() + 1).padStart(2, '0');
    const day = String(at.getDate()).padStart(2, '0');
    return { date: `${year}-${month}-${day}`, minutes: hour * 60 + minute };
  }
}

function sortPeriods(periods: DayPeriod[]): DayPeriod[] {
  return [...periods].sort((a, b) => {
    const ao = parseMinutes(a.opens_at) ?? 0;
    const bo = parseMinutes(b.opens_at) ?? 0;
    if (ao !== bo) return ao - bo;
    return (parseMinutes(a.closes_at) ?? 0) - (parseMinutes(b.closes_at) ?? 0);
  });
}

function weeklyPeriods(restaurant: PublicRestaurant): OpeningPeriod[] {
  if ((restaurant.opening_periods ?? []).length > 0) {
    return restaurant.opening_periods;
  }
  const legacy: OpeningPeriod[] = [];
  for (const hour of restaurant.opening_hours ?? []) {
    if (hour.closed) continue;
    legacy.push({
      id: `${hour.day_of_week}-${hour.service}-${hour.opens_at}-${hour.closes_at}`,
      day_of_week: hour.day_of_week,
      opens_at: hour.opens_at,
      closes_at: hour.closes_at,
      sort_order: hour.service === 'dinner' ? 1 : 0,
    });
  }
  return legacy;
}

function selectServiceRows<T extends { service?: string }>(rows: T[], service: string): T[] {
  if (!service || service === 'all' || rows.length === 0) return rows;
  const exact = rows.filter((row) => (row.service || 'all') === service);
  if (exact.length > 0) return exact;
  return rows.filter((row) => (row.service || 'all') === 'all');
}

export function resolveDay(
  restaurant: PublicRestaurant,
  date: string,
  weekday = weekdayOf(date),
  service: 'dine_in' | 'takeaway' | 'reservation' | 'all' = 'dine_in',
): DaySchedule {
  const dayOverrides = (restaurant.date_overrides ?? []).filter((item) => item.date === date);
  const overrides = selectServiceRows(dayOverrides, service);
  if (overrides.length > 0) {
    if (overrides.some((item) => item.closed)) {
      const closedOverride = overrides.find((item) => item.closed);
      return {
        date,
        weekday,
        periods: [],
        closed: true,
        isOverride: true,
        reason: closedOverride?.reason ?? '',
      };
    }
    const periods = sortPeriods(
      overrides
        .filter((item) => item.opens_at && item.closes_at)
        .map((item) => ({ opens_at: item.opens_at, closes_at: item.closes_at })),
    );
    const reasonOverride = overrides.find((item) => item.reason);
    return {
      date,
      weekday,
      periods,
      closed: periods.length === 0,
      isOverride: true,
      reason: reasonOverride?.reason ?? '',
    };
  }
  const closure = (restaurant.closures ?? []).find((item) => item.closure_date === date);
  if (closure && (service === 'all' || service === 'dine_in')) {
    return { date, weekday, periods: [], closed: true, isOverride: true, reason: closure.reason };
  }
  const dayRows = weeklyPeriods(restaurant).filter((item) => item.day_of_week === weekday);
  const periods = sortPeriods(
    selectServiceRows(dayRows, service).map((item) => ({
      opens_at: item.opens_at,
      closes_at: item.closes_at,
    })),
  );
  return { date, weekday, periods, closed: periods.length === 0, isOverride: false, reason: '' };
}

export function isOpenAt(
  restaurant: PublicRestaurant,
  at: Date,
  service: 'dine_in' | 'takeaway' | 'reservation' | 'all' = 'dine_in',
): boolean {
  if (restaurant.hours_pending) return false;
  const now = localNow(restaurant.timezone, at);
  for (const offset of [0, 1]) {
    const date = addDays(now.date, -offset);
    const schedule = resolveDay(restaurant, date, undefined, service);
    if (schedule.closed) continue;
    for (const period of schedule.periods) {
      const opens = parseMinutes(period.opens_at);
      const closes = parseMinutes(period.closes_at);
      if (opens === null || closes === null || opens === closes) continue;
      if (closes > opens) {
        if (offset === 0 && now.minutes >= opens && now.minutes < closes) return true;
      } else if (offset === 0) {
        if (now.minutes >= opens) return true;
      } else if (now.minutes < closes) {
        return true;
      }
    }
  }
  return false;
}

export function activeServicePause(
  restaurant: PublicRestaurant,
  service: 'dine_in' | 'takeaway' | 'reservation' | 'all' = 'all',
  at: Date = new Date(),
): ServicePause | null {
  const now = at.getTime();
  for (const pause of restaurant.service_pauses ?? []) {
    if (pause.ended_at) continue;
    if (pause.service !== 'all' && service !== 'all' && pause.service !== service) continue;
    if (service === 'all' && pause.service !== 'all' && pause.service !== 'dine_in' && pause.service !== 'takeaway' && pause.service !== 'reservation') continue;
    const starts = Date.parse(pause.starts_at);
    const ends = Date.parse(pause.ends_at);
    if (!Number.isNaN(starts) && !Number.isNaN(ends) && starts <= now && now < ends) {
      return pause;
    }
  }
  return null;
}

export function servicePauseReason(pause: ServicePause | null, lang: 'pt' | 'en'): string {
  if (!pause) return '';
  return lang === 'pt' ? pause.reason_pt || pause.reason_en : pause.reason_en || pause.reason_pt;
}

export function openStatusFor(
  restaurant: PublicRestaurant,
  at: Date = new Date(),
  service: 'dine_in' | 'takeaway' | 'reservation' | 'all' = 'dine_in',
): OpenStatus {
  if (service === 'reservation' && restaurant.reservation_paused) return 'paused';
  if (service === 'takeaway' && restaurant.takeaway_paused) return 'paused';
  if ((service === 'dine_in' || service === 'all') && restaurant.dine_in_paused) return 'paused';
  if (restaurant.hours_pending) return 'unknown';
  if (service === 'takeaway') {
    const server = restaurant.takeaway_open_status;
    if (server === 'paused') return 'paused';
    if (server === 'open' || server === 'closed' || server === 'unknown') {
      if (server !== 'unknown') return server;
    }
    const hasTakeaway =
      (restaurant.opening_periods ?? []).some((p) => p.service === 'takeaway') ||
      (restaurant.date_overrides ?? []).some((o) => o.service === 'takeaway');
    if (!hasTakeaway && (server === 'unknown' || server === undefined)) {
      // Fall back to the shared schedule without overriding an explicit unknown.
      const shared = hasWeeklyHours(restaurant, 'takeaway') || (restaurant.date_overrides ?? []).length > 0;
      if (shared) return isOpenAt(restaurant, at, 'takeaway') ? 'open' : 'closed';
    }
  }
  const hasSchedule =
    (restaurant.opening_periods ?? []).some(
      (period) => service === 'all' || !period.service || period.service === 'all' || period.service === service,
    ) ||
    (restaurant.date_overrides ?? []).some(
      (override) =>
        service === 'all' || !override.service || override.service === 'all' || override.service === service,
    );
  if (!hasSchedule) {
    if (restaurant.open_status === 'open' || restaurant.open_status === 'closed') {
      return restaurant.open_status;
    }
    return restaurant.open_now ? 'open' : 'closed';
  }
  return isOpenAt(restaurant, at, service) ? 'open' : 'closed';
}

export function takeawayStatusFor(restaurant: PublicRestaurant, at: Date = new Date()): OpenStatus {
  return openStatusFor(restaurant, at, 'takeaway');
}

export function todayHours(
  restaurant: PublicRestaurant,
  at: Date = new Date(),
  service: 'dine_in' | 'takeaway' | 'reservation' | 'all' = 'dine_in',
): DaySchedule {
  const now = localNow(restaurant.timezone, at);
  return resolveDay(restaurant, now.date, undefined, service);
}

export function weeklyHours(
  restaurant: PublicRestaurant,
  service: 'dine_in' | 'takeaway' | 'reservation' | 'all' = 'dine_in',
): WeeklyDay[] {
  const periods = weeklyPeriods(restaurant);
  return WEEKDAY_ORDER.map((day) => {
    const dayRows = periods.filter((item) => item.day_of_week === day);
    const dayPeriods = sortPeriods(
      selectServiceRows(dayRows, service).map((item) => ({
        opens_at: item.opens_at,
        closes_at: item.closes_at,
      })),
    );
    return { day, periods: dayPeriods, closed: dayPeriods.length === 0 };
  });
}

export function hasWeeklyHours(
  restaurant: PublicRestaurant,
  service: 'dine_in' | 'takeaway' | 'reservation' | 'all' = 'dine_in',
): boolean {
  return weeklyHours(restaurant, service).some((day) => day.periods.length > 0);
}

export function specialDates(restaurant: PublicRestaurant, at: Date = new Date()): SpecialDate[] {
  const today = todayInTimezone(restaurant.timezone || '');
  const grouped = new Map<string, SpecialDate>();
  for (const item of restaurant.date_overrides ?? []) {
    if (!item.date) continue;
    const existing = grouped.get(item.date) ?? {
      date: item.date,
      closed: false,
      periods: [],
      reason: '',
    };
    if (item.closed) {
      existing.closed = true;
      existing.periods = [];
    } else if (!existing.closed && item.opens_at && item.closes_at) {
      existing.periods.push({ opens_at: item.opens_at, closes_at: item.closes_at });
    }
    if (item.reason) existing.reason = item.reason;
    grouped.set(item.date, existing);
  }
  if (grouped.size === 0) {
    for (const closure of restaurant.closures ?? []) {
      if (!closure.closure_date) continue;
      grouped.set(closure.closure_date, {
        date: closure.closure_date,
        closed: true,
        periods: [],
        reason: closure.reason,
      });
    }
  }
  return [...grouped.values()]
    .map((item) => ({
      ...item,
      periods: sortPeriods(item.periods),
      closed: item.closed || item.periods.length === 0,
    }))
    .filter((item) => item.date >= today)
    .sort((a, b) => a.date.localeCompare(b.date));
}

export function formatPeriod(period: DayPeriod): string {
  return `${period.opens_at} – ${period.closes_at}`;
}

export function formatPeriods(periods: DayPeriod[]): string {
  if (periods.length === 0) return '';
  return periods.map(formatPeriod).join(' · ');
}

export function useNow(intervalMs = 60000): Date {
  const [now, setNow] = useState(() => new Date());
  useEffect(() => {
    const timer = window.setInterval(() => setNow(new Date()), intervalMs);
    return () => window.clearInterval(timer);
  }, [intervalMs]);
  return now;
}
