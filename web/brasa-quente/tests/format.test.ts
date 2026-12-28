import { describe, expect, it } from 'vitest';
import {
  addDays,
  formatDateLabel,
  formatDateTime,
  formatMoney,
  formatTime,
  todayInTimezone,
} from '../src/lib/format';

describe('formatMoney', () => {
  it('uses pt-PT EUR formatting by default', () => {
    const expected = new Intl.NumberFormat('pt-PT', {
      style: 'currency',
      currency: 'EUR',
    }).format(12.5);
    expect(formatMoney(1250)).toBe(expected);
  });

  it('uses en-GB formatting for English', () => {
    const expected = new Intl.NumberFormat('en-GB', {
      style: 'currency',
      currency: 'USD',
    }).format(12.5);
    expect(formatMoney(1250, 'USD', 'en')).toBe(expected);
  });

  it('falls back to plain decimal output for an invalid currency', () => {
    expect(formatMoney(1250, 'NOTACURRENCY', 'pt')).toBe('12.50 NOTACURRENCY');
    expect(formatMoney(-5, 'NOTACURRENCY', 'pt')).toBe('-0.05 NOTACURRENCY');
  });
});

describe('date and time formatting', () => {
  it('returns empty strings for null or missing values', () => {
    expect(formatDateTime(null, 'UTC', 'en')).toBe('');
    expect(formatTime(null, 'UTC', 'en')).toBe('');
    expect(formatTime(undefined as unknown as string, 'UTC', 'en')).toBe('');
  });

  it('returns invalid input verbatim', () => {
    expect(formatDateTime('not-a-date', 'UTC', 'en')).toBe('not-a-date');
    expect(formatTime('not-a-date', 'UTC', 'en')).toBe('not-a-date');
  });

  it('formats instants in the requested timezone', () => {
    const iso = '2026-12-27T10:05:00Z';
    const utc = formatDateTime(iso, 'UTC', 'en');
    expect(utc).toContain('2026');
    expect(utc).toContain('10:05');

    const lisbon = formatDateTime(iso, 'Europe/Lisbon', 'en');
    expect(lisbon).toContain('10:05');

    expect(formatTime(iso, 'UTC', 'en')).toContain('10:05');
    expect(formatTime(iso, 'America/New_York', 'en')).toContain('05:05');
  });

  it('formats date-only labels from calendar dates', () => {
    const label = formatDateLabel('2026-12-27', 'en', 'UTC');
    expect(label).toContain('27');
    expect(label).toContain('Dec');
  });

  it('computes today in a timezone', () => {
    expect(todayInTimezone('UTC')).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    expect(todayInTimezone('Invalid/Zone')).toMatch(/^\d{4}-\d{2}-\d{2}$/);
  });
});

describe('addDays', () => {
  it('crosses month, year and leap day boundaries', () => {
    expect(addDays('2026-12-31', 1)).toBe('2027-01-01');
    expect(addDays('2026-03-01', -1)).toBe('2026-02-28');
    expect(addDays('2028-03-01', -1)).toBe('2028-02-29');
    expect(addDays('2026-12-27', 0)).toBe('2026-12-27');
    expect(addDays('2026-12-27', 5)).toBe('2027-01-01');
  });
});
