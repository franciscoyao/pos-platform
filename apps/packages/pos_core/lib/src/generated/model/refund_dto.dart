//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RefundDTO {
  /// Returns a new [RefundDTO] instance.
  RefundDTO({
    required this.amountCents,
    required this.authorizedBy,
    required this.billId,
    required this.createdAt,
    required this.createdBy,
    required this.createdByName,
    required this.id,
    required this.paymentId,
    required this.reason,
    required this.restaurantId,
    required this.shiftId,
  });

  int amountCents;

  String authorizedBy;

  String billId;

  DateTime createdAt;

  String? createdBy;

  String? createdByName;

  String id;

  String paymentId;

  String reason;

  String restaurantId;

  String? shiftId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RefundDTO &&
    other.amountCents == amountCents &&
    other.authorizedBy == authorizedBy &&
    other.billId == billId &&
    other.createdAt == createdAt &&
    other.createdBy == createdBy &&
    other.createdByName == createdByName &&
    other.id == id &&
    other.paymentId == paymentId &&
    other.reason == reason &&
    other.restaurantId == restaurantId &&
    other.shiftId == shiftId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amountCents.hashCode) +
    (authorizedBy.hashCode) +
    (billId.hashCode) +
    (createdAt.hashCode) +
    (createdBy == null ? 0 : createdBy!.hashCode) +
    (createdByName == null ? 0 : createdByName!.hashCode) +
    (id.hashCode) +
    (paymentId.hashCode) +
    (reason.hashCode) +
    (restaurantId.hashCode) +
    (shiftId == null ? 0 : shiftId!.hashCode);

  @override
  String toString() => 'RefundDTO[amountCents=$amountCents, authorizedBy=$authorizedBy, billId=$billId, createdAt=$createdAt, createdBy=$createdBy, createdByName=$createdByName, id=$id, paymentId=$paymentId, reason=$reason, restaurantId=$restaurantId, shiftId=$shiftId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount_cents'] = this.amountCents;
      json[r'authorized_by'] = this.authorizedBy;
      json[r'bill_id'] = this.billId;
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
      json[r'payment_id'] = this.paymentId;
      json[r'reason'] = this.reason;
      json[r'restaurant_id'] = this.restaurantId;
    if (this.shiftId != null) {
      json[r'shift_id'] = this.shiftId;
    } else {
      json[r'shift_id'] = null;
    }
    return json;
  }

  /// Returns a new [RefundDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RefundDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount_cents'), 'Required key "RefundDTO[amount_cents]" is missing from JSON.');
        assert(json[r'amount_cents'] != null, 'Required key "RefundDTO[amount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'authorized_by'), 'Required key "RefundDTO[authorized_by]" is missing from JSON.');
        assert(json[r'authorized_by'] != null, 'Required key "RefundDTO[authorized_by]" has a null value in JSON.');
        assert(json.containsKey(r'bill_id'), 'Required key "RefundDTO[bill_id]" is missing from JSON.');
        assert(json[r'bill_id'] != null, 'Required key "RefundDTO[bill_id]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "RefundDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "RefundDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'created_by'), 'Required key "RefundDTO[created_by]" is missing from JSON.');
        assert(json.containsKey(r'created_by_name'), 'Required key "RefundDTO[created_by_name]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "RefundDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RefundDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'payment_id'), 'Required key "RefundDTO[payment_id]" is missing from JSON.');
        assert(json[r'payment_id'] != null, 'Required key "RefundDTO[payment_id]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "RefundDTO[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "RefundDTO[reason]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "RefundDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "RefundDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'shift_id'), 'Required key "RefundDTO[shift_id]" is missing from JSON.');
        return true;
      }());

      return RefundDTO(
        amountCents: mapValueOfType<int>(json, r'amount_cents')!,
        authorizedBy: mapValueOfType<String>(json, r'authorized_by')!,
        billId: mapValueOfType<String>(json, r'bill_id')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        createdBy: mapValueOfType<String>(json, r'created_by'),
        createdByName: mapValueOfType<String>(json, r'created_by_name'),
        id: mapValueOfType<String>(json, r'id')!,
        paymentId: mapValueOfType<String>(json, r'payment_id')!,
        reason: mapValueOfType<String>(json, r'reason')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        shiftId: mapValueOfType<String>(json, r'shift_id'),
      );
    }
    return null;
  }

  static List<RefundDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RefundDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RefundDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RefundDTO> mapFromJson(dynamic json) {
    final map = <String, RefundDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RefundDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RefundDTO-objects as value to a dart map
  static Map<String, List<RefundDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RefundDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RefundDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount_cents',
    'authorized_by',
    'bill_id',
    'created_at',
    'created_by',
    'created_by_name',
    'id',
    'payment_id',
    'reason',
    'restaurant_id',
    'shift_id',
  };
}

