//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CreateRecipeVersionRequest {
  /// Returns a new [CreateRecipeVersionRequest] instance.
  CreateRecipeVersionRequest({
    this.effectiveFrom,
    this.items = const [],
    this.notes,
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
  String? notes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? yieldPortions;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateRecipeVersionRequest &&
    other.effectiveFrom == effectiveFrom &&
    _deepEquality.equals(other.items, items) &&
    other.notes == notes &&
    other.yieldPortions == yieldPortions;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (effectiveFrom == null ? 0 : effectiveFrom!.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (yieldPortions == null ? 0 : yieldPortions!.hashCode);

  @override
  String toString() => 'CreateRecipeVersionRequest[effectiveFrom=$effectiveFrom, items=$items, notes=$notes, yieldPortions=$yieldPortions]';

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
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
    if (this.yieldPortions != null) {
      json[r'yield_portions'] = this.yieldPortions;
    } else {
      json[r'yield_portions'] = null;
    }
    return json;
  }

  /// Returns a new [CreateRecipeVersionRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateRecipeVersionRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'items'), 'Required key "CreateRecipeVersionRequest[items]" is missing from JSON.');
        return true;
      }());

      return CreateRecipeVersionRequest(
        effectiveFrom: mapDateTime(json, r'effective_from', r''),
        items: RecipeItemInput.listFromJson(json[r'items']),
        notes: mapValueOfType<String>(json, r'notes'),
        yieldPortions: mapValueOfType<String>(json, r'yield_portions'),
      );
    }
    return null;
  }

  static List<CreateRecipeVersionRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateRecipeVersionRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateRecipeVersionRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateRecipeVersionRequest> mapFromJson(dynamic json) {
    final map = <String, CreateRecipeVersionRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateRecipeVersionRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateRecipeVersionRequest-objects as value to a dart map
  static Map<String, List<CreateRecipeVersionRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateRecipeVersionRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateRecipeVersionRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
  };
}

