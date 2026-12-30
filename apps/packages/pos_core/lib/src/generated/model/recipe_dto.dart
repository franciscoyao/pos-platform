//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RecipeDTO {
  /// Returns a new [RecipeDTO] instance.
  RecipeDTO({
    required this.active,
    required this.createdAt,
    required this.id,
    required this.name,
    required this.notes,
    required this.productId,
    required this.productNameEn,
    required this.productNamePt,
    required this.restaurantId,
    required this.updatedAt,
    this.versions = const [],
  });

  bool active;

  DateTime createdAt;

  String id;

  String name;

  String notes;

  String productId;

  String productNameEn;

  String productNamePt;

  String restaurantId;

  DateTime updatedAt;

  List<RecipeVersionDTO>? versions;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RecipeDTO &&
    other.active == active &&
    other.createdAt == createdAt &&
    other.id == id &&
    other.name == name &&
    other.notes == notes &&
    other.productId == productId &&
    other.productNameEn == productNameEn &&
    other.productNamePt == productNamePt &&
    other.restaurantId == restaurantId &&
    other.updatedAt == updatedAt &&
    _deepEquality.equals(other.versions, versions);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (createdAt.hashCode) +
    (id.hashCode) +
    (name.hashCode) +
    (notes.hashCode) +
    (productId.hashCode) +
    (productNameEn.hashCode) +
    (productNamePt.hashCode) +
    (restaurantId.hashCode) +
    (updatedAt.hashCode) +
    (versions == null ? 0 : versions!.hashCode);

  @override
  String toString() => 'RecipeDTO[active=$active, createdAt=$createdAt, id=$id, name=$name, notes=$notes, productId=$productId, productNameEn=$productNameEn, productNamePt=$productNamePt, restaurantId=$restaurantId, updatedAt=$updatedAt, versions=$versions]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'notes'] = this.notes;
      json[r'product_id'] = this.productId;
      json[r'product_name_en'] = this.productNameEn;
      json[r'product_name_pt'] = this.productNamePt;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    if (this.versions != null) {
      json[r'versions'] = this.versions;
    } else {
      json[r'versions'] = null;
    }
    return json;
  }

  /// Returns a new [RecipeDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RecipeDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "RecipeDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "RecipeDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "RecipeDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "RecipeDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "RecipeDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RecipeDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "RecipeDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "RecipeDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "RecipeDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "RecipeDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'product_id'), 'Required key "RecipeDTO[product_id]" is missing from JSON.');
        assert(json[r'product_id'] != null, 'Required key "RecipeDTO[product_id]" has a null value in JSON.');
        assert(json.containsKey(r'product_name_en'), 'Required key "RecipeDTO[product_name_en]" is missing from JSON.');
        assert(json[r'product_name_en'] != null, 'Required key "RecipeDTO[product_name_en]" has a null value in JSON.');
        assert(json.containsKey(r'product_name_pt'), 'Required key "RecipeDTO[product_name_pt]" is missing from JSON.');
        assert(json[r'product_name_pt'] != null, 'Required key "RecipeDTO[product_name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "RecipeDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "RecipeDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "RecipeDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "RecipeDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'versions'), 'Required key "RecipeDTO[versions]" is missing from JSON.');
        return true;
      }());

      return RecipeDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        productId: mapValueOfType<String>(json, r'product_id')!,
        productNameEn: mapValueOfType<String>(json, r'product_name_en')!,
        productNamePt: mapValueOfType<String>(json, r'product_name_pt')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        versions: RecipeVersionDTO.listFromJson(json[r'versions']),
      );
    }
    return null;
  }

  static List<RecipeDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RecipeDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RecipeDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RecipeDTO> mapFromJson(dynamic json) {
    final map = <String, RecipeDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RecipeDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RecipeDTO-objects as value to a dart map
  static Map<String, List<RecipeDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RecipeDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RecipeDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'created_at',
    'id',
    'name',
    'notes',
    'product_id',
    'product_name_en',
    'product_name_pt',
    'restaurant_id',
    'updated_at',
    'versions',
  };
}

