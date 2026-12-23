//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetupOpeningHour {
  /// Returns a new [SetupOpeningHour] instance.
  SetupOpeningHour({
    required this.closed,
    required this.closesAt,
    required this.dayOfWeek,
    required this.opensAt,
    required this.service,
  });

  bool closed;

  String closesAt;

  int dayOfWeek;

  String opensAt;

  String service;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetupOpeningHour &&
    other.closed == closed &&
    other.closesAt == closesAt &&
    other.dayOfWeek == dayOfWeek &&
    other.opensAt == opensAt &&
    other.service == service;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closed.hashCode) +
    (closesAt.hashCode) +
    (dayOfWeek.hashCode) +
    (opensAt.hashCode) +
    (service.hashCode);

  @override
  String toString() => 'SetupOpeningHour[closed=$closed, closesAt=$closesAt, dayOfWeek=$dayOfWeek, opensAt=$opensAt, service=$service]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'closed'] = this.closed;
      json[r'closes_at'] = this.closesAt;
      json[r'day_of_week'] = this.dayOfWeek;
      json[r'opens_at'] = this.opensAt;
      json[r'service'] = this.service;
    return json;
  }

  /// Returns a new [SetupOpeningHour] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetupOpeningHour? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closed'), 'Required key "SetupOpeningHour[closed]" is missing from JSON.');
        assert(json[r'closed'] != null, 'Required key "SetupOpeningHour[closed]" has a null value in JSON.');
        assert(json.containsKey(r'closes_at'), 'Required key "SetupOpeningHour[closes_at]" is missing from JSON.');
        assert(json[r'closes_at'] != null, 'Required key "SetupOpeningHour[closes_at]" has a null value in JSON.');
        assert(json.containsKey(r'day_of_week'), 'Required key "SetupOpeningHour[day_of_week]" is missing from JSON.');
        assert(json[r'day_of_week'] != null, 'Required key "SetupOpeningHour[day_of_week]" has a null value in JSON.');
        assert(json.containsKey(r'opens_at'), 'Required key "SetupOpeningHour[opens_at]" is missing from JSON.');
        assert(json[r'opens_at'] != null, 'Required key "SetupOpeningHour[opens_at]" has a null value in JSON.');
        assert(json.containsKey(r'service'), 'Required key "SetupOpeningHour[service]" is missing from JSON.');
        assert(json[r'service'] != null, 'Required key "SetupOpeningHour[service]" has a null value in JSON.');
        return true;
      }());

      return SetupOpeningHour(
        closed: mapValueOfType<bool>(json, r'closed')!,
        closesAt: mapValueOfType<String>(json, r'closes_at')!,
        dayOfWeek: mapValueOfType<int>(json, r'day_of_week')!,
        opensAt: mapValueOfType<String>(json, r'opens_at')!,
        service: mapValueOfType<String>(json, r'service')!,
      );
    }
    return null;
  }

  static List<SetupOpeningHour> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetupOpeningHour>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetupOpeningHour.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetupOpeningHour> mapFromJson(dynamic json) {
    final map = <String, SetupOpeningHour>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetupOpeningHour.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetupOpeningHour-objects as value to a dart map
  static Map<String, List<SetupOpeningHour>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetupOpeningHour>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetupOpeningHour.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closed',
    'closes_at',
    'day_of_week',
    'opens_at',
    'service',
  };
}

