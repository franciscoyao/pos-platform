import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  ApiError,
  cancelPublicReservation,
  createPublicReservation,
  getPickupSlots,
  getPublicMenu,
  getPublicOrder,
  getPublicQRContext,
  getPublicQRSession,
  getPublicReservation,
  getPublicRestaurant,
  getReservationAvailability,
  listPublicRestaurants,
  mediaUrl,
  productPhotoUrl,
  publicSessionSocketUrl,
  requestPublicQRBill,
  safeExternalUrl,
  submitQROrder,
  submitTakeawayOrder,
} from '../src/lib/api';

const fetchMock = vi.fn();

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json' },
  });
}

async function captureError(promise: Promise<unknown>): Promise<ApiError> {
  try {
    await promise;
  } catch (error) {
    if (error instanceof ApiError) return error;
    throw error;
  }
  throw new Error('expected the request to fail');
}

beforeEach(() => {
  fetchMock.mockReset();
  vi.stubGlobal('fetch', fetchMock);
});

afterEach(() => {
  vi.unstubAllGlobals();
});

describe('public menu and restaurant loading', () => {
  it('requests restaurants and a typed public menu', async () => {
    fetchMock
      .mockResolvedValueOnce(jsonResponse([{ id: 'r1' }]))
      .mockResolvedValueOnce(jsonResponse({ categories: [] }))
      .mockResolvedValueOnce(jsonResponse({ id: 'r2' }));

    expect(await listPublicRestaurants()).toEqual([{ id: 'r1' }]);
    expect(await getPublicMenu('r1')).toEqual({ categories: [] });
    expect(await getPublicRestaurant('r 2')).toEqual({ id: 'r2' });

    expect(fetchMock).toHaveBeenNthCalledWith(
      1,
      '/api/v1/public/restaurants',
      expect.objectContaining({ headers: { Accept: 'application/json' } }),
    );
    expect(fetchMock).toHaveBeenNthCalledWith(
      2,
      '/api/v1/public/restaurants/r1/menu?type=takeaway',
      expect.any(Object),
    );
    expect(fetchMock).toHaveBeenNthCalledWith(
      3,
      '/api/v1/public/restaurants/r%202',
      expect.any(Object),
    );
  });

  it('uses the dine_in menu type when requested', async () => {
    fetchMock.mockResolvedValueOnce(jsonResponse({}));
    await getPublicMenu('r/1', 'dine_in');
    expect(fetchMock.mock.calls[0][0]).toBe(
      '/api/v1/public/restaurants/r%2F1/menu?type=dine_in',
    );
  });

  it('requests pickup slots with an encoded date', async () => {
    fetchMock.mockResolvedValueOnce(jsonResponse({ slots: [] }));
    await getPickupSlots('r1', '2026-12-28');
    expect(fetchMock.mock.calls[0][0]).toBe(
      '/api/v1/public/restaurants/r1/pickup-slots?date=2026-12-28',
    );
  });
});

describe('public order and QR endpoints', () => {
  it('submits takeaway orders with a JSON body and Content-Type', async () => {
    const body = {
      customer_name: 'Ana',
      customer_phone: '900000000',
      pickup_date: '2026-12-28',
      pickup_time: '12:30',
      items: [{ product_id: 'p1', quantity: 1, notes: '' }],
    } as never;
    fetchMock.mockResolvedValueOnce(jsonResponse({ reference: 'TK-1' }));

    expect(await submitTakeawayOrder('r1', body)).toEqual({ reference: 'TK-1' });
    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe('/api/v1/public/restaurants/r1/takeaway-orders');
    expect(init.method).toBe('POST');
    expect(init.body).toBe(JSON.stringify(body));
    expect(init.headers).toEqual({
      Accept: 'application/json',
      'Content-Type': 'application/json',
    });
  });

  it('tracks public orders by encoded reference', async () => {
    fetchMock.mockResolvedValueOnce(jsonResponse({ status: 'received' }));
    await getPublicOrder('TK-1/2');
    expect(fetchMock.mock.calls[0][0]).toBe('/api/v1/public/orders/TK-1%2F2');
  });

  it('reads QR context and submits QR orders', async () => {
    fetchMock
      .mockResolvedValueOnce(jsonResponse({ restaurant: { id: 'r1' } }))
      .mockResolvedValueOnce(jsonResponse({ reference: 'QR-1' }));
    await getPublicQRContext('r1', 'tok/1');
    await submitQROrder('r1', { session_id: 's1' } as never);
    expect(fetchMock.mock.calls[0][0]).toBe('/api/v1/public/qr/r1?table=tok%2F1');
    expect(fetchMock.mock.calls[1][0]).toBe('/api/v1/public/qr/r1/orders');
    expect(fetchMock.mock.calls[1][1].method).toBe('POST');
    expect(fetchMock.mock.calls[1][1].body).toBe(JSON.stringify({ session_id: 's1' }));
  });

  it('reads QR sessions and requests the bill without a body', async () => {
    fetchMock
      .mockResolvedValueOnce(jsonResponse({ id: 's1' }))
      .mockResolvedValueOnce(jsonResponse({ id: 's1', bill_requested: true }));
    await getPublicQRSession('s 1');
    await requestPublicQRBill('s 1');
    expect(fetchMock.mock.calls[0][0]).toBe('/api/v1/public/qr/sessions/s%201');
    expect(fetchMock.mock.calls[1][0]).toBe('/api/v1/public/qr/sessions/s%201/request-bill');
    expect(fetchMock.mock.calls[1][1]).toEqual({
      method: 'POST',
      headers: { Accept: 'application/json' },
    });
  });
});

describe('public reservation endpoints', () => {
  it('builds availability and reservation requests', async () => {
    fetchMock
      .mockResolvedValueOnce(jsonResponse({ slots: [] }))
      .mockResolvedValueOnce(jsonResponse({ id: 'res-1' }))
      .mockResolvedValueOnce(jsonResponse({ id: 'res-1' }))
      .mockResolvedValueOnce(jsonResponse({ id: 'res-1', status: 'cancelled' }));

    await getReservationAvailability('r1', '2026-12-29', 4);
    await createPublicReservation('r1', { party_size: 2 } as never);
    await getPublicReservation('tok/1');
    await cancelPublicReservation('tok/1');

    expect(fetchMock.mock.calls[0][0]).toBe(
      '/api/v1/public/restaurants/r1/reservation-availability?date=2026-12-29&party_size=4',
    );
    expect(fetchMock.mock.calls[1][0]).toBe('/api/v1/public/restaurants/r1/reservations');
    expect(fetchMock.mock.calls[1][1].method).toBe('POST');
    expect(fetchMock.mock.calls[2][0]).toBe('/api/v1/public/reservations/tok%2F1');
    expect(fetchMock.mock.calls[3][0]).toBe('/api/v1/public/reservations/tok%2F1/cancel');
    expect(fetchMock.mock.calls[3][1].method).toBe('POST');
  });
});

describe('error mapping', () => {
  it('maps rejected fetches to a network error', async () => {
    fetchMock.mockRejectedValueOnce(new TypeError('Failed to fetch'));
    const error = await captureError(getPublicMenu('r1'));
    expect(error).toBeInstanceOf(ApiError);
    expect(error.name).toBe('ApiError');
    expect(error.status).toBe(0);
    expect(error.message).toBe('network');
  });

  it('prefers detail, then first validation error, then title', async () => {
    fetchMock.mockResolvedValueOnce(
      jsonResponse({ detail: 'Mesa indisponível', title: 'Conflict' }, 409),
    );
    const detail = await captureError(getPublicMenu('r1'));
    expect(detail.status).toBe(409);
    expect(detail.message).toBe('Mesa indisponível');

    // The generic "validation failed" detail is replaced by the first error.
    fetchMock.mockResolvedValueOnce(
      jsonResponse(
        {
          detail: 'validation failed',
          errors: [{ message: 'party_size must be positive' }],
          title: 'Unprocessable Entity',
        },
        422,
      ),
    );
    const validation = await captureError(getPublicMenu('r1'));
    expect(validation.status).toBe(422);
    expect(validation.message).toBe('party_size must be positive');

    fetchMock.mockResolvedValueOnce(
      jsonResponse({ detail: 'validation failed', title: 'Unprocessable Entity' }, 422),
    );
    expect((await captureError(getPublicMenu('r1'))).message).toBe('Unprocessable Entity');
  });

  it('falls back to a generic message for non-JSON or empty errors', async () => {
    fetchMock.mockResolvedValueOnce(new Response('boom', { status: 500 }));
    const plain = await captureError(getPublicMenu('r1'));
    expect(plain.status).toBe(500);
    expect(plain.message).toBe('Request failed (500)');

    fetchMock.mockResolvedValueOnce(new Response('', { status: 503 }));
    expect((await captureError(getPublicMenu('r1'))).message).toBe('Request failed (503)');
  });

  it('returns null data for empty success bodies', async () => {
    fetchMock.mockResolvedValueOnce(new Response('', { status: 200 }));
    expect(await getPublicOrder('empty')).toBeNull();
  });
});

describe('URL helpers', () => {
  it('builds media and product photo URLs', () => {
    expect(mediaUrl('')).toBe('');
    expect(mediaUrl('https://cdn.example.test/a.jpg')).toBe('https://cdn.example.test/a.jpg');
    expect(mediaUrl('/img/a.jpg')).toBe('/img/a.jpg');
    expect(mediaUrl('img/a.jpg')).toBe('/img/a.jpg');

    expect(productPhotoUrl('p 1')).toBe('/api/v1/products/p%201/photo?size=thumb');
    expect(productPhotoUrl('p1', 'full')).toBe('/api/v1/products/p1/photo?');
    expect(productPhotoUrl('p1', 'thumb', 'v2')).toBe(
      '/api/v1/products/p1/photo?size=thumb&v=v2',
    );
  });

  it('only allows http(s) external URLs', () => {
    expect(safeExternalUrl('  https://example.test/path ')).toBe('https://example.test/path');
    expect(safeExternalUrl('http://example.test')).toBe('http://example.test/');
    expect(safeExternalUrl('javascript:alert(1)')).toBe('');
    expect(safeExternalUrl('ftp://example.test')).toBe('');
    expect(safeExternalUrl('')).toBe('');
    expect(safeExternalUrl('not a url')).toBe('');
  });

  it('derives the public session WebSocket URL from the page origin', () => {
    vi.stubGlobal('window', {
      location: { host: 'pos.example.test', protocol: 'https:', href: 'https://pos.example.test/' },
    });
    expect(publicSessionSocketUrl('s/1', 42)).toBe(
      'wss://pos.example.test/api/v1/ws/public?session_id=s%2F1&after=42',
    );

    vi.stubGlobal('window', {
      location: { host: 'localhost:5173', protocol: 'http:', href: 'http://localhost:5173/' },
    });
    expect(publicSessionSocketUrl('s1', 0)).toBe(
      'ws://localhost:5173/api/v1/ws/public?session_id=s1&after=0',
    );
  });
});
