//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StocktakeDTO {
  /// Returns a new [StocktakeDTO] instance.
  StocktakeDTO({
    required this.appliedAt,
    required this.countedAt,
    required this.createdAt,
    required this.id,
    this.items = const [],
    required this.location,
    required this.notes,
    required this.restaurantId,
    required this.status,
  });

  DateTime? appliedAt;

  DateTime countedAt;

  DateTime createdAt;

  String id;

  List<StocktakeItemDTO>? items;

  String location;

  String notes;

  String restaurantId;

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StocktakeDTO &&
    other.appliedAt == appliedAt &&
    other.countedAt == countedAt &&
    other.createdAt == createdAt &&
    other.id == id &&
    _deepEquality.equals(other.items, items) &&
    other.location == location &&
    other.notes == notes &&
    other.restaurantId == restaurantId &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (appliedAt == null ? 0 : appliedAt!.hashCode) +
    (countedAt.hashCode) +
    (createdAt.hashCode) +
    (id.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (location.hashCode) +
    (notes.hashCode) +
    (restaurantId.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'StocktakeDTO[appliedAt=$appliedAt, countedAt=$countedAt, createdAt=$createdAt, id=$id, items=$items, location=$location, notes=$notes, restaurantId=$restaurantId, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.appliedAt != null) {
      json[r'applied_at'] = this.appliedAt!.toUtc().toIso8601String();
    } else {
      json[r'applied_at'] = null;
    }
      json[r'counted_at'] = this.countedAt.toUtc().toIso8601String();
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'location'] = this.location;
      json[r'notes'] = this.notes;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [StocktakeDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StocktakeDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'applied_at'), 'Required key "StocktakeDTO[applied_at]" is missing from JSON.');
        assert(json.containsKey(r'counted_at'), 'Required key "StocktakeDTO[counted_at]" is missing from JSON.');
        assert(json[r'counted_at'] != null, 'Required key "StocktakeDTO[counted_at]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "StocktakeDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "StocktakeDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "StocktakeDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "StocktakeDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "StocktakeDTO[items]" is missing from JSON.');
        assert(json.containsKey(r'location'), 'Required key "StocktakeDTO[location]" is missing from JSON.');
        assert(json[r'location'] != null, 'Required key "StocktakeDTO[location]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "StocktakeDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "StocktakeDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "StocktakeDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "StocktakeDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "StocktakeDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "StocktakeDTO[status]" has a null value in JSON.');
        return true;
      }());

      return StocktakeDTO(
        appliedAt: mapDateTime(json, r'applied_at', r''),
        countedAt: mapDateTime(json, r'counted_at', r'')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        items: StocktakeItemDTO.listFromJson(json[r'items']),
        location: mapValueOfType<String>(json, r'location')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<StocktakeDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StocktakeDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StocktakeDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StocktakeDTO> mapFromJson(dynamic json) {
    final map = <String, StocktakeDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StocktakeDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StocktakeDTO-objects as value to a dart map
  static Map<String, List<StocktakeDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StocktakeDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StocktakeDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'applied_at',
    'counted_at',
    'created_at',
    'id',
    'items',
    'location',
    'notes',
    'restaurant_id',
    'status',
  };
}

