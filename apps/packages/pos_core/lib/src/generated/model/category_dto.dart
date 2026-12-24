//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CategoryDTO {
  /// Returns a new [CategoryDTO] instance.
  CategoryDTO({
    required this.id,
    required this.menuId,
    required this.nameEn,
    required this.namePt,
    required this.parentId,
    required this.sortOrder,
  });

  String id;

  String menuId;

  String nameEn;

  String namePt;

  String? parentId;

  int sortOrder;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CategoryDTO &&
    other.id == id &&
    other.menuId == menuId &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.parentId == parentId &&
    other.sortOrder == sortOrder;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (menuId.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (parentId == null ? 0 : parentId!.hashCode) +
    (sortOrder.hashCode);

  @override
  String toString() => 'CategoryDTO[id=$id, menuId=$menuId, nameEn=$nameEn, namePt=$namePt, parentId=$parentId, sortOrder=$sortOrder]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'menu_id'] = this.menuId;
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
    if (this.parentId != null) {
      json[r'parent_id'] = this.parentId;
    } else {
      json[r'parent_id'] = null;
    }
      json[r'sort_order'] = this.sortOrder;
    return json;
  }

  /// Returns a new [CategoryDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CategoryDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "CategoryDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "CategoryDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'menu_id'), 'Required key "CategoryDTO[menu_id]" is missing from JSON.');
        assert(json[r'menu_id'] != null, 'Required key "CategoryDTO[menu_id]" has a null value in JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "CategoryDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "CategoryDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "CategoryDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "CategoryDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'parent_id'), 'Required key "CategoryDTO[parent_id]" is missing from JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "CategoryDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "CategoryDTO[sort_order]" has a null value in JSON.');
        return true;
      }());

      return CategoryDTO(
        id: mapValueOfType<String>(json, r'id')!,
        menuId: mapValueOfType<String>(json, r'menu_id')!,
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        parentId: mapValueOfType<String>(json, r'parent_id'),
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
      );
    }
    return null;
  }

  static List<CategoryDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CategoryDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CategoryDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CategoryDTO> mapFromJson(dynamic json) {
    final map = <String, CategoryDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CategoryDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CategoryDTO-objects as value to a dart map
  static Map<String, List<CategoryDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CategoryDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CategoryDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'menu_id',
    'name_en',
    'name_pt',
    'parent_id',
    'sort_order',
  };
}

