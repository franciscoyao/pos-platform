//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ShiftDTO {
  /// Returns a new [ShiftDTO] instance.
  ShiftDTO({
    required this.closedAt,
    required this.closedBy,
    required this.closedByName,
    required this.countedClosingCents,
    required this.differenceCents,
    required this.expectedClosingCents,
    required this.id,
    required this.notes,
    required this.openedAt,
    required this.openedBy,
    required this.openedByName,
    required this.openingFloatCents,
    required this.restaurantId,
    required this.status,
    required this.summary,
  });

  DateTime? closedAt;

  String? closedBy;

  String closedByName;

  int? countedClosingCents;

  int? differenceCents;

  int? expectedClosingCents;

  String id;

  String notes;

  DateTime openedAt;

  String? openedBy;

  String openedByName;

  int openingFloatCents;

  String restaurantId;

  String status;

  ShiftSummaryDTO summary;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShiftDTO &&
    other.closedAt == closedAt &&
    other.closedBy == closedBy &&
    other.closedByName == closedByName &&
    other.countedClosingCents == countedClosingCents &&
    other.differenceCents == differenceCents &&
    other.expectedClosingCents == expectedClosingCents &&
    other.id == id &&
    other.notes == notes &&
    other.openedAt == openedAt &&
    other.openedBy == openedBy &&
    other.openedByName == openedByName &&
    other.openingFloatCents == openingFloatCents &&
    other.restaurantId == restaurantId &&
    other.status == status &&
    other.summary == summary;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closedAt == null ? 0 : closedAt!.hashCode) +
    (closedBy == null ? 0 : closedBy!.hashCode) +
    (closedByName.hashCode) +
    (countedClosingCents == null ? 0 : countedClosingCents!.hashCode) +
    (differenceCents == null ? 0 : differenceCents!.hashCode) +
    (expectedClosingCents == null ? 0 : expectedClosingCents!.hashCode) +
    (id.hashCode) +
    (notes.hashCode) +
    (openedAt.hashCode) +
    (openedBy == null ? 0 : openedBy!.hashCode) +
    (openedByName.hashCode) +
    (openingFloatCents.hashCode) +
    (restaurantId.hashCode) +
    (status.hashCode) +
    (summary.hashCode);

  @override
  String toString() => 'ShiftDTO[closedAt=$closedAt, closedBy=$closedBy, closedByName=$closedByName, countedClosingCents=$countedClosingCents, differenceCents=$differenceCents, expectedClosingCents=$expectedClosingCents, id=$id, notes=$notes, openedAt=$openedAt, openedBy=$openedBy, openedByName=$openedByName, openingFloatCents=$openingFloatCents, restaurantId=$restaurantId, status=$status, summary=$summary]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.closedAt != null) {
      json[r'closed_at'] = this.closedAt!.toUtc().toIso8601String();
    } else {
      json[r'closed_at'] = null;
    }
    if (this.closedBy != null) {
      json[r'closed_by'] = this.closedBy;
    } else {
      json[r'closed_by'] = null;
    }
      json[r'closed_by_name'] = this.closedByName;
    if (this.countedClosingCents != null) {
      json[r'counted_closing_cents'] = this.countedClosingCents;
    } else {
      json[r'counted_closing_cents'] = null;
    }
    if (this.differenceCents != null) {
      json[r'difference_cents'] = this.differenceCents;
    } else {
      json[r'difference_cents'] = null;
    }
    if (this.expectedClosingCents != null) {
      json[r'expected_closing_cents'] = this.expectedClosingCents;
    } else {
      json[r'expected_closing_cents'] = null;
    }
      json[r'id'] = this.id;
      json[r'notes'] = this.notes;
      json[r'opened_at'] = this.openedAt.toUtc().toIso8601String();
    if (this.openedBy != null) {
      json[r'opened_by'] = this.openedBy;
    } else {
      json[r'opened_by'] = null;
    }
      json[r'opened_by_name'] = this.openedByName;
      json[r'opening_float_cents'] = this.openingFloatCents;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'status'] = this.status;
      json[r'summary'] = this.summary;
    return json;
  }

  /// Returns a new [ShiftDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShiftDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closed_at'), 'Required key "ShiftDTO[closed_at]" is missing from JSON.');
        assert(json.containsKey(r'closed_by'), 'Required key "ShiftDTO[closed_by]" is missing from JSON.');
        assert(json.containsKey(r'closed_by_name'), 'Required key "ShiftDTO[closed_by_name]" is missing from JSON.');
        assert(json[r'closed_by_name'] != null, 'Required key "ShiftDTO[closed_by_name]" has a null value in JSON.');
        assert(json.containsKey(r'counted_closing_cents'), 'Required key "ShiftDTO[counted_closing_cents]" is missing from JSON.');
        assert(json.containsKey(r'difference_cents'), 'Required key "ShiftDTO[difference_cents]" is missing from JSON.');
        assert(json.containsKey(r'expected_closing_cents'), 'Required key "ShiftDTO[expected_closing_cents]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "ShiftDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ShiftDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "ShiftDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "ShiftDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'opened_at'), 'Required key "ShiftDTO[opened_at]" is missing from JSON.');
        assert(json[r'opened_at'] != null, 'Required key "ShiftDTO[opened_at]" has a null value in JSON.');
        assert(json.containsKey(r'opened_by'), 'Required key "ShiftDTO[opened_by]" is missing from JSON.');
        assert(json.containsKey(r'opened_by_name'), 'Required key "ShiftDTO[opened_by_name]" is missing from JSON.');
        assert(json[r'opened_by_name'] != null, 'Required key "ShiftDTO[opened_by_name]" has a null value in JSON.');
        assert(json.containsKey(r'opening_float_cents'), 'Required key "ShiftDTO[opening_float_cents]" is missing from JSON.');
        assert(json[r'opening_float_cents'] != null, 'Required key "ShiftDTO[opening_float_cents]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "ShiftDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "ShiftDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "ShiftDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "ShiftDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'summary'), 'Required key "ShiftDTO[summary]" is missing from JSON.');
        assert(json[r'summary'] != null, 'Required key "ShiftDTO[summary]" has a null value in JSON.');
        return true;
      }());

      return ShiftDTO(
        closedAt: mapDateTime(json, r'closed_at', r''),
        closedBy: mapValueOfType<String>(json, r'closed_by'),
        closedByName: mapValueOfType<String>(json, r'closed_by_name')!,
        countedClosingCents: mapValueOfType<int>(json, r'counted_closing_cents'),
        differenceCents: mapValueOfType<int>(json, r'difference_cents'),
        expectedClosingCents: mapValueOfType<int>(json, r'expected_closing_cents'),
        id: mapValueOfType<String>(json, r'id')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        openedAt: mapDateTime(json, r'opened_at', r'')!,
        openedBy: mapValueOfType<String>(json, r'opened_by'),
        openedByName: mapValueOfType<String>(json, r'opened_by_name')!,
        openingFloatCents: mapValueOfType<int>(json, r'opening_float_cents')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        status: mapValueOfType<String>(json, r'status')!,
        summary: ShiftSummaryDTO.fromJson(json[r'summary'])!,
      );
    }
    return null;
  }

  static List<ShiftDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShiftDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShiftDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShiftDTO> mapFromJson(dynamic json) {
    final map = <String, ShiftDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShiftDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShiftDTO-objects as value to a dart map
  static Map<String, List<ShiftDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShiftDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShiftDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closed_at',
    'closed_by',
    'closed_by_name',
    'counted_closing_cents',
    'difference_cents',
    'expected_closing_cents',
    'id',
    'notes',
    'opened_at',
    'opened_by',
    'opened_by_name',
    'opening_float_cents',
    'restaurant_id',
    'status',
    'summary',
  };
}

