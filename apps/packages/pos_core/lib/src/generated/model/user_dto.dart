//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class UserDTO {
  /// Returns a new [UserDTO] instance.
  UserDTO({
    required this.active,
    required this.email,
    required this.id,
    required this.isOwner,
    this.memberships = const [],
    required this.name,
    required this.organizationId,
  });

  bool active;

  String email;

  String id;

  bool isOwner;

  List<MembershipDTO>? memberships;

  String name;

  String organizationId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UserDTO &&
    other.active == active &&
    other.email == email &&
    other.id == id &&
    other.isOwner == isOwner &&
    _deepEquality.equals(other.memberships, memberships) &&
    other.name == name &&
    other.organizationId == organizationId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (email.hashCode) +
    (id.hashCode) +
    (isOwner.hashCode) +
    (memberships == null ? 0 : memberships!.hashCode) +
    (name.hashCode) +
    (organizationId.hashCode);

  @override
  String toString() => 'UserDTO[active=$active, email=$email, id=$id, isOwner=$isOwner, memberships=$memberships, name=$name, organizationId=$organizationId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
      json[r'email'] = this.email;
      json[r'id'] = this.id;
      json[r'is_owner'] = this.isOwner;
    if (this.memberships != null) {
      json[r'memberships'] = this.memberships;
    } else {
      json[r'memberships'] = null;
    }
      json[r'name'] = this.name;
      json[r'organization_id'] = this.organizationId;
    return json;
  }

  /// Returns a new [UserDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UserDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "UserDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "UserDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "UserDTO[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "UserDTO[email]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "UserDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "UserDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'is_owner'), 'Required key "UserDTO[is_owner]" is missing from JSON.');
        assert(json[r'is_owner'] != null, 'Required key "UserDTO[is_owner]" has a null value in JSON.');
        assert(json.containsKey(r'memberships'), 'Required key "UserDTO[memberships]" is missing from JSON.');
        assert(json.containsKey(r'name'), 'Required key "UserDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "UserDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'organization_id'), 'Required key "UserDTO[organization_id]" is missing from JSON.');
        assert(json[r'organization_id'] != null, 'Required key "UserDTO[organization_id]" has a null value in JSON.');
        return true;
      }());

      return UserDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        email: mapValueOfType<String>(json, r'email')!,
        id: mapValueOfType<String>(json, r'id')!,
        isOwner: mapValueOfType<bool>(json, r'is_owner')!,
        memberships: MembershipDTO.listFromJson(json[r'memberships']),
        name: mapValueOfType<String>(json, r'name')!,
        organizationId: mapValueOfType<String>(json, r'organization_id')!,
      );
    }
    return null;
  }

  static List<UserDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UserDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UserDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UserDTO> mapFromJson(dynamic json) {
    final map = <String, UserDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UserDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UserDTO-objects as value to a dart map
  static Map<String, List<UserDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UserDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UserDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'email',
    'id',
    'is_owner',
    'memberships',
    'name',
    'organization_id',
  };
}

