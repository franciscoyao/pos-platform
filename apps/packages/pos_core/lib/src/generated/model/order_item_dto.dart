//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class OrderItemDTO {
  /// Returns a new [OrderItemDTO] instance.
  OrderItemDTO({
    this.allergens = const [],
    required this.course,
    required this.createdAt,
    this.dietary = const [],
    required this.held,
    required this.heldAt,
    required this.id,
    required this.lineTotalCents,
    this.modifiers = const [],
    required this.nameEn,
    required this.namePt,
    required this.notes,
    required this.orderId,
    required this.prepMinutes,
    required this.productId,
    required this.quantity,
    required this.readyAt,
    required this.startedAt,
    required this.station,
    required this.status,
    required this.unitPriceCents,
    required this.updatedAt,
    required this.vatRateBps,
  });

  List<String>? allergens;

  String course;

  DateTime createdAt;

  List<String>? dietary;

  bool held;

  DateTime? heldAt;

  String id;

  int lineTotalCents;

  List<OrderModifierDTO>? modifiers;

  String nameEn;

  String namePt;

  String notes;

  String orderId;

  int prepMinutes;

  String? productId;

  int quantity;

  DateTime? readyAt;

  DateTime? startedAt;

  String station;

  String status;

  int unitPriceCents;

  DateTime updatedAt;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OrderItemDTO &&
    _deepEquality.equals(other.allergens, allergens) &&
    other.course == course &&
    other.createdAt == createdAt &&
    _deepEquality.equals(other.dietary, dietary) &&
    other.held == held &&
    other.heldAt == heldAt &&
    other.id == id &&
    other.lineTotalCents == lineTotalCents &&
    _deepEquality.equals(other.modifiers, modifiers) &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.notes == notes &&
    other.orderId == orderId &&
    other.prepMinutes == prepMinutes &&
    other.productId == productId &&
    other.quantity == quantity &&
    other.readyAt == readyAt &&
    other.startedAt == startedAt &&
    other.station == station &&
    other.status == status &&
    other.unitPriceCents == unitPriceCents &&
    other.updatedAt == updatedAt &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allergens == null ? 0 : allergens!.hashCode) +
    (course.hashCode) +
    (createdAt.hashCode) +
    (dietary == null ? 0 : dietary!.hashCode) +
    (held.hashCode) +
    (heldAt == null ? 0 : heldAt!.hashCode) +
    (id.hashCode) +
    (lineTotalCents.hashCode) +
    (modifiers == null ? 0 : modifiers!.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (notes.hashCode) +
    (orderId.hashCode) +
    (prepMinutes.hashCode) +
    (productId == null ? 0 : productId!.hashCode) +
    (quantity.hashCode) +
    (readyAt == null ? 0 : readyAt!.hashCode) +
    (startedAt == null ? 0 : startedAt!.hashCode) +
    (station.hashCode) +
    (status.hashCode) +
    (unitPriceCents.hashCode) +
    (updatedAt.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'OrderItemDTO[allergens=$allergens, course=$course, createdAt=$createdAt, dietary=$dietary, held=$held, heldAt=$heldAt, id=$id, lineTotalCents=$lineTotalCents, modifiers=$modifiers, nameEn=$nameEn, namePt=$namePt, notes=$notes, orderId=$orderId, prepMinutes=$prepMinutes, productId=$productId, quantity=$quantity, readyAt=$readyAt, startedAt=$startedAt, station=$station, status=$status, unitPriceCents=$unitPriceCents, updatedAt=$updatedAt, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.allergens != null) {
      json[r'allergens'] = this.allergens;
    } else {
      json[r'allergens'] = null;
    }
      json[r'course'] = this.course;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.dietary != null) {
      json[r'dietary'] = this.dietary;
    } else {
      json[r'dietary'] = null;
    }
      json[r'held'] = this.held;
    if (this.heldAt != null) {
      json[r'held_at'] = this.heldAt!.toUtc().toIso8601String();
    } else {
      json[r'held_at'] = null;
    }
      json[r'id'] = this.id;
      json[r'line_total_cents'] = this.lineTotalCents;
    if (this.modifiers != null) {
      json[r'modifiers'] = this.modifiers;
    } else {
      json[r'modifiers'] = null;
    }
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
      json[r'notes'] = this.notes;
      json[r'order_id'] = this.orderId;
      json[r'prep_minutes'] = this.prepMinutes;
    if (this.productId != null) {
      json[r'product_id'] = this.productId;
    } else {
      json[r'product_id'] = null;
    }
      json[r'quantity'] = this.quantity;
    if (this.readyAt != null) {
      json[r'ready_at'] = this.readyAt!.toUtc().toIso8601String();
    } else {
      json[r'ready_at'] = null;
    }
    if (this.startedAt != null) {
      json[r'started_at'] = this.startedAt!.toUtc().toIso8601String();
    } else {
      json[r'started_at'] = null;
    }
      json[r'station'] = this.station;
      json[r'status'] = this.status;
      json[r'unit_price_cents'] = this.unitPriceCents;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [OrderItemDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OrderItemDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'allergens'), 'Required key "OrderItemDTO[allergens]" is missing from JSON.');
        assert(json.containsKey(r'course'), 'Required key "OrderItemDTO[course]" is missing from JSON.');
        assert(json[r'course'] != null, 'Required key "OrderItemDTO[course]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "OrderItemDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "OrderItemDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'dietary'), 'Required key "OrderItemDTO[dietary]" is missing from JSON.');
        assert(json.containsKey(r'held'), 'Required key "OrderItemDTO[held]" is missing from JSON.');
        assert(json[r'held'] != null, 'Required key "OrderItemDTO[held]" has a null value in JSON.');
        assert(json.containsKey(r'held_at'), 'Required key "OrderItemDTO[held_at]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "OrderItemDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "OrderItemDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'line_total_cents'), 'Required key "OrderItemDTO[line_total_cents]" is missing from JSON.');
        assert(json[r'line_total_cents'] != null, 'Required key "OrderItemDTO[line_total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'modifiers'), 'Required key "OrderItemDTO[modifiers]" is missing from JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "OrderItemDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "OrderItemDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "OrderItemDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "OrderItemDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "OrderItemDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "OrderItemDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'order_id'), 'Required key "OrderItemDTO[order_id]" is missing from JSON.');
        assert(json[r'order_id'] != null, 'Required key "OrderItemDTO[order_id]" has a null value in JSON.');
        assert(json.containsKey(r'prep_minutes'), 'Required key "OrderItemDTO[prep_minutes]" is missing from JSON.');
        assert(json[r'prep_minutes'] != null, 'Required key "OrderItemDTO[prep_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'product_id'), 'Required key "OrderItemDTO[product_id]" is missing from JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "OrderItemDTO[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "OrderItemDTO[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'ready_at'), 'Required key "OrderItemDTO[ready_at]" is missing from JSON.');
        assert(json.containsKey(r'started_at'), 'Required key "OrderItemDTO[started_at]" is missing from JSON.');
        assert(json.containsKey(r'station'), 'Required key "OrderItemDTO[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "OrderItemDTO[station]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "OrderItemDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "OrderItemDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'unit_price_cents'), 'Required key "OrderItemDTO[unit_price_cents]" is missing from JSON.');
        assert(json[r'unit_price_cents'] != null, 'Required key "OrderItemDTO[unit_price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "OrderItemDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "OrderItemDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "OrderItemDTO[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "OrderItemDTO[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return OrderItemDTO(
        allergens: json[r'allergens'] is Iterable
            ? (json[r'allergens'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        course: mapValueOfType<String>(json, r'course')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        dietary: json[r'dietary'] is Iterable
            ? (json[r'dietary'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        held: mapValueOfType<bool>(json, r'held')!,
        heldAt: mapDateTime(json, r'held_at', r''),
        id: mapValueOfType<String>(json, r'id')!,
        lineTotalCents: mapValueOfType<int>(json, r'line_total_cents')!,
        modifiers: OrderModifierDTO.listFromJson(json[r'modifiers']),
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        orderId: mapValueOfType<String>(json, r'order_id')!,
        prepMinutes: mapValueOfType<int>(json, r'prep_minutes')!,
        productId: mapValueOfType<String>(json, r'product_id'),
        quantity: mapValueOfType<int>(json, r'quantity')!,
        readyAt: mapDateTime(json, r'ready_at', r''),
        startedAt: mapDateTime(json, r'started_at', r''),
        station: mapValueOfType<String>(json, r'station')!,
        status: mapValueOfType<String>(json, r'status')!,
        unitPriceCents: mapValueOfType<int>(json, r'unit_price_cents')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<OrderItemDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OrderItemDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OrderItemDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OrderItemDTO> mapFromJson(dynamic json) {
    final map = <String, OrderItemDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OrderItemDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OrderItemDTO-objects as value to a dart map
  static Map<String, List<OrderItemDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OrderItemDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OrderItemDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'allergens',
    'course',
    'created_at',
    'dietary',
    'held',
    'held_at',
    'id',
    'line_total_cents',
    'modifiers',
    'name_en',
    'name_pt',
    'notes',
    'order_id',
    'prep_minutes',
    'product_id',
    'quantity',
    'ready_at',
    'started_at',
    'station',
    'status',
    'unit_price_cents',
    'updated_at',
    'vat_rate_bps',
  };
}

