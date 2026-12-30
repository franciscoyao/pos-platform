//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RecipeItemDTO {
  /// Returns a new [RecipeItemDTO] instance.
  RecipeItemDTO({
    required this.baseUnit,
    required this.id,
    required this.ingredientId,
    required this.ingredientName,
    required this.prepLossBps,
    required this.quantity,
    required this.unit,
  });

  String baseUnit;

  String id;

  String ingredientId;

  String ingredientName;

  int prepLossBps;

  String quantity;

  String unit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RecipeItemDTO &&
    other.baseUnit == baseUnit &&
    other.id == id &&
    other.ingredientId == ingredientId &&
    other.ingredientName == ingredientName &&
    other.prepLossBps == prepLossBps &&
    other.quantity == quantity &&
    other.unit == unit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (baseUnit.hashCode) +
    (id.hashCode) +
    (ingredientId.hashCode) +
    (ingredientName.hashCode) +
    (prepLossBps.hashCode) +
    (quantity.hashCode) +
    (unit.hashCode);

  @override
  String toString() => 'RecipeItemDTO[baseUnit=$baseUnit, id=$id, ingredientId=$ingredientId, ingredientName=$ingredientName, prepLossBps=$prepLossBps, quantity=$quantity, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'base_unit'] = this.baseUnit;
      json[r'id'] = this.id;
      json[r'ingredient_id'] = this.ingredientId;
      json[r'ingredient_name'] = this.ingredientName;
      json[r'prep_loss_bps'] = this.prepLossBps;
      json[r'quantity'] = this.quantity;
      json[r'unit'] = this.unit;
    return json;
  }

  /// Returns a new [RecipeItemDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RecipeItemDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_unit'), 'Required key "RecipeItemDTO[base_unit]" is missing from JSON.');
        assert(json[r'base_unit'] != null, 'Required key "RecipeItemDTO[base_unit]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "RecipeItemDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RecipeItemDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "RecipeItemDTO[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "RecipeItemDTO[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_name'), 'Required key "RecipeItemDTO[ingredient_name]" is missing from JSON.');
        assert(json[r'ingredient_name'] != null, 'Required key "RecipeItemDTO[ingredient_name]" has a null value in JSON.');
        assert(json.containsKey(r'prep_loss_bps'), 'Required key "RecipeItemDTO[prep_loss_bps]" is missing from JSON.');
        assert(json[r'prep_loss_bps'] != null, 'Required key "RecipeItemDTO[prep_loss_bps]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "RecipeItemDTO[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "RecipeItemDTO[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "RecipeItemDTO[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "RecipeItemDTO[unit]" has a null value in JSON.');
        return true;
      }());

      return RecipeItemDTO(
        baseUnit: mapValueOfType<String>(json, r'base_unit')!,
        id: mapValueOfType<String>(json, r'id')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        ingredientName: mapValueOfType<String>(json, r'ingredient_name')!,
        prepLossBps: mapValueOfType<int>(json, r'prep_loss_bps')!,
        quantity: mapValueOfType<String>(json, r'quantity')!,
        unit: mapValueOfType<String>(json, r'unit')!,
      );
    }
    return null;
  }

  static List<RecipeItemDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RecipeItemDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RecipeItemDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RecipeItemDTO> mapFromJson(dynamic json) {
    final map = <String, RecipeItemDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RecipeItemDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RecipeItemDTO-objects as value to a dart map
  static Map<String, List<RecipeItemDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RecipeItemDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RecipeItemDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_unit',
    'id',
    'ingredient_id',
    'ingredient_name',
    'prep_loss_bps',
    'quantity',
    'unit',
  };
}

