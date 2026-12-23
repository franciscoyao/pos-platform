//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RestaurantDetailDTO {
  /// Returns a new [RestaurantDetailDTO] instance.
  RestaurantDetailDTO({
    this.closures = const [],
    this.dateOverrides = const [],
    this.openingHours = const [],
    this.openingPeriods = const [],
  });

  List<ClosureDTO>? closures;

  List<DateOverrideDTO>? dateOverrides;

  List<OpeningHourDTO>? openingHours;

  List<OpeningPeriodDTO>? openingPeriods;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RestaurantDetailDTO &&
    _deepEquality.equals(other.closures, closures) &&
    _deepEquality.equals(other.dateOverrides, dateOverrides) &&
    _deepEquality.equals(other.openingHours, openingHours) &&
    _deepEquality.equals(other.openingPeriods, openingPeriods);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closures == null ? 0 : closures!.hashCode) +
    (dateOverrides == null ? 0 : dateOverrides!.hashCode) +
    (openingHours == null ? 0 : openingHours!.hashCode) +
    (openingPeriods == null ? 0 : openingPeriods!.hashCode);

  @override
  String toString() => 'RestaurantDetailDTO[closures=$closures, dateOverrides=$dateOverrides, openingHours=$openingHours, openingPeriods=$openingPeriods]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.closures != null) {
      json[r'closures'] = this.closures;
    } else {
      json[r'closures'] = null;
    }
    if (this.dateOverrides != null) {
      json[r'date_overrides'] = this.dateOverrides;
    } else {
      json[r'date_overrides'] = null;
    }
    if (this.openingHours != null) {
      json[r'opening_hours'] = this.openingHours;
    } else {
      json[r'opening_hours'] = null;
    }
    if (this.openingPeriods != null) {
      json[r'opening_periods'] = this.openingPeriods;
    } else {
      json[r'opening_periods'] = null;
    }
    return json;
  }

  /// Returns a new [RestaurantDetailDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RestaurantDetailDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closures'), 'Required key "RestaurantDetailDTO[closures]" is missing from JSON.');
        assert(json.containsKey(r'date_overrides'), 'Required key "RestaurantDetailDTO[date_overrides]" is missing from JSON.');
        assert(json.containsKey(r'opening_hours'), 'Required key "RestaurantDetailDTO[opening_hours]" is missing from JSON.');
        assert(json.containsKey(r'opening_periods'), 'Required key "RestaurantDetailDTO[opening_periods]" is missing from JSON.');
        return true;
      }());

      return RestaurantDetailDTO(
        closures: ClosureDTO.listFromJson(json[r'closures']),
        dateOverrides: DateOverrideDTO.listFromJson(json[r'date_overrides']),
        openingHours: OpeningHourDTO.listFromJson(json[r'opening_hours']),
        openingPeriods: OpeningPeriodDTO.listFromJson(json[r'opening_periods']),
      );
    }
    return null;
  }

  static List<RestaurantDetailDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RestaurantDetailDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RestaurantDetailDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RestaurantDetailDTO> mapFromJson(dynamic json) {
    final map = <String, RestaurantDetailDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RestaurantDetailDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RestaurantDetailDTO-objects as value to a dart map
  static Map<String, List<RestaurantDetailDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RestaurantDetailDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RestaurantDetailDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closures',
    'date_overrides',
    'opening_hours',
    'opening_periods',
  };
}

