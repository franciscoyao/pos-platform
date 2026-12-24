import type {
  PublicMenu,
  PublicOrder,
  PublicQRContext,
  PublicQRSession,
  PublicReservation,
  PublicReservationBody,
  PublicRestaurant,
  PickupSlots,
  QROrderBody,
  ReservationAvailability,
  TakeawayOrderBody,
} from '../types';

const API_BASE = (import.meta.env.VITE_API_BASE_URL ?? '').replace(/\/$/, '');

export class ApiError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
  }
}

interface ProblemDetails {
  title?: string;
  detail?: string;
  errors?: { message?: string; location?: string }[];
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  let response: Response;
  try {
    response = await fetch(`${API_BASE}${path}`, {
      ...init,
      headers: {
        Accept: 'application/json',
        ...(init?.body ? { 'Content-Type': 'application/json' } : {}),
        ...(init?.headers ?? {}),
      },
    });
  } catch {
    throw new ApiError(0, 'network');
  }
  const text = await response.text();
  let data: unknown = null;
  if (text) {
    try {
      data = JSON.parse(text);
    } catch {
      data = null;
    }
  }
  if (!response.ok) {
    const problem = (data ?? {}) as ProblemDetails;
    const detail = problem.detail && problem.detail !== 'validation failed' ? problem.detail : '';
    const firstError = Array.isArray(problem.errors) ? problem.errors[0]?.message ?? '' : '';
    throw new ApiError(
      response.status,
      detail || firstError || problem.title || `Request failed (${response.status})`,
    );
  }
  return data as T;
}

export function listPublicRestaurants(): Promise<PublicRestaurant[]> {
  return request<PublicRestaurant[]>('/api/v1/public/restaurants');
}

export function getPublicRestaurant(id: string): Promise<PublicRestaurant> {
  return request<PublicRestaurant>(`/api/v1/public/restaurants/${encodeURIComponent(id)}`);
}

export function getPublicMenu(id: string, type: 'takeaway' | 'dine_in' = 'takeaway'): Promise<PublicMenu> {
  return request<PublicMenu>(
    `/api/v1/public/restaurants/${encodeURIComponent(id)}/menu?type=${type}`,
  );
}

export function getPickupSlots(id: string, date: string): Promise<PickupSlots> {
  return request<PickupSlots>(
    `/api/v1/public/restaurants/${encodeURIComponent(id)}/pickup-slots?date=${encodeURIComponent(date)}`,
  );
}

export function submitTakeawayOrder(id: string, body: TakeawayOrderBody): Promise<PublicOrder> {
  return request<PublicOrder>(`/api/v1/public/restaurants/${encodeURIComponent(id)}/takeaway-orders`, {
    method: 'POST',
    body: JSON.stringify(body),
  });
}

export function getPublicOrder(reference: string): Promise<PublicOrder> {
  return request<PublicOrder>(`/api/v1/public/orders/${encodeURIComponent(reference)}`);
}

export function getPublicQRContext(restaurantId: string, tableToken: string): Promise<PublicQRContext> {
  return request<PublicQRContext>(
    `/api/v1/public/qr/${encodeURIComponent(restaurantId)}?table=${encodeURIComponent(tableToken)}`,
  );
}

export function submitQROrder(restaurantId: string, body: QROrderBody): Promise<PublicOrder> {
  return request<PublicOrder>(`/api/v1/public/qr/${encodeURIComponent(restaurantId)}/orders`, {
    method: 'POST',
    body: JSON.stringify(body),
  });
}

export function getPublicQRSession(sessionId: string): Promise<PublicQRSession> {
  return request<PublicQRSession>(`/api/v1/public/qr/sessions/${encodeURIComponent(sessionId)}`);
}

export function requestPublicQRBill(sessionId: string): Promise<PublicQRSession> {
  return request<PublicQRSession>(
    `/api/v1/public/qr/sessions/${encodeURIComponent(sessionId)}/request-bill`,
    { method: 'POST' },
  );
}

export function publicSessionSocketUrl(sessionId: string, after: number): string {
  let origin = '';
  if (API_BASE) {
    try {
      const url = new URL(API_BASE, typeof window !== 'undefined' ? window.location.href : 'http://localhost');
      origin = url.host;
    } catch {
      origin = '';
    }
  }
  if (!origin && typeof window !== 'undefined') {
    origin = window.location.host;
  }
  const proto = typeof window !== 'undefined' && window.location.protocol === 'https:' ? 'wss:' : 'ws:';
  return `${proto}//${origin}/api/v1/ws/public?session_id=${encodeURIComponent(sessionId)}&after=${after}`;
}

export function getReservationAvailability(
  restaurantId: string,
  date: string,
  partySize: number,
): Promise<ReservationAvailability> {
  return request<ReservationAvailability>(
    `/api/v1/public/restaurants/${encodeURIComponent(restaurantId)}/reservation-availability?date=${encodeURIComponent(date)}&party_size=${partySize}`,
  );
}

export function createPublicReservation(
  restaurantId: string,
  body: PublicReservationBody,
): Promise<PublicReservation> {
  return request<PublicReservation>(
    `/api/v1/public/restaurants/${encodeURIComponent(restaurantId)}/reservations`,
    { method: 'POST', body: JSON.stringify(body) },
  );
}

export function getPublicReservation(token: string): Promise<PublicReservation> {
  return request<PublicReservation>(`/api/v1/public/reservations/${encodeURIComponent(token)}`);
}

export function cancelPublicReservation(token: string): Promise<PublicReservation> {
  return request<PublicReservation>(
    `/api/v1/public/reservations/${encodeURIComponent(token)}/cancel`,
    { method: 'POST' },
  );
}

export function mediaUrl(path: string): string {
  if (!path) return '';
  if (/^https?:\/\//i.test(path)) return path;
  return `${API_BASE}${path.startsWith('/') ? '' : '/'}${path}`;
}

export function productPhotoUrl(
  productId: string,
  size: 'thumb' | 'full' = 'thumb',
  version?: string | null,
): string {
  const params = new URLSearchParams();
  if (size === 'thumb') params.set('size', 'thumb');
  if (version) params.set('v', version);
  return `${API_BASE}/api/v1/products/${encodeURIComponent(productId)}/photo?${params.toString()}`;
}

export function safeExternalUrl(raw: string): string {
  const trimmed = raw.trim();
  if (!trimmed) return '';
  try {
    const url = new URL(trimmed);
    if (url.protocol === 'http:' || url.protocol === 'https:') return url.toString();
  } catch {
    return '';
  }
  return '';
}
