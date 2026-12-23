//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class FloorDTO {
  /// Returns a new [FloorDTO] instance.
  FloorDTO({
    required this.generatedAt,
    required this.restaurantId,
    this.zones = const [],
  });

  DateTime generatedAt;

  String restaurantId;

  List<FloorZoneDTO>? zones;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FloorDTO &&
    other.generatedAt == generatedAt &&
    other.restaurantId == restaurantId &&
    _deepEquality.equals(other.zones, zones);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (generatedAt.hashCode) +
    (restaurantId.hashCode) +
    (zones == null ? 0 : zones!.hashCode);

  @override
  String toString() => 'FloorDTO[generatedAt=$generatedAt, restaurantId=$restaurantId, zones=$zones]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'generated_at'] = this.generatedAt.toUtc().toIso8601String();
      json[r'restaurant_id'] = this.restaurantId;
    if (this.zones != null) {
      json[r'zones'] = this.zones;
    } else {
      json[r'zones'] = null;
    }
    return json;
  }

  /// Returns a new [FloorDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FloorDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'generated_at'), 'Required key "FloorDTO[generated_at]" is missing from JSON.');
        assert(json[r'generated_at'] != null, 'Required key "FloorDTO[generated_at]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "FloorDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "FloorDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'zones'), 'Required key "FloorDTO[zones]" is missing from JSON.');
        return true;
      }());

      return FloorDTO(
        generatedAt: mapDateTime(json, r'generated_at', r'')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        zones: FloorZoneDTO.listFromJson(json[r'zones']),
      );
    }
    return null;
  }

  static List<FloorDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FloorDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FloorDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FloorDTO> mapFromJson(dynamic json) {
    final map = <String, FloorDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FloorDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FloorDTO-objects as value to a dart map
  static Map<String, List<FloorDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FloorDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FloorDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'generated_at',
    'restaurant_id',
    'zones',
  };
}

