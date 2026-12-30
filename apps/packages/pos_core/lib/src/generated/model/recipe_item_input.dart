//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RecipeItemInput {
  /// Returns a new [RecipeItemInput] instance.
  RecipeItemInput({
    required this.ingredientId,
    this.prepLossBps,
    required this.quantity,
    this.unit,
  });

  String ingredientId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? prepLossBps;

  String quantity;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? unit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RecipeItemInput &&
    other.ingredientId == ingredientId &&
    other.prepLossBps == prepLossBps &&
    other.quantity == quantity &&
    other.unit == unit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ingredientId.hashCode) +
    (prepLossBps == null ? 0 : prepLossBps!.hashCode) +
    (quantity.hashCode) +
    (unit == null ? 0 : unit!.hashCode);

  @override
  String toString() => 'RecipeItemInput[ingredientId=$ingredientId, prepLossBps=$prepLossBps, quantity=$quantity, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ingredient_id'] = this.ingredientId;
    if (this.prepLossBps != null) {
      json[r'prep_loss_bps'] = this.prepLossBps;
    } else {
      json[r'prep_loss_bps'] = null;
    }
      json[r'quantity'] = this.quantity;
    if (this.unit != null) {
      json[r'unit'] = this.unit;
    } else {
      json[r'unit'] = null;
    }
    return json;
  }

  /// Returns a new [RecipeItemInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RecipeItemInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'ingredient_id'), 'Required key "RecipeItemInput[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "RecipeItemInput[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "RecipeItemInput[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "RecipeItemInput[quantity]" has a null value in JSON.');
        return true;
      }());

      return RecipeItemInput(
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        prepLossBps: mapValueOfType<int>(json, r'prep_loss_bps'),
        quantity: mapValueOfType<String>(json, r'quantity')!,
        unit: mapValueOfType<String>(json, r'unit'),
      );
    }
    return null;
  }

  static List<RecipeItemInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RecipeItemInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RecipeItemInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RecipeItemInput> mapFromJson(dynamic json) {
    final map = <String, RecipeItemInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RecipeItemInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RecipeItemInput-objects as value to a dart map
  static Map<String, List<RecipeItemInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RecipeItemInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RecipeItemInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ingredient_id',
    'quantity',
  };
}

