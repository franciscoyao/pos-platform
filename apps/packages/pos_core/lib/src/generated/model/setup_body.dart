//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetupBody {
  /// Returns a new [SetupBody] instance.
  SetupBody({
    required this.organizationName,
    required this.ownerEmail,
    required this.ownerName,
    required this.ownerPin,
    required this.restaurant,
  });

  String organizationName;

  String ownerEmail;

  String ownerName;

  String ownerPin;

  SetupRestaurantBody restaurant;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetupBody &&
    other.organizationName == organizationName &&
    other.ownerEmail == ownerEmail &&
    other.ownerName == ownerName &&
    other.ownerPin == ownerPin &&
    other.restaurant == restaurant;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (organizationName.hashCode) +
    (ownerEmail.hashCode) +
    (ownerName.hashCode) +
    (ownerPin.hashCode) +
    (restaurant.hashCode);

  @override
  String toString() => 'SetupBody[organizationName=$organizationName, ownerEmail=$ownerEmail, ownerName=$ownerName, ownerPin=$ownerPin, restaurant=$restaurant]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'organization_name'] = this.organizationName;
      json[r'owner_email'] = this.ownerEmail;
      json[r'owner_name'] = this.ownerName;
      json[r'owner_pin'] = this.ownerPin;
      json[r'restaurant'] = this.restaurant;
    return json;
  }

  /// Returns a new [SetupBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetupBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'organization_name'), 'Required key "SetupBody[organization_name]" is missing from JSON.');
        assert(json[r'organization_name'] != null, 'Required key "SetupBody[organization_name]" has a null value in JSON.');
        assert(json.containsKey(r'owner_email'), 'Required key "SetupBody[owner_email]" is missing from JSON.');
        assert(json[r'owner_email'] != null, 'Required key "SetupBody[owner_email]" has a null value in JSON.');
        assert(json.containsKey(r'owner_name'), 'Required key "SetupBody[owner_name]" is missing from JSON.');
        assert(json[r'owner_name'] != null, 'Required key "SetupBody[owner_name]" has a null value in JSON.');
        assert(json.containsKey(r'owner_pin'), 'Required key "SetupBody[owner_pin]" is missing from JSON.');
        assert(json[r'owner_pin'] != null, 'Required key "SetupBody[owner_pin]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant'), 'Required key "SetupBody[restaurant]" is missing from JSON.');
        assert(json[r'restaurant'] != null, 'Required key "SetupBody[restaurant]" has a null value in JSON.');
        return true;
      }());

      return SetupBody(
        organizationName: mapValueOfType<String>(json, r'organization_name')!,
        ownerEmail: mapValueOfType<String>(json, r'owner_email')!,
        ownerName: mapValueOfType<String>(json, r'owner_name')!,
        ownerPin: mapValueOfType<String>(json, r'owner_pin')!,
        restaurant: SetupRestaurantBody.fromJson(json[r'restaurant'])!,
      );
    }
    return null;
  }

  static List<SetupBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetupBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetupBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetupBody> mapFromJson(dynamic json) {
    final map = <String, SetupBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetupBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetupBody-objects as value to a dart map
  static Map<String, List<SetupBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetupBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetupBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'organization_name',
    'owner_email',
    'owner_name',
    'owner_pin',
    'restaurant',
  };
}

