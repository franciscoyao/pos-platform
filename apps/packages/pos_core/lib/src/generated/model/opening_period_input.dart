//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class OpeningPeriodInput {
  /// Returns a new [OpeningPeriodInput] instance.
  OpeningPeriodInput({
    required this.closesAt,
    required this.dayOfWeek,
    required this.opensAt,
  });

  String closesAt;

  int dayOfWeek;

  String opensAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OpeningPeriodInput &&
    other.closesAt == closesAt &&
    other.dayOfWeek == dayOfWeek &&
    other.opensAt == opensAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closesAt.hashCode) +
    (dayOfWeek.hashCode) +
    (opensAt.hashCode);

  @override
  String toString() => 'OpeningPeriodInput[closesAt=$closesAt, dayOfWeek=$dayOfWeek, opensAt=$opensAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'closes_at'] = this.closesAt;
      json[r'day_of_week'] = this.dayOfWeek;
      json[r'opens_at'] = this.opensAt;
    return json;
  }

  /// Returns a new [OpeningPeriodInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OpeningPeriodInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closes_at'), 'Required key "OpeningPeriodInput[closes_at]" is missing from JSON.');
        assert(json[r'closes_at'] != null, 'Required key "OpeningPeriodInput[closes_at]" has a null value in JSON.');
        assert(json.containsKey(r'day_of_week'), 'Required key "OpeningPeriodInput[day_of_week]" is missing from JSON.');
        assert(json[r'day_of_week'] != null, 'Required key "OpeningPeriodInput[day_of_week]" has a null value in JSON.');
        assert(json.containsKey(r'opens_at'), 'Required key "OpeningPeriodInput[opens_at]" is missing from JSON.');
        assert(json[r'opens_at'] != null, 'Required key "OpeningPeriodInput[opens_at]" has a null value in JSON.');
        return true;
      }());

      return OpeningPeriodInput(
        closesAt: mapValueOfType<String>(json, r'closes_at')!,
        dayOfWeek: mapValueOfType<int>(json, r'day_of_week')!,
        opensAt: mapValueOfType<String>(json, r'opens_at')!,
      );
    }
    return null;
  }

  static List<OpeningPeriodInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OpeningPeriodInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OpeningPeriodInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OpeningPeriodInput> mapFromJson(dynamic json) {
    final map = <String, OpeningPeriodInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OpeningPeriodInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OpeningPeriodInput-objects as value to a dart map
  static Map<String, List<OpeningPeriodInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OpeningPeriodInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OpeningPeriodInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closes_at',
    'day_of_week',
    'opens_at',
  };
}

