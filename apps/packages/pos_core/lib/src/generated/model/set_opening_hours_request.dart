//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetOpeningHoursRequest {
  /// Returns a new [SetOpeningHoursRequest] instance.
  SetOpeningHoursRequest({
    this.hours = const [],
  });

  List<SetupOpeningHour>? hours;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetOpeningHoursRequest &&
    _deepEquality.equals(other.hours, hours);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (hours == null ? 0 : hours!.hashCode);

  @override
  String toString() => 'SetOpeningHoursRequest[hours=$hours]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.hours != null) {
      json[r'hours'] = this.hours;
    } else {
      json[r'hours'] = null;
    }
    return json;
  }

  /// Returns a new [SetOpeningHoursRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetOpeningHoursRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'hours'), 'Required key "SetOpeningHoursRequest[hours]" is missing from JSON.');
        return true;
      }());

      return SetOpeningHoursRequest(
        hours: SetupOpeningHour.listFromJson(json[r'hours']),
      );
    }
    return null;
  }

  static List<SetOpeningHoursRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetOpeningHoursRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetOpeningHoursRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetOpeningHoursRequest> mapFromJson(dynamic json) {
    final map = <String, SetOpeningHoursRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetOpeningHoursRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetOpeningHoursRequest-objects as value to a dart map
  static Map<String, List<SetOpeningHoursRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetOpeningHoursRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetOpeningHoursRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'hours',
  };
}

