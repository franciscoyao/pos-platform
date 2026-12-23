//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ModifierGroupDTO {
  /// Returns a new [ModifierGroupDTO] instance.
  ModifierGroupDTO({
    required this.id,
    required this.maxSelections,
    required this.minSelections,
    required this.nameEn,
    required this.namePt,
    this.options = const [],
    required this.required_,
    required this.restaurantId,
    required this.sortOrder,
  });

  String id;

  int maxSelections;

  int minSelections;

  String nameEn;

  String namePt;

  List<ModifierOptionDTO>? options;

  bool required_;

  String restaurantId;

  int sortOrder;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModifierGroupDTO &&
    other.id == id &&
    other.maxSelections == maxSelections &&
    other.minSelections == minSelections &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    _deepEquality.equals(other.options, options) &&
    other.required_ == required_ &&
    other.restaurantId == restaurantId &&
    other.sortOrder == sortOrder;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (maxSelections.hashCode) +
    (minSelections.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (options == null ? 0 : options!.hashCode) +
    (required_.hashCode) +
    (restaurantId.hashCode) +
    (sortOrder.hashCode);

  @override
  String toString() => 'ModifierGroupDTO[id=$id, maxSelections=$maxSelections, minSelections=$minSelections, nameEn=$nameEn, namePt=$namePt, options=$options, required_=$required_, restaurantId=$restaurantId, sortOrder=$sortOrder]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'max_selections'] = this.maxSelections;
      json[r'min_selections'] = this.minSelections;
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
    if (this.options != null) {
      json[r'options'] = this.options;
    } else {
      json[r'options'] = null;
    }
      json[r'required'] = this.required_;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'sort_order'] = this.sortOrder;
    return json;
  }

  /// Returns a new [ModifierGroupDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModifierGroupDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "ModifierGroupDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ModifierGroupDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'max_selections'), 'Required key "ModifierGroupDTO[max_selections]" is missing from JSON.');
        assert(json[r'max_selections'] != null, 'Required key "ModifierGroupDTO[max_selections]" has a null value in JSON.');
        assert(json.containsKey(r'min_selections'), 'Required key "ModifierGroupDTO[min_selections]" is missing from JSON.');
        assert(json[r'min_selections'] != null, 'Required key "ModifierGroupDTO[min_selections]" has a null value in JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "ModifierGroupDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "ModifierGroupDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "ModifierGroupDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "ModifierGroupDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'options'), 'Required key "ModifierGroupDTO[options]" is missing from JSON.');
        assert(json.containsKey(r'required'), 'Required key "ModifierGroupDTO[required]" is missing from JSON.');
        assert(json[r'required'] != null, 'Required key "ModifierGroupDTO[required]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "ModifierGroupDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "ModifierGroupDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "ModifierGroupDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "ModifierGroupDTO[sort_order]" has a null value in JSON.');
        return true;
      }());

      return ModifierGroupDTO(
        id: mapValueOfType<String>(json, r'id')!,
        maxSelections: mapValueOfType<int>(json, r'max_selections')!,
        minSelections: mapValueOfType<int>(json, r'min_selections')!,
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        options: ModifierOptionDTO.listFromJson(json[r'options']),
        required_: mapValueOfType<bool>(json, r'required')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
      );
    }
    return null;
  }

  static List<ModifierGroupDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModifierGroupDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModifierGroupDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModifierGroupDTO> mapFromJson(dynamic json) {
    final map = <String, ModifierGroupDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModifierGroupDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModifierGroupDTO-objects as value to a dart map
  static Map<String, List<ModifierGroupDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModifierGroupDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModifierGroupDTO.listFromJson(entry.value, growable: growable,);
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
    'options',
    'required',
    'restaurant_id',
    'sort_order',
  };
}

