export interface OpeningHour {
  day_of_week: number;
  service: string;
  opens_at: string;
  closes_at: string;
  closed: boolean;
}

export interface Closure {
  id: string;
  closure_date: string;
  reason: string;
  created_at: string;
}

export interface OpeningPeriod {
  id: string;
  service?: string;
  day_of_week: number;
  opens_at: string;
  closes_at: string;
  sort_order: number;
}

export interface DateOverride {
  id: string;
  service?: string;
  date: string;
  closed: boolean;
  opens_at: string;
  closes_at: string;
  reason: string;
  sort_order: number;
}

export interface ServicePause {
  id: string;
  restaurant_id: string;
  service: string;
  reason_pt: string;
  reason_en: string;
  starts_at: string;
  ends_at: string;
  ended_at: string | null;
  created_at: string;
  active: boolean;
}

export interface PublicRestaurant {
  id: string;
  name: string;
  logo_url: string;
  address: string;
  phone: string;
  email: string;
  currency: string;
  timezone: string;
  takeaway_enabled: boolean;
  reservations_enabled: boolean;
  qr_ordering_enabled: boolean;
  open_now: boolean;
  open_status: 'open' | 'closed' | 'unknown' | 'paused';
  takeaway_open?: boolean;
  takeaway_open_status?: 'open' | 'closed' | 'unknown' | 'paused';
  dine_in_paused: boolean;
  takeaway_paused: boolean;
  reservation_paused: boolean;
  service_pauses: ServicePause[];
  estimated_prep_minutes?: number;
  opening_hours: OpeningHour[];
  closures: Closure[];
  opening_periods: OpeningPeriod[];
  date_overrides: DateOverride[];
  description_pt: string;
  description_en: string;
  about_pt: string;
  about_en: string;
  website_url: string;
  map_url: string;
  hours_pending: boolean;
  hours_note_pt: string;
  hours_note_en: string;
  has_logo_image: boolean;
  has_cover_image: boolean;
  logo_image_url: string;
  cover_image_url: string;
  pickup_lead_minutes: number;
  pickup_slot_minutes: number;
  pickup_max_orders_per_slot: number;
  pickup_max_ahead_days: number;
  customer_orders_require_approval: boolean;
  qr_orders_require_approval: boolean;
  reservation_duration_minutes: number;
  reservation_buffer_minutes: number;
  reservation_slot_minutes: number;
  reservation_max_ahead_days: number;
  reservation_min_party_size: number;
  reservation_max_party_size: number;
  reservations_require_approval: boolean;
}

export interface PublicModifierOption {
  id: string;
  group_id: string;
  name_pt: string;
  name_en: string;
  price_adjustment_cents: number;
  sort_order: number;
}

export interface PublicModifierGroup {
  id: string;
  name_pt: string;
  name_en: string;
  required: boolean;
  min_selections: number;
  max_selections: number;
  sort_order: number;
  options: PublicModifierOption[];
}

export interface PublicProduct {
  id: string;
  category_id: string | null;
  name_pt: string;
  name_en: string;
  description_pt: string;
  description_en: string;
  price_cents: number;
  vat_rate_bps: number;
  allergens: string[];
  dietary: string[];
  station: string;
  in_stock: boolean;
  available: boolean;
  sort_order: number;
  has_photo: boolean;
  photo_updated_at?: string | null;
  daily_special?: boolean;
  modifier_groups: PublicModifierGroup[];
}

export interface MenuCategory {
  id: string;
  menu_id: string;
  parent_id?: string | null;
  name_pt: string;
  name_en: string;
  sort_order: number;
}

export interface PublicMenu {
  restaurant_id: string;
  type: string;
  name: string;
  active?: boolean;
  menu_available?: boolean;
  available_from?: string | null;
  available_until?: string | null;
  available_days?: number[];
  categories: MenuCategory[];
  products: PublicProduct[];
  generated_at: string;
}

export interface PickupSlot {
  pickup_at: string;
  label: string;
  available: boolean;
  remaining: number;
}

export interface PickupSlots {
  date: string;
  timezone: string;
  slots: PickupSlot[];
}

export interface PublicOrderModifier {
  id: string;
  group_name_pt: string;
  group_name_en: string;
  option_name_pt: string;
  option_name_en: string;
  price_adjustment_cents: number;
}

export interface PublicOrderItem {
  id: string;
  product_id: string | null;
  name_pt: string;
  name_en: string;
  quantity: number;
  unit_price_cents: number;
  line_total_cents: number;
  notes: string;
  course: string;
  allergens: string[];
  modifiers: PublicOrderModifier[];
}

export type CustomerOrderStatus =
  | 'received'
  | 'accepted'
  | 'preparing'
  | 'ready'
  | 'collected'
  | 'rejected'
  | 'cancelled'
  | 'no_show';

export interface PublicOrder {
  reference: string;
  order_id?: string;
  restaurant_id: string;
  restaurant_name: string;
  restaurant_timezone: string;
  channel: string;
  type: string;
  status: CustomerOrderStatus;
  customer_name: string;
  session_id?: string | null;
  table_label?: string;
  round_number?: number;
  pickup_number: number | null;
  pickup_at: string | null;
  estimated_pickup_at?: string | null;
  no_show?: boolean;
  notes: string;
  rejection_reason: string;
  currency: string;
  subtotal_cents: number;
  total_cents: number;
  items: PublicOrderItem[];
  created_at: string;
  accepted_at: string | null;
  collected_at: string | null;
}

export interface TakeawayOrderBody {
  submission_id: string;
  customer_name: string;
  customer_phone: string;
  customer_email: string;
  pickup_at: string;
  notes: string;
  items: {
    product_id: string;
    quantity: number;
    course: string;
    notes: string;
    modifier_option_ids: string[];
  }[];
}

export interface PublicQRTable {
  id: string;
  label: string;
  zone_name: string;
  capacity: number;
}

export interface PublicQRBill {
  id: string;
  status: string;
  subtotal_cents: number;
  discount_cents: number;
  vat_cents: number;
  total_cents: number;
  paid_cents: number;
  remaining_cents: number;
}

export interface PublicQRSession {
  id: string;
  restaurant_id: string;
  restaurant_name: string;
  restaurant_timezone: string;
  currency: string;
  table_id: string;
  table_label: string;
  zone_name: string;
  status: string;
  guest_count: number;
  approval_required: boolean;
  qr_ordering_enabled: boolean;
  bill: PublicQRBill | null;
  orders: PublicOrder[];
  opened_at: string;
  closed_at: string | null;
  updated_at: string;
}

export interface PublicQRContext {
  restaurant: PublicRestaurant;
  table: PublicQRTable;
  session: PublicQRSession | null;
  requires_staff_open: boolean;
}

export interface QROrderBody {
  submission_id: string;
  table_token: string;
  session_id: string;
  guest_name: string;
  notes: string;
  items: {
    product_id: string;
    quantity: number;
    course: string;
    notes: string;
    modifier_option_ids: string[];
  }[];
}

export type ReservationStatus =
  | 'pending'
  | 'confirmed'
  | 'seated'
  | 'completed'
  | 'cancelled'
  | 'no_show';

export interface ReservationTable {
  id: string;
  label: string;
  zone_id: string;
  zone_name: string;
  capacity: number;
}

export interface PublicReservation {
  id: string;
  restaurant_id: string;
  restaurant_name: string;
  restaurant_timezone: string;
  reference: string;
  cancel_token?: string;
  customer_name: string;
  phone: string;
  email: string;
  party_size: number;
  starts_at: string;
  ends_at: string;
  status: ReservationStatus;
  notes: string;
  duration_minutes: number;
  buffer_minutes: number;
  table_id: string | null;
  table_label: string;
  table_ids: string[];
  tables: ReservationTable[];
  session_id: string | null;
  seated_at: string | null;
  cancelled_at: string | null;
  cancellation_reason: string;
  created_at: string;
  updated_at: string;
}

export interface ReservationAvailabilitySlot {
  starts_at: string;
  label: string;
  available: boolean;
}

export interface ReservationAvailability {
  date: string;
  timezone: string;
  party_size: number;
  duration_minutes: number;
  slots: ReservationAvailabilitySlot[];
}

export interface PublicReservationBody {
  customer_name: string;
  phone: string;
  email: string;
  party_size: number;
  starts_at: string;
  notes: string;
}
