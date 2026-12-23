//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class MenuVersionDTO {
  /// Returns a new [MenuVersionDTO] instance.
  MenuVersionDTO({
    required this.createdAt,
    required this.id,
    required this.menuId,
    required this.note,
    required this.version,
  });

  DateTime createdAt;

  String id;

  String menuId;

  String note;

  int version;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MenuVersionDTO &&
    other.createdAt == createdAt &&
    other.id == id &&
    other.menuId == menuId &&
    other.note == note &&
    other.version == version;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (id.hashCode) +
    (menuId.hashCode) +
    (note.hashCode) +
    (version.hashCode);

  @override
  String toString() => 'MenuVersionDTO[createdAt=$createdAt, id=$id, menuId=$menuId, note=$note, version=$version]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'menu_id'] = this.menuId;
      json[r'note'] = this.note;
      json[r'version'] = this.version;
    return json;
  }

  /// Returns a new [MenuVersionDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MenuVersionDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "MenuVersionDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "MenuVersionDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "MenuVersionDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "MenuVersionDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'menu_id'), 'Required key "MenuVersionDTO[menu_id]" is missing from JSON.');
        assert(json[r'menu_id'] != null, 'Required key "MenuVersionDTO[menu_id]" has a null value in JSON.');
        assert(json.containsKey(r'note'), 'Required key "MenuVersionDTO[note]" is missing from JSON.');
        assert(json[r'note'] != null, 'Required key "MenuVersionDTO[note]" has a null value in JSON.');
        assert(json.containsKey(r'version'), 'Required key "MenuVersionDTO[version]" is missing from JSON.');
        assert(json[r'version'] != null, 'Required key "MenuVersionDTO[version]" has a null value in JSON.');
        return true;
      }());

      return MenuVersionDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        menuId: mapValueOfType<String>(json, r'menu_id')!,
        note: mapValueOfType<String>(json, r'note')!,
        version: mapValueOfType<int>(json, r'version')!,
      );
    }
    return null;
  }

  static List<MenuVersionDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MenuVersionDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MenuVersionDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MenuVersionDTO> mapFromJson(dynamic json) {
    final map = <String, MenuVersionDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MenuVersionDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MenuVersionDTO-objects as value to a dart map
  static Map<String, List<MenuVersionDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MenuVersionDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MenuVersionDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'id',
    'menu_id',
    'note',
    'version',
  };
}

