//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ZoneDTO {
  /// Returns a new [ZoneDTO] instance.
  ZoneDTO({
    required this.createdAt,
    required this.id,
    required this.name,
    required this.restaurantId,
    required this.sortOrder,
    this.tables = const [],
    required this.updatedAt,
  });

  DateTime createdAt;

  String id;

  String name;

  String restaurantId;

  int sortOrder;

  List<TableDTO>? tables;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ZoneDTO &&
    other.createdAt == createdAt &&
    other.id == id &&
    other.name == name &&
    other.restaurantId == restaurantId &&
    other.sortOrder == sortOrder &&
    _deepEquality.equals(other.tables, tables) &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (id.hashCode) +
    (name.hashCode) +
    (restaurantId.hashCode) +
    (sortOrder.hashCode) +
    (tables == null ? 0 : tables!.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'ZoneDTO[createdAt=$createdAt, id=$id, name=$name, restaurantId=$restaurantId, sortOrder=$sortOrder, tables=$tables, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'sort_order'] = this.sortOrder;
    if (this.tables != null) {
      json[r'tables'] = this.tables;
    } else {
      json[r'tables'] = null;
    }
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ZoneDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ZoneDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "ZoneDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "ZoneDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ZoneDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ZoneDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "ZoneDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "ZoneDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "ZoneDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "ZoneDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "ZoneDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "ZoneDTO[sort_order]" has a null value in JSON.');
        assert(json.containsKey(r'tables'), 'Required key "ZoneDTO[tables]" is missing from JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "ZoneDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "ZoneDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return ZoneDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
        tables: TableDTO.listFromJson(json[r'tables']),
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<ZoneDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ZoneDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ZoneDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ZoneDTO> mapFromJson(dynamic json) {
    final map = <String, ZoneDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ZoneDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ZoneDTO-objects as value to a dart map
  static Map<String, List<ZoneDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ZoneDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ZoneDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'id',
    'name',
    'restaurant_id',
    'sort_order',
    'tables',
    'updated_at',
  };
}

