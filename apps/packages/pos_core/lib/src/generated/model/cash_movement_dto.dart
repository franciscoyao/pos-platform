//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CashMovementDTO {
  /// Returns a new [CashMovementDTO] instance.
  CashMovementDTO({
    required this.amountCents,
    required this.createdAt,
    required this.createdBy,
    required this.id,
    required this.movementType,
    required this.reason,
    required this.shiftId,
  });

  int amountCents;

  DateTime createdAt;

  String? createdBy;

  String id;

  String movementType;

  String reason;

  String shiftId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CashMovementDTO &&
    other.amountCents == amountCents &&
    other.createdAt == createdAt &&
    other.createdBy == createdBy &&
    other.id == id &&
    other.movementType == movementType &&
    other.reason == reason &&
    other.shiftId == shiftId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amountCents.hashCode) +
    (createdAt.hashCode) +
    (createdBy == null ? 0 : createdBy!.hashCode) +
    (id.hashCode) +
    (movementType.hashCode) +
    (reason.hashCode) +
    (shiftId.hashCode);

  @override
  String toString() => 'CashMovementDTO[amountCents=$amountCents, createdAt=$createdAt, createdBy=$createdBy, id=$id, movementType=$movementType, reason=$reason, shiftId=$shiftId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount_cents'] = this.amountCents;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.createdBy != null) {
      json[r'created_by'] = this.createdBy;
    } else {
      json[r'created_by'] = null;
    }
      json[r'id'] = this.id;
      json[r'movement_type'] = this.movementType;
      json[r'reason'] = this.reason;
      json[r'shift_id'] = this.shiftId;
    return json;
  }

  /// Returns a new [CashMovementDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CashMovementDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount_cents'), 'Required key "CashMovementDTO[amount_cents]" is missing from JSON.');
        assert(json[r'amount_cents'] != null, 'Required key "CashMovementDTO[amount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "CashMovementDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "CashMovementDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'created_by'), 'Required key "CashMovementDTO[created_by]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "CashMovementDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "CashMovementDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'movement_type'), 'Required key "CashMovementDTO[movement_type]" is missing from JSON.');
        assert(json[r'movement_type'] != null, 'Required key "CashMovementDTO[movement_type]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "CashMovementDTO[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "CashMovementDTO[reason]" has a null value in JSON.');
        assert(json.containsKey(r'shift_id'), 'Required key "CashMovementDTO[shift_id]" is missing from JSON.');
        assert(json[r'shift_id'] != null, 'Required key "CashMovementDTO[shift_id]" has a null value in JSON.');
        return true;
      }());

      return CashMovementDTO(
        amountCents: mapValueOfType<int>(json, r'amount_cents')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        createdBy: mapValueOfType<String>(json, r'created_by'),
        id: mapValueOfType<String>(json, r'id')!,
        movementType: mapValueOfType<String>(json, r'movement_type')!,
        reason: mapValueOfType<String>(json, r'reason')!,
        shiftId: mapValueOfType<String>(json, r'shift_id')!,
      );
    }
    return null;
  }

  static List<CashMovementDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CashMovementDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CashMovementDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CashMovementDTO> mapFromJson(dynamic json) {
    final map = <String, CashMovementDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CashMovementDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CashMovementDTO-objects as value to a dart map
  static Map<String, List<CashMovementDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CashMovementDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CashMovementDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount_cents',
    'created_at',
    'created_by',
    'id',
    'movement_type',
    'reason',
    'shift_id',
  };
}

