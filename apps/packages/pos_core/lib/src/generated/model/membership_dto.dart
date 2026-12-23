//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class MembershipDTO {
  /// Returns a new [MembershipDTO] instance.
  MembershipDTO({
    required this.archived,
    required this.restaurantId,
    required this.restaurantName,
    required this.role,
  });

  bool archived;

  String restaurantId;

  String restaurantName;

  String role;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MembershipDTO &&
    other.archived == archived &&
    other.restaurantId == restaurantId &&
    other.restaurantName == restaurantName &&
    other.role == role;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (archived.hashCode) +
    (restaurantId.hashCode) +
    (restaurantName.hashCode) +
    (role.hashCode);

  @override
  String toString() => 'MembershipDTO[archived=$archived, restaurantId=$restaurantId, restaurantName=$restaurantName, role=$role]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'archived'] = this.archived;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'restaurant_name'] = this.restaurantName;
      json[r'role'] = this.role;
    return json;
  }

  /// Returns a new [MembershipDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MembershipDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'archived'), 'Required key "MembershipDTO[archived]" is missing from JSON.');
        assert(json[r'archived'] != null, 'Required key "MembershipDTO[archived]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "MembershipDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "MembershipDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "MembershipDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "MembershipDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'role'), 'Required key "MembershipDTO[role]" is missing from JSON.');
        assert(json[r'role'] != null, 'Required key "MembershipDTO[role]" has a null value in JSON.');
        return true;
      }());

      return MembershipDTO(
        archived: mapValueOfType<bool>(json, r'archived')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        role: mapValueOfType<String>(json, r'role')!,
      );
    }
    return null;
  }

  static List<MembershipDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MembershipDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MembershipDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MembershipDTO> mapFromJson(dynamic json) {
    final map = <String, MembershipDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MembershipDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MembershipDTO-objects as value to a dart map
  static Map<String, List<MembershipDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MembershipDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MembershipDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'archived',
    'restaurant_id',
    'restaurant_name',
    'role',
  };
}

