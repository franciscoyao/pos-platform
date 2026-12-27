//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class BillItemDTO {
  /// Returns a new [BillItemDTO] instance.
  BillItemDTO({
    required this.allocatedCents,
    required this.billId,
    required this.course,
    required this.createdAt,
    required this.id,
    required this.lineTotalCents,
    required this.modifiersText,
    required this.nameEn,
    required this.namePt,
    required this.orderId,
    required this.orderItemId,
    required this.productId,
    required this.quantity,
    required this.station,
    required this.unitPriceCents,
    required this.vatCents,
    required this.vatRateBps,
  });

  int allocatedCents;

  String billId;

  String course;

  DateTime createdAt;

  String id;

  int lineTotalCents;

  String modifiersText;

  String nameEn;

  String namePt;

  String? orderId;

  String? orderItemId;

  String? productId;

  int quantity;

  String station;

  int unitPriceCents;

  int vatCents;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BillItemDTO &&
    other.allocatedCents == allocatedCents &&
    other.billId == billId &&
    other.course == course &&
    other.createdAt == createdAt &&
    other.id == id &&
    other.lineTotalCents == lineTotalCents &&
    other.modifiersText == modifiersText &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.orderId == orderId &&
    other.orderItemId == orderItemId &&
    other.productId == productId &&
    other.quantity == quantity &&
    other.station == station &&
    other.unitPriceCents == unitPriceCents &&
    other.vatCents == vatCents &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allocatedCents.hashCode) +
    (billId.hashCode) +
    (course.hashCode) +
    (createdAt.hashCode) +
    (id.hashCode) +
    (lineTotalCents.hashCode) +
    (modifiersText.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (orderId == null ? 0 : orderId!.hashCode) +
    (orderItemId == null ? 0 : orderItemId!.hashCode) +
    (productId == null ? 0 : productId!.hashCode) +
    (quantity.hashCode) +
    (station.hashCode) +
    (unitPriceCents.hashCode) +
    (vatCents.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'BillItemDTO[allocatedCents=$allocatedCents, billId=$billId, course=$course, createdAt=$createdAt, id=$id, lineTotalCents=$lineTotalCents, modifiersText=$modifiersText, nameEn=$nameEn, namePt=$namePt, orderId=$orderId, orderItemId=$orderItemId, productId=$productId, quantity=$quantity, station=$station, unitPriceCents=$unitPriceCents, vatCents=$vatCents, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'allocated_cents'] = this.allocatedCents;
      json[r'bill_id'] = this.billId;
      json[r'course'] = this.course;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'line_total_cents'] = this.lineTotalCents;
      json[r'modifiers_text'] = this.modifiersText;
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
    if (this.orderId != null) {
      json[r'order_id'] = this.orderId;
    } else {
      json[r'order_id'] = null;
    }
    if (this.orderItemId != null) {
      json[r'order_item_id'] = this.orderItemId;
    } else {
      json[r'order_item_id'] = null;
    }
    if (this.productId != null) {
      json[r'product_id'] = this.productId;
    } else {
      json[r'product_id'] = null;
    }
      json[r'quantity'] = this.quantity;
      json[r'station'] = this.station;
      json[r'unit_price_cents'] = this.unitPriceCents;
      json[r'vat_cents'] = this.vatCents;
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [BillItemDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BillItemDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'allocated_cents'), 'Required key "BillItemDTO[allocated_cents]" is missing from JSON.');
        assert(json[r'allocated_cents'] != null, 'Required key "BillItemDTO[allocated_cents]" has a null value in JSON.');
        assert(json.containsKey(r'bill_id'), 'Required key "BillItemDTO[bill_id]" is missing from JSON.');
        assert(json[r'bill_id'] != null, 'Required key "BillItemDTO[bill_id]" has a null value in JSON.');
        assert(json.containsKey(r'course'), 'Required key "BillItemDTO[course]" is missing from JSON.');
        assert(json[r'course'] != null, 'Required key "BillItemDTO[course]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "BillItemDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "BillItemDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "BillItemDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "BillItemDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'line_total_cents'), 'Required key "BillItemDTO[line_total_cents]" is missing from JSON.');
        assert(json[r'line_total_cents'] != null, 'Required key "BillItemDTO[line_total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'modifiers_text'), 'Required key "BillItemDTO[modifiers_text]" is missing from JSON.');
        assert(json[r'modifiers_text'] != null, 'Required key "BillItemDTO[modifiers_text]" has a null value in JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "BillItemDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "BillItemDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "BillItemDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "BillItemDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'order_id'), 'Required key "BillItemDTO[order_id]" is missing from JSON.');
        assert(json.containsKey(r'order_item_id'), 'Required key "BillItemDTO[order_item_id]" is missing from JSON.');
        assert(json.containsKey(r'product_id'), 'Required key "BillItemDTO[product_id]" is missing from JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "BillItemDTO[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "BillItemDTO[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "BillItemDTO[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "BillItemDTO[station]" has a null value in JSON.');
        assert(json.containsKey(r'unit_price_cents'), 'Required key "BillItemDTO[unit_price_cents]" is missing from JSON.');
        assert(json[r'unit_price_cents'] != null, 'Required key "BillItemDTO[unit_price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "BillItemDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "BillItemDTO[vat_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "BillItemDTO[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "BillItemDTO[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return BillItemDTO(
        allocatedCents: mapValueOfType<int>(json, r'allocated_cents')!,
        billId: mapValueOfType<String>(json, r'bill_id')!,
        course: mapValueOfType<String>(json, r'course')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        lineTotalCents: mapValueOfType<int>(json, r'line_total_cents')!,
        modifiersText: mapValueOfType<String>(json, r'modifiers_text')!,
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        orderId: mapValueOfType<String>(json, r'order_id'),
        orderItemId: mapValueOfType<String>(json, r'order_item_id'),
        productId: mapValueOfType<String>(json, r'product_id'),
        quantity: mapValueOfType<int>(json, r'quantity')!,
        station: mapValueOfType<String>(json, r'station')!,
        unitPriceCents: mapValueOfType<int>(json, r'unit_price_cents')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<BillItemDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BillItemDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BillItemDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BillItemDTO> mapFromJson(dynamic json) {
    final map = <String, BillItemDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BillItemDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BillItemDTO-objects as value to a dart map
  static Map<String, List<BillItemDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BillItemDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BillItemDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'allocated_cents',
    'bill_id',
    'course',
    'created_at',
    'id',
    'line_total_cents',
    'modifiers_text',
    'name_en',
    'name_pt',
    'order_id',
    'order_item_id',
    'product_id',
    'quantity',
    'station',
    'unit_price_cents',
    'vat_cents',
    'vat_rate_bps',
  };
}

