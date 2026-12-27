//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PaymentDTO {
  /// Returns a new [PaymentDTO] instance.
  PaymentDTO({
    this.allocations = const [],
    required this.amountCents,
    required this.billId,
    required this.changeCents,
    required this.createdAt,
    required this.createdBy,
    required this.createdByName,
    required this.id,
    required this.method,
    required this.reference,
    required this.refundableCents,
    required this.refundedCents,
    required this.restaurantId,
    this.sessionId,
    required this.shiftId,
    this.tableLabel,
    required this.tenderedCents,
  });

  List<PaymentAllocationDTO>? allocations;

  int amountCents;

  String billId;

  int changeCents;

  DateTime createdAt;

  String? createdBy;

  String? createdByName;

  String id;

  String method;

  String reference;

  int refundableCents;

  int refundedCents;

  String restaurantId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sessionId;

  String? shiftId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? tableLabel;

  int? tenderedCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaymentDTO &&
    _deepEquality.equals(other.allocations, allocations) &&
    other.amountCents == amountCents &&
    other.billId == billId &&
    other.changeCents == changeCents &&
    other.createdAt == createdAt &&
    other.createdBy == createdBy &&
    other.createdByName == createdByName &&
    other.id == id &&
    other.method == method &&
    other.reference == reference &&
    other.refundableCents == refundableCents &&
    other.refundedCents == refundedCents &&
    other.restaurantId == restaurantId &&
    other.sessionId == sessionId &&
    other.shiftId == shiftId &&
    other.tableLabel == tableLabel &&
    other.tenderedCents == tenderedCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allocations == null ? 0 : allocations!.hashCode) +
    (amountCents.hashCode) +
    (billId.hashCode) +
    (changeCents.hashCode) +
    (createdAt.hashCode) +
    (createdBy == null ? 0 : createdBy!.hashCode) +
    (createdByName == null ? 0 : createdByName!.hashCode) +
    (id.hashCode) +
    (method.hashCode) +
    (reference.hashCode) +
    (refundableCents.hashCode) +
    (refundedCents.hashCode) +
    (restaurantId.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (shiftId == null ? 0 : shiftId!.hashCode) +
    (tableLabel == null ? 0 : tableLabel!.hashCode) +
    (tenderedCents == null ? 0 : tenderedCents!.hashCode);

  @override
  String toString() => 'PaymentDTO[allocations=$allocations, amountCents=$amountCents, billId=$billId, changeCents=$changeCents, createdAt=$createdAt, createdBy=$createdBy, createdByName=$createdByName, id=$id, method=$method, reference=$reference, refundableCents=$refundableCents, refundedCents=$refundedCents, restaurantId=$restaurantId, sessionId=$sessionId, shiftId=$shiftId, tableLabel=$tableLabel, tenderedCents=$tenderedCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.allocations != null) {
      json[r'allocations'] = this.allocations;
    } else {
      json[r'allocations'] = null;
    }
      json[r'amount_cents'] = this.amountCents;
      json[r'bill_id'] = this.billId;
      json[r'change_cents'] = this.changeCents;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.createdBy != null) {
      json[r'created_by'] = this.createdBy;
    } else {
      json[r'created_by'] = null;
    }
    if (this.createdByName != null) {
      json[r'created_by_name'] = this.createdByName;
    } else {
      json[r'created_by_name'] = null;
    }
      json[r'id'] = this.id;
      json[r'method'] = this.method;
      json[r'reference'] = this.reference;
      json[r'refundable_cents'] = this.refundableCents;
      json[r'refunded_cents'] = this.refundedCents;
      json[r'restaurant_id'] = this.restaurantId;
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
    if (this.shiftId != null) {
      json[r'shift_id'] = this.shiftId;
    } else {
      json[r'shift_id'] = null;
    }
    if (this.tableLabel != null) {
      json[r'table_label'] = this.tableLabel;
    } else {
      json[r'table_label'] = null;
    }
    if (this.tenderedCents != null) {
      json[r'tendered_cents'] = this.tenderedCents;
    } else {
      json[r'tendered_cents'] = null;
    }
    return json;
  }

  /// Returns a new [PaymentDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaymentDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount_cents'), 'Required key "PaymentDTO[amount_cents]" is missing from JSON.');
        assert(json[r'amount_cents'] != null, 'Required key "PaymentDTO[amount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'bill_id'), 'Required key "PaymentDTO[bill_id]" is missing from JSON.');
        assert(json[r'bill_id'] != null, 'Required key "PaymentDTO[bill_id]" has a null value in JSON.');
        assert(json.containsKey(r'change_cents'), 'Required key "PaymentDTO[change_cents]" is missing from JSON.');
        assert(json[r'change_cents'] != null, 'Required key "PaymentDTO[change_cents]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "PaymentDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "PaymentDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'created_by'), 'Required key "PaymentDTO[created_by]" is missing from JSON.');
        assert(json.containsKey(r'created_by_name'), 'Required key "PaymentDTO[created_by_name]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "PaymentDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PaymentDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'method'), 'Required key "PaymentDTO[method]" is missing from JSON.');
        assert(json[r'method'] != null, 'Required key "PaymentDTO[method]" has a null value in JSON.');
        assert(json.containsKey(r'reference'), 'Required key "PaymentDTO[reference]" is missing from JSON.');
        assert(json[r'reference'] != null, 'Required key "PaymentDTO[reference]" has a null value in JSON.');
        assert(json.containsKey(r'refundable_cents'), 'Required key "PaymentDTO[refundable_cents]" is missing from JSON.');
        assert(json[r'refundable_cents'] != null, 'Required key "PaymentDTO[refundable_cents]" has a null value in JSON.');
        assert(json.containsKey(r'refunded_cents'), 'Required key "PaymentDTO[refunded_cents]" is missing from JSON.');
        assert(json[r'refunded_cents'] != null, 'Required key "PaymentDTO[refunded_cents]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "PaymentDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "PaymentDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'shift_id'), 'Required key "PaymentDTO[shift_id]" is missing from JSON.');
        assert(json.containsKey(r'tendered_cents'), 'Required key "PaymentDTO[tendered_cents]" is missing from JSON.');
        return true;
      }());

      return PaymentDTO(
        allocations: PaymentAllocationDTO.listFromJson(json[r'allocations']),
        amountCents: mapValueOfType<int>(json, r'amount_cents')!,
        billId: mapValueOfType<String>(json, r'bill_id')!,
        changeCents: mapValueOfType<int>(json, r'change_cents')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        createdBy: mapValueOfType<String>(json, r'created_by'),
        createdByName: mapValueOfType<String>(json, r'created_by_name'),
        id: mapValueOfType<String>(json, r'id')!,
        method: mapValueOfType<String>(json, r'method')!,
        reference: mapValueOfType<String>(json, r'reference')!,
        refundableCents: mapValueOfType<int>(json, r'refundable_cents')!,
        refundedCents: mapValueOfType<int>(json, r'refunded_cents')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        sessionId: mapValueOfType<String>(json, r'session_id'),
        shiftId: mapValueOfType<String>(json, r'shift_id'),
        tableLabel: mapValueOfType<String>(json, r'table_label'),
        tenderedCents: mapValueOfType<int>(json, r'tendered_cents'),
      );
    }
    return null;
  }

  static List<PaymentDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaymentDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaymentDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaymentDTO> mapFromJson(dynamic json) {
    final map = <String, PaymentDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaymentDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaymentDTO-objects as value to a dart map
  static Map<String, List<PaymentDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaymentDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaymentDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount_cents',
    'bill_id',
    'change_cents',
    'created_at',
    'created_by',
    'created_by_name',
    'id',
    'method',
    'reference',
    'refundable_cents',
    'refunded_cents',
    'restaurant_id',
    'shift_id',
    'tendered_cents',
  };
}

