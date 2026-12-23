//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicQRContextDTO {
  /// Returns a new [PublicQRContextDTO] instance.
  PublicQRContextDTO({
    required this.requiresStaffOpen,
    required this.restaurant,
    required this.session,
    required this.table,
  });

  bool requiresStaffOpen;

  PublicRestaurantDTO restaurant;

  PublicQRSessionDTO session;

  PublicQRTableDTO table;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicQRContextDTO &&
    other.requiresStaffOpen == requiresStaffOpen &&
    other.restaurant == restaurant &&
    other.session == session &&
    other.table == table;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (requiresStaffOpen.hashCode) +
    (restaurant.hashCode) +
    (session.hashCode) +
    (table.hashCode);

  @override
  String toString() => 'PublicQRContextDTO[requiresStaffOpen=$requiresStaffOpen, restaurant=$restaurant, session=$session, table=$table]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'requires_staff_open'] = this.requiresStaffOpen;
      json[r'restaurant'] = this.restaurant;
      json[r'session'] = this.session;
      json[r'table'] = this.table;
    return json;
  }

  /// Returns a new [PublicQRContextDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicQRContextDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'requires_staff_open'), 'Required key "PublicQRContextDTO[requires_staff_open]" is missing from JSON.');
        assert(json[r'requires_staff_open'] != null, 'Required key "PublicQRContextDTO[requires_staff_open]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant'), 'Required key "PublicQRContextDTO[restaurant]" is missing from JSON.');
        assert(json[r'restaurant'] != null, 'Required key "PublicQRContextDTO[restaurant]" has a null value in JSON.');
        assert(json.containsKey(r'session'), 'Required key "PublicQRContextDTO[session]" is missing from JSON.');
        assert(json[r'session'] != null, 'Required key "PublicQRContextDTO[session]" has a null value in JSON.');
        assert(json.containsKey(r'table'), 'Required key "PublicQRContextDTO[table]" is missing from JSON.');
        assert(json[r'table'] != null, 'Required key "PublicQRContextDTO[table]" has a null value in JSON.');
        return true;
      }());

      return PublicQRContextDTO(
        requiresStaffOpen: mapValueOfType<bool>(json, r'requires_staff_open')!,
        restaurant: PublicRestaurantDTO.fromJson(json[r'restaurant'])!,
        session: PublicQRSessionDTO.fromJson(json[r'session'])!,
        table: PublicQRTableDTO.fromJson(json[r'table'])!,
      );
    }
    return null;
  }

  static List<PublicQRContextDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicQRContextDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicQRContextDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicQRContextDTO> mapFromJson(dynamic json) {
    final map = <String, PublicQRContextDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicQRContextDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicQRContextDTO-objects as value to a dart map
  static Map<String, List<PublicQRContextDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicQRContextDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicQRContextDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'requires_staff_open',
    'restaurant',
    'session',
    'table',
  };
}

