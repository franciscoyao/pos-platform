//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StocktakeItemDTO {
  /// Returns a new [StocktakeItemDTO] instance.
  StocktakeItemDTO({
    required this.baseUnit,
    required this.countedQty,
    required this.discrepancyQty,
    required this.expectedQty,
    required this.id,
    required this.ingredientId,
    required this.ingredientName,
  });

  String baseUnit;

  String countedQty;

  String discrepancyQty;

  String expectedQty;

  String id;

  String ingredientId;

  String ingredientName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StocktakeItemDTO &&
    other.baseUnit == baseUnit &&
    other.countedQty == countedQty &&
    other.discrepancyQty == discrepancyQty &&
    other.expectedQty == expectedQty &&
    other.id == id &&
    other.ingredientId == ingredientId &&
    other.ingredientName == ingredientName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (baseUnit.hashCode) +
    (countedQty.hashCode) +
    (discrepancyQty.hashCode) +
    (expectedQty.hashCode) +
    (id.hashCode) +
    (ingredientId.hashCode) +
    (ingredientName.hashCode);

  @override
  String toString() => 'StocktakeItemDTO[baseUnit=$baseUnit, countedQty=$countedQty, discrepancyQty=$discrepancyQty, expectedQty=$expectedQty, id=$id, ingredientId=$ingredientId, ingredientName=$ingredientName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'base_unit'] = this.baseUnit;
      json[r'counted_qty'] = this.countedQty;
      json[r'discrepancy_qty'] = this.discrepancyQty;
      json[r'expected_qty'] = this.expectedQty;
      json[r'id'] = this.id;
      json[r'ingredient_id'] = this.ingredientId;
      json[r'ingredient_name'] = this.ingredientName;
    return json;
  }

  /// Returns a new [StocktakeItemDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StocktakeItemDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_unit'), 'Required key "StocktakeItemDTO[base_unit]" is missing from JSON.');
        assert(json[r'base_unit'] != null, 'Required key "StocktakeItemDTO[base_unit]" has a null value in JSON.');
        assert(json.containsKey(r'counted_qty'), 'Required key "StocktakeItemDTO[counted_qty]" is missing from JSON.');
        assert(json[r'counted_qty'] != null, 'Required key "StocktakeItemDTO[counted_qty]" has a null value in JSON.');
        assert(json.containsKey(r'discrepancy_qty'), 'Required key "StocktakeItemDTO[discrepancy_qty]" is missing from JSON.');
        assert(json[r'discrepancy_qty'] != null, 'Required key "StocktakeItemDTO[discrepancy_qty]" has a null value in JSON.');
        assert(json.containsKey(r'expected_qty'), 'Required key "StocktakeItemDTO[expected_qty]" is missing from JSON.');
        assert(json[r'expected_qty'] != null, 'Required key "StocktakeItemDTO[expected_qty]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "StocktakeItemDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "StocktakeItemDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "StocktakeItemDTO[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "StocktakeItemDTO[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_name'), 'Required key "StocktakeItemDTO[ingredient_name]" is missing from JSON.');
        assert(json[r'ingredient_name'] != null, 'Required key "StocktakeItemDTO[ingredient_name]" has a null value in JSON.');
        return true;
      }());

      return StocktakeItemDTO(
        baseUnit: mapValueOfType<String>(json, r'base_unit')!,
        countedQty: mapValueOfType<String>(json, r'counted_qty')!,
        discrepancyQty: mapValueOfType<String>(json, r'discrepancy_qty')!,
        expectedQty: mapValueOfType<String>(json, r'expected_qty')!,
        id: mapValueOfType<String>(json, r'id')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        ingredientName: mapValueOfType<String>(json, r'ingredient_name')!,
      );
    }
    return null;
  }

  static List<StocktakeItemDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StocktakeItemDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StocktakeItemDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StocktakeItemDTO> mapFromJson(dynamic json) {
    final map = <String, StocktakeItemDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StocktakeItemDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StocktakeItemDTO-objects as value to a dart map
  static Map<String, List<StocktakeItemDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StocktakeItemDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StocktakeItemDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_unit',
    'counted_qty',
    'discrepancy_qty',
    'expected_qty',
    'id',
    'ingredient_id',
    'ingredient_name',
  };
}

