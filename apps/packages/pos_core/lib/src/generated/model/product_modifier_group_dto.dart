//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ProductModifierGroupDTO {
  /// Returns a new [ProductModifierGroupDTO] instance.
  ProductModifierGroupDTO({
    required this.id,
    required this.maxSelections,
    required this.minSelections,
    required this.nameEn,
    required this.namePt,
    required this.required_,
    required this.sortOrder,
  });

  String id;

  int maxSelections;

  int minSelections;

  String nameEn;

  String namePt;

  bool required_;

  int sortOrder;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProductModifierGroupDTO &&
    other.id == id &&
    other.maxSelections == maxSelections &&
    other.minSelections == minSelections &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.required_ == required_ &&
    other.sortOrder == sortOrder;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (maxSelections.hashCode) +
    (minSelections.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (required_.hashCode) +
    (sortOrder.hashCode);

  @override
  String toString() => 'ProductModifierGroupDTO[id=$id, maxSelections=$maxSelections, minSelections=$minSelections, nameEn=$nameEn, namePt=$namePt, required_=$required_, sortOrder=$sortOrder]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'max_selections'] = this.maxSelections;
      json[r'min_selections'] = this.minSelections;
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
      json[r'required'] = this.required_;
      json[r'sort_order'] = this.sortOrder;
    return json;
  }

  /// Returns a new [ProductModifierGroupDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProductModifierGroupDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "ProductModifierGroupDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ProductModifierGroupDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'max_selections'), 'Required key "ProductModifierGroupDTO[max_selections]" is missing from JSON.');
        assert(json[r'max_selections'] != null, 'Required key "ProductModifierGroupDTO[max_selections]" has a null value in JSON.');
        assert(json.containsKey(r'min_selections'), 'Required key "ProductModifierGroupDTO[min_selections]" is missing from JSON.');
        assert(json[r'min_selections'] != null, 'Required key "ProductModifierGroupDTO[min_selections]" has a null value in JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "ProductModifierGroupDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "ProductModifierGroupDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "ProductModifierGroupDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "ProductModifierGroupDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'required'), 'Required key "ProductModifierGroupDTO[required]" is missing from JSON.');
        assert(json[r'required'] != null, 'Required key "ProductModifierGroupDTO[required]" has a null value in JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "ProductModifierGroupDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "ProductModifierGroupDTO[sort_order]" has a null value in JSON.');
        return true;
      }());

      return ProductModifierGroupDTO(
        id: mapValueOfType<String>(json, r'id')!,
        maxSelections: mapValueOfType<int>(json, r'max_selections')!,
        minSelections: mapValueOfType<int>(json, r'min_selections')!,
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        required_: mapValueOfType<bool>(json, r'required')!,
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
      );
    }
    return null;
  }

  static List<ProductModifierGroupDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProductModifierGroupDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProductModifierGroupDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProductModifierGroupDTO> mapFromJson(dynamic json) {
    final map = <String, ProductModifierGroupDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProductModifierGroupDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProductModifierGroupDTO-objects as value to a dart map
  static Map<String, List<ProductModifierGroupDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProductModifierGroupDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProductModifierGroupDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'max_selections',
    'min_selections',
    'name_en',
    'name_pt',
    'required',
    'sort_order',
  };
}

