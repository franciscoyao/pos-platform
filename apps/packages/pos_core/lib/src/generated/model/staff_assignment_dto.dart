//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StaffAssignmentDTO {
  /// Returns a new [StaffAssignmentDTO] instance.
  StaffAssignmentDTO({
    required this.restaurantId,
    required this.restaurantName,
    required this.role,
  });

  String restaurantId;

  String restaurantName;

  String role;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffAssignmentDTO &&
    other.restaurantId == restaurantId &&
    other.restaurantName == restaurantName &&
    other.role == role;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (restaurantId.hashCode) +
    (restaurantName.hashCode) +
    (role.hashCode);

  @override
  String toString() => 'StaffAssignmentDTO[restaurantId=$restaurantId, restaurantName=$restaurantName, role=$role]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'restaurant_id'] = this.restaurantId;
      json[r'restaurant_name'] = this.restaurantName;
      json[r'role'] = this.role;
    return json;
  }

  /// Returns a new [StaffAssignmentDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffAssignmentDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'restaurant_id'), 'Required key "StaffAssignmentDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "StaffAssignmentDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "StaffAssignmentDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "StaffAssignmentDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'role'), 'Required key "StaffAssignmentDTO[role]" is missing from JSON.');
        assert(json[r'role'] != null, 'Required key "StaffAssignmentDTO[role]" has a null value in JSON.');
        return true;
      }());

      return StaffAssignmentDTO(
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        role: mapValueOfType<String>(json, r'role')!,
      );
    }
    return null;
  }

  static List<StaffAssignmentDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffAssignmentDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffAssignmentDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffAssignmentDTO> mapFromJson(dynamic json) {
    final map = <String, StaffAssignmentDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffAssignmentDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffAssignmentDTO-objects as value to a dart map
  static Map<String, List<StaffAssignmentDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffAssignmentDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffAssignmentDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'restaurant_id',
    'restaurant_name',
    'role',
  };
}

