//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReservationBlockDTO {
  /// Returns a new [ReservationBlockDTO] instance.
  ReservationBlockDTO({
    required this.createdAt,
    required this.endsAt,
    required this.id,
    required this.reason,
    required this.restaurantId,
    required this.startsAt,
    required this.tableId,
    required this.tableLabel,
  });

  DateTime createdAt;

  DateTime endsAt;

  String id;

  String reason;

  String restaurantId;

  DateTime startsAt;

  String? tableId;

  String tableLabel;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReservationBlockDTO &&
    other.createdAt == createdAt &&
    other.endsAt == endsAt &&
    other.id == id &&
    other.reason == reason &&
    other.restaurantId == restaurantId &&
    other.startsAt == startsAt &&
    other.tableId == tableId &&
    other.tableLabel == tableLabel;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (endsAt.hashCode) +
    (id.hashCode) +
    (reason.hashCode) +
    (restaurantId.hashCode) +
    (startsAt.hashCode) +
    (tableId == null ? 0 : tableId!.hashCode) +
    (tableLabel.hashCode);

  @override
  String toString() => 'ReservationBlockDTO[createdAt=$createdAt, endsAt=$endsAt, id=$id, reason=$reason, restaurantId=$restaurantId, startsAt=$startsAt, tableId=$tableId, tableLabel=$tableLabel]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'ends_at'] = this.endsAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'reason'] = this.reason;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'starts_at'] = this.startsAt.toUtc().toIso8601String();
    if (this.tableId != null) {
      json[r'table_id'] = this.tableId;
    } else {
      json[r'table_id'] = null;
    }
      json[r'table_label'] = this.tableLabel;
    return json;
  }

  /// Returns a new [ReservationBlockDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReservationBlockDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "ReservationBlockDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "ReservationBlockDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'ends_at'), 'Required key "ReservationBlockDTO[ends_at]" is missing from JSON.');
        assert(json[r'ends_at'] != null, 'Required key "ReservationBlockDTO[ends_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ReservationBlockDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ReservationBlockDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "ReservationBlockDTO[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "ReservationBlockDTO[reason]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "ReservationBlockDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "ReservationBlockDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'starts_at'), 'Required key "ReservationBlockDTO[starts_at]" is missing from JSON.');
        assert(json[r'starts_at'] != null, 'Required key "ReservationBlockDTO[starts_at]" has a null value in JSON.');
        assert(json.containsKey(r'table_id'), 'Required key "ReservationBlockDTO[table_id]" is missing from JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "ReservationBlockDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "ReservationBlockDTO[table_label]" has a null value in JSON.');
        return true;
      }());

      return ReservationBlockDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        endsAt: mapDateTime(json, r'ends_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        reason: mapValueOfType<String>(json, r'reason')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        startsAt: mapDateTime(json, r'starts_at', r'')!,
        tableId: mapValueOfType<String>(json, r'table_id'),
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
      );
    }
    return null;
  }

  static List<ReservationBlockDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReservationBlockDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReservationBlockDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReservationBlockDTO> mapFromJson(dynamic json) {
    final map = <String, ReservationBlockDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReservationBlockDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReservationBlockDTO-objects as value to a dart map
  static Map<String, List<ReservationBlockDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReservationBlockDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReservationBlockDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'ends_at',
    'id',
    'reason',
    'restaurant_id',
    'starts_at',
    'table_id',
    'table_label',
  };
}

