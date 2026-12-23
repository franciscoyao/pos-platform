//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StaffAssignmentInput {
  /// Returns a new [StaffAssignmentInput] instance.
  StaffAssignmentInput({
    required this.restaurantId,
    required this.role,
  });

  String restaurantId;

  String role;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffAssignmentInput &&
    other.restaurantId == restaurantId &&
    other.role == role;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (restaurantId.hashCode) +
    (role.hashCode);

  @override
  String toString() => 'StaffAssignmentInput[restaurantId=$restaurantId, role=$role]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'restaurant_id'] = this.restaurantId;
      json[r'role'] = this.role;
    return json;
  }

  /// Returns a new [StaffAssignmentInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffAssignmentInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'restaurant_id'), 'Required key "StaffAssignmentInput[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "StaffAssignmentInput[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'role'), 'Required key "StaffAssignmentInput[role]" is missing from JSON.');
        assert(json[r'role'] != null, 'Required key "StaffAssignmentInput[role]" has a null value in JSON.');
        return true;
      }());

      return StaffAssignmentInput(
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        role: mapValueOfType<String>(json, r'role')!,
      );
    }
    return null;
  }

  static List<StaffAssignmentInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffAssignmentInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffAssignmentInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffAssignmentInput> mapFromJson(dynamic json) {
    final map = <String, StaffAssignmentInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffAssignmentInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffAssignmentInput-objects as value to a dart map
  static Map<String, List<StaffAssignmentInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffAssignmentInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffAssignmentInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'restaurant_id',
    'role',
  };
}

