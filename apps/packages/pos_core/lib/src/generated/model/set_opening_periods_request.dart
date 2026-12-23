//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetOpeningPeriodsRequest {
  /// Returns a new [SetOpeningPeriodsRequest] instance.
  SetOpeningPeriodsRequest({
    this.periods = const [],
    this.service,
  });

  List<OpeningPeriodInput>? periods;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? service;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetOpeningPeriodsRequest &&
    _deepEquality.equals(other.periods, periods) &&
    other.service == service;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (periods == null ? 0 : periods!.hashCode) +
    (service == null ? 0 : service!.hashCode);

  @override
  String toString() => 'SetOpeningPeriodsRequest[periods=$periods, service=$service]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.periods != null) {
      json[r'periods'] = this.periods;
    } else {
      json[r'periods'] = null;
    }
    if (this.service != null) {
      json[r'service'] = this.service;
    } else {
      json[r'service'] = null;
    }
    return json;
  }

  /// Returns a new [SetOpeningPeriodsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetOpeningPeriodsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'periods'), 'Required key "SetOpeningPeriodsRequest[periods]" is missing from JSON.');
        return true;
      }());

      return SetOpeningPeriodsRequest(
        periods: OpeningPeriodInput.listFromJson(json[r'periods']),
        service: mapValueOfType<String>(json, r'service'),
      );
    }
    return null;
  }

  static List<SetOpeningPeriodsRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetOpeningPeriodsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetOpeningPeriodsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetOpeningPeriodsRequest> mapFromJson(dynamic json) {
    final map = <String, SetOpeningPeriodsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetOpeningPeriodsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetOpeningPeriodsRequest-objects as value to a dart map
  static Map<String, List<SetOpeningPeriodsRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetOpeningPeriodsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetOpeningPeriodsRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'periods',
  };
}

