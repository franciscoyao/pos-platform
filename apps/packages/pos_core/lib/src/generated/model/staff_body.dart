//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StaffBody {
  /// Returns a new [StaffBody] instance.
  StaffBody({
    required this.active,
    this.assignments = const [],
    required this.email,
    required this.name,
    required this.pin,
  });

  bool? active;

  List<StaffAssignmentInput>? assignments;

  String email;

  String name;

  String pin;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffBody &&
    other.active == active &&
    _deepEquality.equals(other.assignments, assignments) &&
    other.email == email &&
    other.name == name &&
    other.pin == pin;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active == null ? 0 : active!.hashCode) +
    (assignments == null ? 0 : assignments!.hashCode) +
    (email.hashCode) +
    (name.hashCode) +
    (pin.hashCode);

  @override
  String toString() => 'StaffBody[active=$active, assignments=$assignments, email=$email, name=$name, pin=$pin]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.active != null) {
      json[r'active'] = this.active;
    } else {
      json[r'active'] = null;
    }
    if (this.assignments != null) {
      json[r'assignments'] = this.assignments;
    } else {
      json[r'assignments'] = null;
    }
      json[r'email'] = this.email;
      json[r'name'] = this.name;
      json[r'pin'] = this.pin;
    return json;
  }

  /// Returns a new [StaffBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "StaffBody[active]" is missing from JSON.');
        assert(json.containsKey(r'assignments'), 'Required key "StaffBody[assignments]" is missing from JSON.');
        assert(json.containsKey(r'email'), 'Required key "StaffBody[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "StaffBody[email]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "StaffBody[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "StaffBody[name]" has a null value in JSON.');
        assert(json.containsKey(r'pin'), 'Required key "StaffBody[pin]" is missing from JSON.');
        assert(json[r'pin'] != null, 'Required key "StaffBody[pin]" has a null value in JSON.');
        return true;
      }());

      return StaffBody(
        active: mapValueOfType<bool>(json, r'active'),
        assignments: StaffAssignmentInput.listFromJson(json[r'assignments']),
        email: mapValueOfType<String>(json, r'email')!,
        name: mapValueOfType<String>(json, r'name')!,
        pin: mapValueOfType<String>(json, r'pin')!,
      );
    }
    return null;
  }

  static List<StaffBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffBody> mapFromJson(dynamic json) {
    final map = <String, StaffBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffBody-objects as value to a dart map
  static Map<String, List<StaffBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'assignments',
    'email',
    'name',
    'pin',
  };
}

