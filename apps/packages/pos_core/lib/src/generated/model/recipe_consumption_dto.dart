//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RecipeConsumptionDTO {
  /// Returns a new [RecipeConsumptionDTO] instance.
  RecipeConsumptionDTO({
    required this.baseUnit,
    required this.ingredientId,
    required this.ingredientName,
    required this.localDate,
    required this.productId,
    required this.recipeId,
    required this.recipeVersionId,
    required this.theoreticalQty,
    required this.versionNumber,
  });

  String baseUnit;

  String ingredientId;

  String ingredientName;

  String localDate;

  String? productId;

  String recipeId;

  String recipeVersionId;

  String theoreticalQty;

  int versionNumber;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RecipeConsumptionDTO &&
    other.baseUnit == baseUnit &&
    other.ingredientId == ingredientId &&
    other.ingredientName == ingredientName &&
    other.localDate == localDate &&
    other.productId == productId &&
    other.recipeId == recipeId &&
    other.recipeVersionId == recipeVersionId &&
    other.theoreticalQty == theoreticalQty &&
    other.versionNumber == versionNumber;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (baseUnit.hashCode) +
    (ingredientId.hashCode) +
    (ingredientName.hashCode) +
    (localDate.hashCode) +
    (productId == null ? 0 : productId!.hashCode) +
    (recipeId.hashCode) +
    (recipeVersionId.hashCode) +
    (theoreticalQty.hashCode) +
    (versionNumber.hashCode);

  @override
  String toString() => 'RecipeConsumptionDTO[baseUnit=$baseUnit, ingredientId=$ingredientId, ingredientName=$ingredientName, localDate=$localDate, productId=$productId, recipeId=$recipeId, recipeVersionId=$recipeVersionId, theoreticalQty=$theoreticalQty, versionNumber=$versionNumber]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'base_unit'] = this.baseUnit;
      json[r'ingredient_id'] = this.ingredientId;
      json[r'ingredient_name'] = this.ingredientName;
      json[r'local_date'] = this.localDate;
    if (this.productId != null) {
      json[r'product_id'] = this.productId;
    } else {
      json[r'product_id'] = null;
    }
      json[r'recipe_id'] = this.recipeId;
      json[r'recipe_version_id'] = this.recipeVersionId;
      json[r'theoretical_qty'] = this.theoreticalQty;
      json[r'version_number'] = this.versionNumber;
    return json;
  }

  /// Returns a new [RecipeConsumptionDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RecipeConsumptionDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_unit'), 'Required key "RecipeConsumptionDTO[base_unit]" is missing from JSON.');
        assert(json[r'base_unit'] != null, 'Required key "RecipeConsumptionDTO[base_unit]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "RecipeConsumptionDTO[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "RecipeConsumptionDTO[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_name'), 'Required key "RecipeConsumptionDTO[ingredient_name]" is missing from JSON.');
        assert(json[r'ingredient_name'] != null, 'Required key "RecipeConsumptionDTO[ingredient_name]" has a null value in JSON.');
        assert(json.containsKey(r'local_date'), 'Required key "RecipeConsumptionDTO[local_date]" is missing from JSON.');
        assert(json[r'local_date'] != null, 'Required key "RecipeConsumptionDTO[local_date]" has a null value in JSON.');
        assert(json.containsKey(r'product_id'), 'Required key "RecipeConsumptionDTO[product_id]" is missing from JSON.');
        assert(json.containsKey(r'recipe_id'), 'Required key "RecipeConsumptionDTO[recipe_id]" is missing from JSON.');
        assert(json[r'recipe_id'] != null, 'Required key "RecipeConsumptionDTO[recipe_id]" has a null value in JSON.');
        assert(json.containsKey(r'recipe_version_id'), 'Required key "RecipeConsumptionDTO[recipe_version_id]" is missing from JSON.');
        assert(json[r'recipe_version_id'] != null, 'Required key "RecipeConsumptionDTO[recipe_version_id]" has a null value in JSON.');
        assert(json.containsKey(r'theoretical_qty'), 'Required key "RecipeConsumptionDTO[theoretical_qty]" is missing from JSON.');
        assert(json[r'theoretical_qty'] != null, 'Required key "RecipeConsumptionDTO[theoretical_qty]" has a null value in JSON.');
        assert(json.containsKey(r'version_number'), 'Required key "RecipeConsumptionDTO[version_number]" is missing from JSON.');
        assert(json[r'version_number'] != null, 'Required key "RecipeConsumptionDTO[version_number]" has a null value in JSON.');
        return true;
      }());

      return RecipeConsumptionDTO(
        baseUnit: mapValueOfType<String>(json, r'base_unit')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        ingredientName: mapValueOfType<String>(json, r'ingredient_name')!,
        localDate: mapValueOfType<String>(json, r'local_date')!,
        productId: mapValueOfType<String>(json, r'product_id'),
        recipeId: mapValueOfType<String>(json, r'recipe_id')!,
        recipeVersionId: mapValueOfType<String>(json, r'recipe_version_id')!,
        theoreticalQty: mapValueOfType<String>(json, r'theoretical_qty')!,
        versionNumber: mapValueOfType<int>(json, r'version_number')!,
      );
    }
    return null;
  }

  static List<RecipeConsumptionDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RecipeConsumptionDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RecipeConsumptionDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RecipeConsumptionDTO> mapFromJson(dynamic json) {
    final map = <String, RecipeConsumptionDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RecipeConsumptionDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RecipeConsumptionDTO-objects as value to a dart map
  static Map<String, List<RecipeConsumptionDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RecipeConsumptionDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RecipeConsumptionDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_unit',
    'ingredient_id',
    'ingredient_name',
    'local_date',
    'product_id',
    'recipe_id',
    'recipe_version_id',
    'theoretical_qty',
    'version_number',
  };
}

