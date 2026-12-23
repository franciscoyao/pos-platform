//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StaffDTO {
  /// Returns a new [StaffDTO] instance.
  StaffDTO({
    required this.active,
    this.assignments = const [],
    required this.createdAt,
    required this.email,
    required this.id,
    required this.isOwner,
    required this.name,
  });

  bool active;

  List<StaffAssignmentDTO>? assignments;

  DateTime createdAt;

  String email;

  String id;

  bool isOwner;

  String name;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffDTO &&
    other.active == active &&
    _deepEquality.equals(other.assignments, assignments) &&
    other.createdAt == createdAt &&
    other.email == email &&
    other.id == id &&
    other.isOwner == isOwner &&
    other.name == name;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (assignments == null ? 0 : assignments!.hashCode) +
    (createdAt.hashCode) +
    (email.hashCode) +
    (id.hashCode) +
    (isOwner.hashCode) +
    (name.hashCode);

  @override
  String toString() => 'StaffDTO[active=$active, assignments=$assignments, createdAt=$createdAt, email=$email, id=$id, isOwner=$isOwner, name=$name]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
    if (this.assignments != null) {
      json[r'assignments'] = this.assignments;
    } else {
      json[r'assignments'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'email'] = this.email;
      json[r'id'] = this.id;
      json[r'is_owner'] = this.isOwner;
      json[r'name'] = this.name;
    return json;
  }

  /// Returns a new [StaffDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "StaffDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "StaffDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'assignments'), 'Required key "StaffDTO[assignments]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "StaffDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "StaffDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "StaffDTO[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "StaffDTO[email]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "StaffDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "StaffDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'is_owner'), 'Required key "StaffDTO[is_owner]" is missing from JSON.');
        assert(json[r'is_owner'] != null, 'Required key "StaffDTO[is_owner]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "StaffDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "StaffDTO[name]" has a null value in JSON.');
        return true;
      }());

      return StaffDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        assignments: StaffAssignmentDTO.listFromJson(json[r'assignments']),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        email: mapValueOfType<String>(json, r'email')!,
        id: mapValueOfType<String>(json, r'id')!,
        isOwner: mapValueOfType<bool>(json, r'is_owner')!,
        name: mapValueOfType<String>(json, r'name')!,
      );
    }
    return null;
  }

  static List<StaffDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffDTO> mapFromJson(dynamic json) {
    final map = <String, StaffDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffDTO-objects as value to a dart map
  static Map<String, List<StaffDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'assignments',
    'created_at',
    'email',
    'id',
    'is_owner',
    'name',
  };
}

