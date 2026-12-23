//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class OrderDTO {
  /// Returns a new [OrderDTO] instance.
  OrderDTO({
    required this.billId,
    required this.createdAt,
    required this.id,
    this.items = const [],
    required this.notes,
    required this.pickupNumber,
    required this.restaurantId,
    required this.roundNumber,
    required this.sessionId,
    required this.submissionId,
    required this.tableId,
    required this.type,
    required this.updatedAt,
  });

  String? billId;

  DateTime createdAt;

  String id;

  List<OrderItemDTO>? items;

  String notes;

  int? pickupNumber;

  String restaurantId;

  int roundNumber;

  String? sessionId;

  String submissionId;

  String? tableId;

  String type;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OrderDTO &&
    other.billId == billId &&
    other.createdAt == createdAt &&
    other.id == id &&
    _deepEquality.equals(other.items, items) &&
    other.notes == notes &&
    other.pickupNumber == pickupNumber &&
    other.restaurantId == restaurantId &&
    other.roundNumber == roundNumber &&
    other.sessionId == sessionId &&
    other.submissionId == submissionId &&
    other.tableId == tableId &&
    other.type == type &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (billId == null ? 0 : billId!.hashCode) +
    (createdAt.hashCode) +
    (id.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (notes.hashCode) +
    (pickupNumber == null ? 0 : pickupNumber!.hashCode) +
    (restaurantId.hashCode) +
    (roundNumber.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (submissionId.hashCode) +
    (tableId == null ? 0 : tableId!.hashCode) +
    (type.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'OrderDTO[billId=$billId, createdAt=$createdAt, id=$id, items=$items, notes=$notes, pickupNumber=$pickupNumber, restaurantId=$restaurantId, roundNumber=$roundNumber, sessionId=$sessionId, submissionId=$submissionId, tableId=$tableId, type=$type, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.billId != null) {
      json[r'bill_id'] = this.billId;
    } else {
      json[r'bill_id'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'notes'] = this.notes;
    if (this.pickupNumber != null) {
      json[r'pickup_number'] = this.pickupNumber;
    } else {
      json[r'pickup_number'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'round_number'] = this.roundNumber;
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
      json[r'submission_id'] = this.submissionId;
    if (this.tableId != null) {
      json[r'table_id'] = this.tableId;
    } else {
      json[r'table_id'] = null;
    }
      json[r'type'] = this.type;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [OrderDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OrderDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'bill_id'), 'Required key "OrderDTO[bill_id]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "OrderDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "OrderDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "OrderDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "OrderDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "OrderDTO[items]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "OrderDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "OrderDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_number'), 'Required key "OrderDTO[pickup_number]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "OrderDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "OrderDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'round_number'), 'Required key "OrderDTO[round_number]" is missing from JSON.');
        assert(json[r'round_number'] != null, 'Required key "OrderDTO[round_number]" has a null value in JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "OrderDTO[session_id]" is missing from JSON.');
        assert(json.containsKey(r'submission_id'), 'Required key "OrderDTO[submission_id]" is missing from JSON.');
        assert(json[r'submission_id'] != null, 'Required key "OrderDTO[submission_id]" has a null value in JSON.');
        assert(json.containsKey(r'table_id'), 'Required key "OrderDTO[table_id]" is missing from JSON.');
        assert(json.containsKey(r'type'), 'Required key "OrderDTO[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "OrderDTO[type]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "OrderDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "OrderDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return OrderDTO(
        billId: mapValueOfType<String>(json, r'bill_id'),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        items: OrderItemDTO.listFromJson(json[r'items']),
        notes: mapValueOfType<String>(json, r'notes')!,
        pickupNumber: mapValueOfType<int>(json, r'pickup_number'),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        roundNumber: mapValueOfType<int>(json, r'round_number')!,
        sessionId: mapValueOfType<String>(json, r'session_id'),
        submissionId: mapValueOfType<String>(json, r'submission_id')!,
        tableId: mapValueOfType<String>(json, r'table_id'),
        type: mapValueOfType<String>(json, r'type')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<OrderDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OrderDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OrderDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OrderDTO> mapFromJson(dynamic json) {
    final map = <String, OrderDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OrderDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OrderDTO-objects as value to a dart map
  static Map<String, List<OrderDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OrderDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OrderDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'bill_id',
    'created_at',
    'id',
    'items',
    'notes',
    'pickup_number',
    'restaurant_id',
    'round_number',
    'session_id',
    'submission_id',
    'table_id',
    'type',
    'updated_at',
  };
}

