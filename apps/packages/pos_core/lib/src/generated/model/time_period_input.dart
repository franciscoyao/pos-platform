//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class TimePeriodInput {
  /// Returns a new [TimePeriodInput] instance.
  TimePeriodInput({
    required this.closesAt,
    required this.opensAt,
  });

  String closesAt;

  String opensAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TimePeriodInput &&
    other.closesAt == closesAt &&
    other.opensAt == opensAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closesAt.hashCode) +
    (opensAt.hashCode);

  @override
  String toString() => 'TimePeriodInput[closesAt=$closesAt, opensAt=$opensAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'closes_at'] = this.closesAt;
      json[r'opens_at'] = this.opensAt;
    return json;
  }

  /// Returns a new [TimePeriodInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TimePeriodInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closes_at'), 'Required key "TimePeriodInput[closes_at]" is missing from JSON.');
        assert(json[r'closes_at'] != null, 'Required key "TimePeriodInput[closes_at]" has a null value in JSON.');
        assert(json.containsKey(r'opens_at'), 'Required key "TimePeriodInput[opens_at]" is missing from JSON.');
        assert(json[r'opens_at'] != null, 'Required key "TimePeriodInput[opens_at]" has a null value in JSON.');
        return true;
      }());

      return TimePeriodInput(
        closesAt: mapValueOfType<String>(json, r'closes_at')!,
        opensAt: mapValueOfType<String>(json, r'opens_at')!,
      );
    }
    return null;
  }

  static List<TimePeriodInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TimePeriodInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TimePeriodInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TimePeriodInput> mapFromJson(dynamic json) {
    final map = <String, TimePeriodInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TimePeriodInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TimePeriodInput-objects as value to a dart map
  static Map<String, List<TimePeriodInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TimePeriodInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TimePeriodInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closes_at',
    'opens_at',
  };
}

