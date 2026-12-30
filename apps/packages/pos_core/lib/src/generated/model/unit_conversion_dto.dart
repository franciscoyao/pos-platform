//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class UnitConversionDTO {
  /// Returns a new [UnitConversionDTO] instance.
  UnitConversionDTO({
    required this.createdAt,
    required this.factor,
    required this.fromUnit,
    required this.id,
    required this.ingredientId,
    required this.restaurantId,
    required this.toUnit,
  });

  DateTime createdAt;

  String factor;

  String fromUnit;

  String id;

  String? ingredientId;

  String restaurantId;

  String toUnit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UnitConversionDTO &&
    other.createdAt == createdAt &&
    other.factor == factor &&
    other.fromUnit == fromUnit &&
    other.id == id &&
    other.ingredientId == ingredientId &&
    other.restaurantId == restaurantId &&
    other.toUnit == toUnit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (factor.hashCode) +
    (fromUnit.hashCode) +
    (id.hashCode) +
    (ingredientId == null ? 0 : ingredientId!.hashCode) +
    (restaurantId.hashCode) +
    (toUnit.hashCode);

  @override
  String toString() => 'UnitConversionDTO[createdAt=$createdAt, factor=$factor, fromUnit=$fromUnit, id=$id, ingredientId=$ingredientId, restaurantId=$restaurantId, toUnit=$toUnit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'factor'] = this.factor;
      json[r'from_unit'] = this.fromUnit;
      json[r'id'] = this.id;
    if (this.ingredientId != null) {
      json[r'ingredient_id'] = this.ingredientId;
    } else {
      json[r'ingredient_id'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'to_unit'] = this.toUnit;
    return json;
  }

  /// Returns a new [UnitConversionDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UnitConversionDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "UnitConversionDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "UnitConversionDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'factor'), 'Required key "UnitConversionDTO[factor]" is missing from JSON.');
        assert(json[r'factor'] != null, 'Required key "UnitConversionDTO[factor]" has a null value in JSON.');
        assert(json.containsKey(r'from_unit'), 'Required key "UnitConversionDTO[from_unit]" is missing from JSON.');
        assert(json[r'from_unit'] != null, 'Required key "UnitConversionDTO[from_unit]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "UnitConversionDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "UnitConversionDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "UnitConversionDTO[ingredient_id]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "UnitConversionDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "UnitConversionDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'to_unit'), 'Required key "UnitConversionDTO[to_unit]" is missing from JSON.');
        assert(json[r'to_unit'] != null, 'Required key "UnitConversionDTO[to_unit]" has a null value in JSON.');
        return true;
      }());

      return UnitConversionDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        factor: mapValueOfType<String>(json, r'factor')!,
        fromUnit: mapValueOfType<String>(json, r'from_unit')!,
        id: mapValueOfType<String>(json, r'id')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id'),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        toUnit: mapValueOfType<String>(json, r'to_unit')!,
      );
    }
    return null;
  }

  static List<UnitConversionDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UnitConversionDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UnitConversionDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UnitConversionDTO> mapFromJson(dynamic json) {
    final map = <String, UnitConversionDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UnitConversionDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UnitConversionDTO-objects as value to a dart map
  static Map<String, List<UnitConversionDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UnitConversionDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UnitConversionDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'factor',
    'from_unit',
    'id',
    'ingredient_id',
    'restaurant_id',
    'to_unit',
  };
}

