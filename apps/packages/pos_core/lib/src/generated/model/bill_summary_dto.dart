//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class BillSummaryDTO {
  /// Returns a new [BillSummaryDTO] instance.
  BillSummaryDTO({
    required this.closedAt,
    required this.createdAt,
    required this.discountCents,
    required this.id,
    required this.orderId,
    required this.paidCents,
    required this.pickupNumber,
    required this.remainingCents,
    required this.restaurantId,
    required this.sessionId,
    required this.status,
    required this.subtotalCents,
    required this.tableLabel,
    required this.totalCents,
    required this.type,
    required this.updatedAt,
    required this.vatCents,
  });

  DateTime? closedAt;

  DateTime createdAt;

  int discountCents;

  String id;

  String? orderId;

  int paidCents;

  int? pickupNumber;

  int remainingCents;

  String restaurantId;

  String? sessionId;

  String status;

  int subtotalCents;

  String tableLabel;

  int totalCents;

  String type;

  DateTime updatedAt;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BillSummaryDTO &&
    other.closedAt == closedAt &&
    other.createdAt == createdAt &&
    other.discountCents == discountCents &&
    other.id == id &&
    other.orderId == orderId &&
    other.paidCents == paidCents &&
    other.pickupNumber == pickupNumber &&
    other.remainingCents == remainingCents &&
    other.restaurantId == restaurantId &&
    other.sessionId == sessionId &&
    other.status == status &&
    other.subtotalCents == subtotalCents &&
    other.tableLabel == tableLabel &&
    other.totalCents == totalCents &&
    other.type == type &&
    other.updatedAt == updatedAt &&
    other.vatCents == vatCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closedAt == null ? 0 : closedAt!.hashCode) +
    (createdAt.hashCode) +
    (discountCents.hashCode) +
    (id.hashCode) +
    (orderId == null ? 0 : orderId!.hashCode) +
    (paidCents.hashCode) +
    (pickupNumber == null ? 0 : pickupNumber!.hashCode) +
    (remainingCents.hashCode) +
    (restaurantId.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (status.hashCode) +
    (subtotalCents.hashCode) +
    (tableLabel.hashCode) +
    (totalCents.hashCode) +
    (type.hashCode) +
    (updatedAt.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'BillSummaryDTO[closedAt=$closedAt, createdAt=$createdAt, discountCents=$discountCents, id=$id, orderId=$orderId, paidCents=$paidCents, pickupNumber=$pickupNumber, remainingCents=$remainingCents, restaurantId=$restaurantId, sessionId=$sessionId, status=$status, subtotalCents=$subtotalCents, tableLabel=$tableLabel, totalCents=$totalCents, type=$type, updatedAt=$updatedAt, vatCents=$vatCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.closedAt != null) {
      json[r'closed_at'] = this.closedAt!.toUtc().toIso8601String();
    } else {
      json[r'closed_at'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'discount_cents'] = this.discountCents;
      json[r'id'] = this.id;
    if (this.orderId != null) {
      json[r'order_id'] = this.orderId;
    } else {
      json[r'order_id'] = null;
    }
      json[r'paid_cents'] = this.paidCents;
    if (this.pickupNumber != null) {
      json[r'pickup_number'] = this.pickupNumber;
    } else {
      json[r'pickup_number'] = null;
    }
      json[r'remaining_cents'] = this.remainingCents;
      json[r'restaurant_id'] = this.restaurantId;
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
      json[r'status'] = this.status;
      json[r'subtotal_cents'] = this.subtotalCents;
      json[r'table_label'] = this.tableLabel;
      json[r'total_cents'] = this.totalCents;
      json[r'type'] = this.type;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'vat_cents'] = this.vatCents;
    return json;
  }

  /// Returns a new [BillSummaryDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BillSummaryDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closed_at'), 'Required key "BillSummaryDTO[closed_at]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "BillSummaryDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "BillSummaryDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'discount_cents'), 'Required key "BillSummaryDTO[discount_cents]" is missing from JSON.');
        assert(json[r'discount_cents'] != null, 'Required key "BillSummaryDTO[discount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "BillSummaryDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "BillSummaryDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'order_id'), 'Required key "BillSummaryDTO[order_id]" is missing from JSON.');
        assert(json.containsKey(r'paid_cents'), 'Required key "BillSummaryDTO[paid_cents]" is missing from JSON.');
        assert(json[r'paid_cents'] != null, 'Required key "BillSummaryDTO[paid_cents]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_number'), 'Required key "BillSummaryDTO[pickup_number]" is missing from JSON.');
        assert(json.containsKey(r'remaining_cents'), 'Required key "BillSummaryDTO[remaining_cents]" is missing from JSON.');
        assert(json[r'remaining_cents'] != null, 'Required key "BillSummaryDTO[remaining_cents]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "BillSummaryDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "BillSummaryDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "BillSummaryDTO[session_id]" is missing from JSON.');
        assert(json.containsKey(r'status'), 'Required key "BillSummaryDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "BillSummaryDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'subtotal_cents'), 'Required key "BillSummaryDTO[subtotal_cents]" is missing from JSON.');
        assert(json[r'subtotal_cents'] != null, 'Required key "BillSummaryDTO[subtotal_cents]" has a null value in JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "BillSummaryDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "BillSummaryDTO[table_label]" has a null value in JSON.');
        assert(json.containsKey(r'total_cents'), 'Required key "BillSummaryDTO[total_cents]" is missing from JSON.');
        assert(json[r'total_cents'] != null, 'Required key "BillSummaryDTO[total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'type'), 'Required key "BillSummaryDTO[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "BillSummaryDTO[type]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "BillSummaryDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "BillSummaryDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "BillSummaryDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "BillSummaryDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return BillSummaryDTO(
        closedAt: mapDateTime(json, r'closed_at', r''),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        discountCents: mapValueOfType<int>(json, r'discount_cents')!,
        id: mapValueOfType<String>(json, r'id')!,
        orderId: mapValueOfType<String>(json, r'order_id'),
        paidCents: mapValueOfType<int>(json, r'paid_cents')!,
        pickupNumber: mapValueOfType<int>(json, r'pickup_number'),
        remainingCents: mapValueOfType<int>(json, r'remaining_cents')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        sessionId: mapValueOfType<String>(json, r'session_id'),
        status: mapValueOfType<String>(json, r'status')!,
        subtotalCents: mapValueOfType<int>(json, r'subtotal_cents')!,
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
        totalCents: mapValueOfType<int>(json, r'total_cents')!,
        type: mapValueOfType<String>(json, r'type')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
      );
    }
    return null;
  }

  static List<BillSummaryDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BillSummaryDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BillSummaryDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BillSummaryDTO> mapFromJson(dynamic json) {
    final map = <String, BillSummaryDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BillSummaryDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BillSummaryDTO-objects as value to a dart map
  static Map<String, List<BillSummaryDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BillSummaryDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BillSummaryDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closed_at',
    'created_at',
    'discount_cents',
    'id',
    'order_id',
    'paid_cents',
    'pickup_number',
    'remaining_cents',
    'restaurant_id',
    'session_id',
    'status',
    'subtotal_cents',
    'table_label',
    'total_cents',
    'type',
    'updated_at',
    'vat_cents',
  };
}

