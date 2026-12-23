//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class BillDiscountDTO {
  /// Returns a new [BillDiscountDTO] instance.
  BillDiscountDTO({
    required this.amountCents,
    required this.billId,
    required this.createdAt,
    required this.createdBy,
    required this.createdByName,
    required this.id,
    required this.reason,
  });

  int amountCents;

  String billId;

  DateTime createdAt;

  String? createdBy;

  String? createdByName;

  String id;

  String reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BillDiscountDTO &&
    other.amountCents == amountCents &&
    other.billId == billId &&
    other.createdAt == createdAt &&
    other.createdBy == createdBy &&
    other.createdByName == createdByName &&
    other.id == id &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amountCents.hashCode) +
    (billId.hashCode) +
    (createdAt.hashCode) +
    (createdBy == null ? 0 : createdBy!.hashCode) +
    (createdByName == null ? 0 : createdByName!.hashCode) +
    (id.hashCode) +
    (reason.hashCode);

  @override
  String toString() => 'BillDiscountDTO[amountCents=$amountCents, billId=$billId, createdAt=$createdAt, createdBy=$createdBy, createdByName=$createdByName, id=$id, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount_cents'] = this.amountCents;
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
      json[r'reason'] = this.reason;
    return json;
  }

  /// Returns a new [BillDiscountDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BillDiscountDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount_cents'), 'Required key "BillDiscountDTO[amount_cents]" is missing from JSON.');
        assert(json[r'amount_cents'] != null, 'Required key "BillDiscountDTO[amount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'bill_id'), 'Required key "BillDiscountDTO[bill_id]" is missing from JSON.');
        assert(json[r'bill_id'] != null, 'Required key "BillDiscountDTO[bill_id]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "BillDiscountDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "BillDiscountDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'created_by'), 'Required key "BillDiscountDTO[created_by]" is missing from JSON.');
        assert(json.containsKey(r'created_by_name'), 'Required key "BillDiscountDTO[created_by_name]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "BillDiscountDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "BillDiscountDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "BillDiscountDTO[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "BillDiscountDTO[reason]" has a null value in JSON.');
        return true;
      }());

      return BillDiscountDTO(
        amountCents: mapValueOfType<int>(json, r'amount_cents')!,
        billId: mapValueOfType<String>(json, r'bill_id')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        createdBy: mapValueOfType<String>(json, r'created_by'),
        createdByName: mapValueOfType<String>(json, r'created_by_name'),
        id: mapValueOfType<String>(json, r'id')!,
        reason: mapValueOfType<String>(json, r'reason')!,
      );
    }
    return null;
  }

  static List<BillDiscountDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BillDiscountDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BillDiscountDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BillDiscountDTO> mapFromJson(dynamic json) {
    final map = <String, BillDiscountDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BillDiscountDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BillDiscountDTO-objects as value to a dart map
  static Map<String, List<BillDiscountDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BillDiscountDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BillDiscountDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount_cents',
    'bill_id',
    'created_at',
    'created_by',
    'created_by_name',
    'id',
    'reason',
  };
}

