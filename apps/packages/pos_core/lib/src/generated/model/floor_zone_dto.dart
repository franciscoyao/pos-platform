//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class FloorZoneDTO {
  /// Returns a new [FloorZoneDTO] instance.
  FloorZoneDTO({
    required this.id,
    required this.name,
    required this.sortOrder,
    this.tables = const [],
  });

  String id;

  String name;

  int sortOrder;

  List<FloorTableDTO>? tables;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FloorZoneDTO &&
    other.id == id &&
    other.name == name &&
    other.sortOrder == sortOrder &&
    _deepEquality.equals(other.tables, tables);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (sortOrder.hashCode) +
    (tables == null ? 0 : tables!.hashCode);

  @override
  String toString() => 'FloorZoneDTO[id=$id, name=$name, sortOrder=$sortOrder, tables=$tables]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'sort_order'] = this.sortOrder;
    if (this.tables != null) {
      json[r'tables'] = this.tables;
    } else {
      json[r'tables'] = null;
    }
    return json;
  }

  /// Returns a new [FloorZoneDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FloorZoneDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "FloorZoneDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "FloorZoneDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "FloorZoneDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "FloorZoneDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "FloorZoneDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "FloorZoneDTO[sort_order]" has a null value in JSON.');
        assert(json.containsKey(r'tables'), 'Required key "FloorZoneDTO[tables]" is missing from JSON.');
        return true;
      }());

      return FloorZoneDTO(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
        tables: FloorTableDTO.listFromJson(json[r'tables']),
      );
    }
    return null;
  }

  static List<FloorZoneDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FloorZoneDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FloorZoneDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FloorZoneDTO> mapFromJson(dynamic json) {
    final map = <String, FloorZoneDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FloorZoneDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FloorZoneDTO-objects as value to a dart map
  static Map<String, List<FloorZoneDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FloorZoneDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FloorZoneDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'sort_order',
    'tables',
  };
}

