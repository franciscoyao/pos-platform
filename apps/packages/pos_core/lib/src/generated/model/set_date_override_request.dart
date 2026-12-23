//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetDateOverrideRequest {
  /// Returns a new [SetDateOverrideRequest] instance.
  SetDateOverrideRequest({
    required this.closed,
    required this.date,
    this.periods = const [],
    required this.reason,
    this.service,
  });

  bool closed;

  String date;

  List<TimePeriodInput>? periods;

  String reason;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? service;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetDateOverrideRequest &&
    other.closed == closed &&
    other.date == date &&
    _deepEquality.equals(other.periods, periods) &&
    other.reason == reason &&
    other.service == service;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closed.hashCode) +
    (date.hashCode) +
    (periods == null ? 0 : periods!.hashCode) +
    (reason.hashCode) +
    (service == null ? 0 : service!.hashCode);

  @override
  String toString() => 'SetDateOverrideRequest[closed=$closed, date=$date, periods=$periods, reason=$reason, service=$service]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'closed'] = this.closed;
      json[r'date'] = this.date;
    if (this.periods != null) {
      json[r'periods'] = this.periods;
    } else {
      json[r'periods'] = null;
    }
      json[r'reason'] = this.reason;
    if (this.service != null) {
      json[r'service'] = this.service;
    } else {
      json[r'service'] = null;
    }
    return json;
  }

  /// Returns a new [SetDateOverrideRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetDateOverrideRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closed'), 'Required key "SetDateOverrideRequest[closed]" is missing from JSON.');
        assert(json[r'closed'] != null, 'Required key "SetDateOverrideRequest[closed]" has a null value in JSON.');
        assert(json.containsKey(r'date'), 'Required key "SetDateOverrideRequest[date]" is missing from JSON.');
        assert(json[r'date'] != null, 'Required key "SetDateOverrideRequest[date]" has a null value in JSON.');
        assert(json.containsKey(r'periods'), 'Required key "SetDateOverrideRequest[periods]" is missing from JSON.');
        assert(json.containsKey(r'reason'), 'Required key "SetDateOverrideRequest[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "SetDateOverrideRequest[reason]" has a null value in JSON.');
        return true;
      }());

      return SetDateOverrideRequest(
        closed: mapValueOfType<bool>(json, r'closed')!,
        date: mapValueOfType<String>(json, r'date')!,
        periods: TimePeriodInput.listFromJson(json[r'periods']),
        reason: mapValueOfType<String>(json, r'reason')!,
        service: mapValueOfType<String>(json, r'service'),
      );
    }
    return null;
  }

  static List<SetDateOverrideRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetDateOverrideRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetDateOverrideRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetDateOverrideRequest> mapFromJson(dynamic json) {
    final map = <String, SetDateOverrideRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetDateOverrideRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetDateOverrideRequest-objects as value to a dart map
  static Map<String, List<SetDateOverrideRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetDateOverrideRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetDateOverrideRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closed',
    'date',
    'periods',
    'reason',
  };
}

