//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class DashboardDTO {
  /// Returns a new [DashboardDTO] instance.
  DashboardDTO({
    required this.activeOrders,
    required this.activeStaffCount,
    required this.generatedAt,
    required this.kitchenActiveTickets,
    required this.kitchenDelayedTickets,
    required this.kitchenOldestMinutes,
    required this.occupiedTables,
    required this.openCashShifts,
    required this.openShiftCashSalesCents,
    required this.openShiftFloatCents,
    required this.pendingCustomerOrders,
    required this.readyTakeawayOrders,
    required this.restaurantCount,
    required this.restaurantId,
    required this.sales,
    required this.totalTables,
    required this.upcomingReservations,
  });

  int activeOrders;

  int activeStaffCount;

  DateTime generatedAt;

  int kitchenActiveTickets;

  int kitchenDelayedTickets;

  int kitchenOldestMinutes;

  int occupiedTables;

  int openCashShifts;

  int openShiftCashSalesCents;

  int openShiftFloatCents;

  int pendingCustomerOrders;

  int readyTakeawayOrders;

  int restaurantCount;

  String? restaurantId;

  DashboardSalesDTO sales;

  int totalTables;

  int upcomingReservations;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DashboardDTO &&
    other.activeOrders == activeOrders &&
    other.activeStaffCount == activeStaffCount &&
    other.generatedAt == generatedAt &&
    other.kitchenActiveTickets == kitchenActiveTickets &&
    other.kitchenDelayedTickets == kitchenDelayedTickets &&
    other.kitchenOldestMinutes == kitchenOldestMinutes &&
    other.occupiedTables == occupiedTables &&
    other.openCashShifts == openCashShifts &&
    other.openShiftCashSalesCents == openShiftCashSalesCents &&
    other.openShiftFloatCents == openShiftFloatCents &&
    other.pendingCustomerOrders == pendingCustomerOrders &&
    other.readyTakeawayOrders == readyTakeawayOrders &&
    other.restaurantCount == restaurantCount &&
    other.restaurantId == restaurantId &&
    other.sales == sales &&
    other.totalTables == totalTables &&
    other.upcomingReservations == upcomingReservations;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (activeOrders.hashCode) +
    (activeStaffCount.hashCode) +
    (generatedAt.hashCode) +
    (kitchenActiveTickets.hashCode) +
    (kitchenDelayedTickets.hashCode) +
    (kitchenOldestMinutes.hashCode) +
    (occupiedTables.hashCode) +
    (openCashShifts.hashCode) +
    (openShiftCashSalesCents.hashCode) +
    (openShiftFloatCents.hashCode) +
    (pendingCustomerOrders.hashCode) +
    (readyTakeawayOrders.hashCode) +
    (restaurantCount.hashCode) +
    (restaurantId == null ? 0 : restaurantId!.hashCode) +
    (sales.hashCode) +
    (totalTables.hashCode) +
    (upcomingReservations.hashCode);

  @override
  String toString() => 'DashboardDTO[activeOrders=$activeOrders, activeStaffCount=$activeStaffCount, generatedAt=$generatedAt, kitchenActiveTickets=$kitchenActiveTickets, kitchenDelayedTickets=$kitchenDelayedTickets, kitchenOldestMinutes=$kitchenOldestMinutes, occupiedTables=$occupiedTables, openCashShifts=$openCashShifts, openShiftCashSalesCents=$openShiftCashSalesCents, openShiftFloatCents=$openShiftFloatCents, pendingCustomerOrders=$pendingCustomerOrders, readyTakeawayOrders=$readyTakeawayOrders, restaurantCount=$restaurantCount, restaurantId=$restaurantId, sales=$sales, totalTables=$totalTables, upcomingReservations=$upcomingReservations]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active_orders'] = this.activeOrders;
      json[r'active_staff_count'] = this.activeStaffCount;
      json[r'generated_at'] = this.generatedAt.toUtc().toIso8601String();
      json[r'kitchen_active_tickets'] = this.kitchenActiveTickets;
      json[r'kitchen_delayed_tickets'] = this.kitchenDelayedTickets;
      json[r'kitchen_oldest_minutes'] = this.kitchenOldestMinutes;
      json[r'occupied_tables'] = this.occupiedTables;
      json[r'open_cash_shifts'] = this.openCashShifts;
      json[r'open_shift_cash_sales_cents'] = this.openShiftCashSalesCents;
      json[r'open_shift_float_cents'] = this.openShiftFloatCents;
      json[r'pending_customer_orders'] = this.pendingCustomerOrders;
      json[r'ready_takeaway_orders'] = this.readyTakeawayOrders;
      json[r'restaurant_count'] = this.restaurantCount;
    if (this.restaurantId != null) {
      json[r'restaurant_id'] = this.restaurantId;
    } else {
      json[r'restaurant_id'] = null;
    }
      json[r'sales'] = this.sales;
      json[r'total_tables'] = this.totalTables;
      json[r'upcoming_reservations'] = this.upcomingReservations;
    return json;
  }

  /// Returns a new [DashboardDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DashboardDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active_orders'), 'Required key "DashboardDTO[active_orders]" is missing from JSON.');
        assert(json[r'active_orders'] != null, 'Required key "DashboardDTO[active_orders]" has a null value in JSON.');
        assert(json.containsKey(r'active_staff_count'), 'Required key "DashboardDTO[active_staff_count]" is missing from JSON.');
        assert(json[r'active_staff_count'] != null, 'Required key "DashboardDTO[active_staff_count]" has a null value in JSON.');
        assert(json.containsKey(r'generated_at'), 'Required key "DashboardDTO[generated_at]" is missing from JSON.');
        assert(json[r'generated_at'] != null, 'Required key "DashboardDTO[generated_at]" has a null value in JSON.');
        assert(json.containsKey(r'kitchen_active_tickets'), 'Required key "DashboardDTO[kitchen_active_tickets]" is missing from JSON.');
        assert(json[r'kitchen_active_tickets'] != null, 'Required key "DashboardDTO[kitchen_active_tickets]" has a null value in JSON.');
        assert(json.containsKey(r'kitchen_delayed_tickets'), 'Required key "DashboardDTO[kitchen_delayed_tickets]" is missing from JSON.');
        assert(json[r'kitchen_delayed_tickets'] != null, 'Required key "DashboardDTO[kitchen_delayed_tickets]" has a null value in JSON.');
        assert(json.containsKey(r'kitchen_oldest_minutes'), 'Required key "DashboardDTO[kitchen_oldest_minutes]" is missing from JSON.');
        assert(json[r'kitchen_oldest_minutes'] != null, 'Required key "DashboardDTO[kitchen_oldest_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'occupied_tables'), 'Required key "DashboardDTO[occupied_tables]" is missing from JSON.');
        assert(json[r'occupied_tables'] != null, 'Required key "DashboardDTO[occupied_tables]" has a null value in JSON.');
        assert(json.containsKey(r'open_cash_shifts'), 'Required key "DashboardDTO[open_cash_shifts]" is missing from JSON.');
        assert(json[r'open_cash_shifts'] != null, 'Required key "DashboardDTO[open_cash_shifts]" has a null value in JSON.');
        assert(json.containsKey(r'open_shift_cash_sales_cents'), 'Required key "DashboardDTO[open_shift_cash_sales_cents]" is missing from JSON.');
        assert(json[r'open_shift_cash_sales_cents'] != null, 'Required key "DashboardDTO[open_shift_cash_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'open_shift_float_cents'), 'Required key "DashboardDTO[open_shift_float_cents]" is missing from JSON.');
        assert(json[r'open_shift_float_cents'] != null, 'Required key "DashboardDTO[open_shift_float_cents]" has a null value in JSON.');
        assert(json.containsKey(r'pending_customer_orders'), 'Required key "DashboardDTO[pending_customer_orders]" is missing from JSON.');
        assert(json[r'pending_customer_orders'] != null, 'Required key "DashboardDTO[pending_customer_orders]" has a null value in JSON.');
        assert(json.containsKey(r'ready_takeaway_orders'), 'Required key "DashboardDTO[ready_takeaway_orders]" is missing from JSON.');
        assert(json[r'ready_takeaway_orders'] != null, 'Required key "DashboardDTO[ready_takeaway_orders]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_count'), 'Required key "DashboardDTO[restaurant_count]" is missing from JSON.');
        assert(json[r'restaurant_count'] != null, 'Required key "DashboardDTO[restaurant_count]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "DashboardDTO[restaurant_id]" is missing from JSON.');
        assert(json.containsKey(r'sales'), 'Required key "DashboardDTO[sales]" is missing from JSON.');
        assert(json[r'sales'] != null, 'Required key "DashboardDTO[sales]" has a null value in JSON.');
        assert(json.containsKey(r'total_tables'), 'Required key "DashboardDTO[total_tables]" is missing from JSON.');
        assert(json[r'total_tables'] != null, 'Required key "DashboardDTO[total_tables]" has a null value in JSON.');
        assert(json.containsKey(r'upcoming_reservations'), 'Required key "DashboardDTO[upcoming_reservations]" is missing from JSON.');
        assert(json[r'upcoming_reservations'] != null, 'Required key "DashboardDTO[upcoming_reservations]" has a null value in JSON.');
        return true;
      }());

      return DashboardDTO(
        activeOrders: mapValueOfType<int>(json, r'active_orders')!,
        activeStaffCount: mapValueOfType<int>(json, r'active_staff_count')!,
        generatedAt: mapDateTime(json, r'generated_at', r'')!,
        kitchenActiveTickets: mapValueOfType<int>(json, r'kitchen_active_tickets')!,
        kitchenDelayedTickets: mapValueOfType<int>(json, r'kitchen_delayed_tickets')!,
        kitchenOldestMinutes: mapValueOfType<int>(json, r'kitchen_oldest_minutes')!,
        occupiedTables: mapValueOfType<int>(json, r'occupied_tables')!,
        openCashShifts: mapValueOfType<int>(json, r'open_cash_shifts')!,
        openShiftCashSalesCents: mapValueOfType<int>(json, r'open_shift_cash_sales_cents')!,
        openShiftFloatCents: mapValueOfType<int>(json, r'open_shift_float_cents')!,
        pendingCustomerOrders: mapValueOfType<int>(json, r'pending_customer_orders')!,
        readyTakeawayOrders: mapValueOfType<int>(json, r'ready_takeaway_orders')!,
        restaurantCount: mapValueOfType<int>(json, r'restaurant_count')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id'),
        sales: DashboardSalesDTO.fromJson(json[r'sales'])!,
        totalTables: mapValueOfType<int>(json, r'total_tables')!,
        upcomingReservations: mapValueOfType<int>(json, r'upcoming_reservations')!,
      );
    }
    return null;
  }

  static List<DashboardDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DashboardDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DashboardDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DashboardDTO> mapFromJson(dynamic json) {
    final map = <String, DashboardDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DashboardDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DashboardDTO-objects as value to a dart map
  static Map<String, List<DashboardDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DashboardDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DashboardDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active_orders',
    'active_staff_count',
    'generated_at',
    'kitchen_active_tickets',
    'kitchen_delayed_tickets',
    'kitchen_oldest_minutes',
    'occupied_tables',
    'open_cash_shifts',
    'open_shift_cash_sales_cents',
    'open_shift_float_cents',
    'pending_customer_orders',
    'ready_takeaway_orders',
    'restaurant_count',
    'restaurant_id',
    'sales',
    'total_tables',
    'upcoming_reservations',
  };
}

