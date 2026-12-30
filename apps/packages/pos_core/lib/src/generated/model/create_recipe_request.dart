//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CreateRecipeRequest {
  /// Returns a new [CreateRecipeRequest] instance.
  CreateRecipeRequest({
    this.effectiveFrom,
    this.items = const [],
    this.name,
    this.notes,
    required this.productId,
    this.yieldPortions,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? effectiveFrom;

  List<RecipeItemInput>? items;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? notes;

  String productId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? yieldPortions;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateRecipeRequest &&
    other.effectiveFrom == effectiveFrom &&
    _deepEquality.equals(other.items, items) &&
    other.name == name &&
    other.notes == notes &&
    other.productId == productId &&
    other.yieldPortions == yieldPortions;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (effectiveFrom == null ? 0 : effectiveFrom!.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (productId.hashCode) +
    (yieldPortions == null ? 0 : yieldPortions!.hashCode);

  @override
  String toString() => 'CreateRecipeRequest[effectiveFrom=$effectiveFrom, items=$items, name=$name, notes=$notes, productId=$productId, yieldPortions=$yieldPortions]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.effectiveFrom != null) {
      json[r'effective_from'] = this.effectiveFrom!.toUtc().toIso8601String();
    } else {
      json[r'effective_from'] = null;
    }
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
      json[r'product_id'] = this.productId;
    if (this.yieldPortions != null) {
      json[r'yield_portions'] = this.yieldPortions;
    } else {
      json[r'yield_portions'] = null;
    }
    return json;
  }

  /// Returns a new [CreateRecipeRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateRecipeRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'items'), 'Required key "CreateRecipeRequest[items]" is missing from JSON.');
        assert(json.containsKey(r'product_id'), 'Required key "CreateRecipeRequest[product_id]" is missing from JSON.');
        assert(json[r'product_id'] != null, 'Required key "CreateRecipeRequest[product_id]" has a null value in JSON.');
        return true;
      }());

      return CreateRecipeRequest(
        effectiveFrom: mapDateTime(json, r'effective_from', r''),
        items: RecipeItemInput.listFromJson(json[r'items']),
        name: mapValueOfType<String>(json, r'name'),
        notes: mapValueOfType<String>(json, r'notes'),
        productId: mapValueOfType<String>(json, r'product_id')!,
        yieldPortions: mapValueOfType<String>(json, r'yield_portions'),
      );
    }
    return null;
  }

  static List<CreateRecipeRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateRecipeRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateRecipeRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateRecipeRequest> mapFromJson(dynamic json) {
    final map = <String, CreateRecipeRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateRecipeRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateRecipeRequest-objects as value to a dart map
  static Map<String, List<CreateRecipeRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateRecipeRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateRecipeRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'product_id',
  };
}

