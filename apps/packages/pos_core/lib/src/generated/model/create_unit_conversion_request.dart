//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CreateUnitConversionRequest {
  /// Returns a new [CreateUnitConversionRequest] instance.
  CreateUnitConversionRequest({
    required this.factor,
    required this.fromUnit,
    this.ingredientId,
    required this.toUnit,
  });

  String factor;

  String fromUnit;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ingredientId;

  String toUnit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateUnitConversionRequest &&
    other.factor == factor &&
    other.fromUnit == fromUnit &&
    other.ingredientId == ingredientId &&
    other.toUnit == toUnit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (factor.hashCode) +
    (fromUnit.hashCode) +
    (ingredientId == null ? 0 : ingredientId!.hashCode) +
    (toUnit.hashCode);

  @override
  String toString() => 'CreateUnitConversionRequest[factor=$factor, fromUnit=$fromUnit, ingredientId=$ingredientId, toUnit=$toUnit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'factor'] = this.factor;
      json[r'from_unit'] = this.fromUnit;
    if (this.ingredientId != null) {
      json[r'ingredient_id'] = this.ingredientId;
    } else {
      json[r'ingredient_id'] = null;
    }
      json[r'to_unit'] = this.toUnit;
    return json;
  }

  /// Returns a new [CreateUnitConversionRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateUnitConversionRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'factor'), 'Required key "CreateUnitConversionRequest[factor]" is missing from JSON.');
        assert(json[r'factor'] != null, 'Required key "CreateUnitConversionRequest[factor]" has a null value in JSON.');
        assert(json.containsKey(r'from_unit'), 'Required key "CreateUnitConversionRequest[from_unit]" is missing from JSON.');
        assert(json[r'from_unit'] != null, 'Required key "CreateUnitConversionRequest[from_unit]" has a null value in JSON.');
        assert(json.containsKey(r'to_unit'), 'Required key "CreateUnitConversionRequest[to_unit]" is missing from JSON.');
        assert(json[r'to_unit'] != null, 'Required key "CreateUnitConversionRequest[to_unit]" has a null value in JSON.');
        return true;
      }());

      return CreateUnitConversionRequest(
        factor: mapValueOfType<String>(json, r'factor')!,
        fromUnit: mapValueOfType<String>(json, r'from_unit')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id'),
        toUnit: mapValueOfType<String>(json, r'to_unit')!,
      );
    }
    return null;
  }

  static List<CreateUnitConversionRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateUnitConversionRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateUnitConversionRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateUnitConversionRequest> mapFromJson(dynamic json) {
    final map = <String, CreateUnitConversionRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateUnitConversionRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateUnitConversionRequest-objects as value to a dart map
  static Map<String, List<CreateUnitConversionRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateUnitConversionRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateUnitConversionRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'factor',
    'from_unit',
    'to_unit',
  };
}

