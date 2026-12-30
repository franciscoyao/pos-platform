//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RecipeVersionDTO {
  /// Returns a new [RecipeVersionDTO] instance.
  RecipeVersionDTO({
    required this.createdAt,
    required this.effectiveFrom,
    required this.effectiveTo,
    required this.id,
    this.items = const [],
    required this.notes,
    required this.recipeId,
    required this.versionNumber,
    required this.yieldPortions,
  });

  DateTime createdAt;

  DateTime effectiveFrom;

  DateTime? effectiveTo;

  String id;

  List<RecipeItemDTO>? items;

  String notes;

  String recipeId;

  int versionNumber;

  String yieldPortions;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RecipeVersionDTO &&
    other.createdAt == createdAt &&
    other.effectiveFrom == effectiveFrom &&
    other.effectiveTo == effectiveTo &&
    other.id == id &&
    _deepEquality.equals(other.items, items) &&
    other.notes == notes &&
    other.recipeId == recipeId &&
    other.versionNumber == versionNumber &&
    other.yieldPortions == yieldPortions;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (effectiveFrom.hashCode) +
    (effectiveTo == null ? 0 : effectiveTo!.hashCode) +
    (id.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (notes.hashCode) +
    (recipeId.hashCode) +
    (versionNumber.hashCode) +
    (yieldPortions.hashCode);

  @override
  String toString() => 'RecipeVersionDTO[createdAt=$createdAt, effectiveFrom=$effectiveFrom, effectiveTo=$effectiveTo, id=$id, items=$items, notes=$notes, recipeId=$recipeId, versionNumber=$versionNumber, yieldPortions=$yieldPortions]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'effective_from'] = this.effectiveFrom.toUtc().toIso8601String();
    if (this.effectiveTo != null) {
      json[r'effective_to'] = this.effectiveTo!.toUtc().toIso8601String();
    } else {
      json[r'effective_to'] = null;
    }
      json[r'id'] = this.id;
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'notes'] = this.notes;
      json[r'recipe_id'] = this.recipeId;
      json[r'version_number'] = this.versionNumber;
      json[r'yield_portions'] = this.yieldPortions;
    return json;
  }

  /// Returns a new [RecipeVersionDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RecipeVersionDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "RecipeVersionDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "RecipeVersionDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'effective_from'), 'Required key "RecipeVersionDTO[effective_from]" is missing from JSON.');
        assert(json[r'effective_from'] != null, 'Required key "RecipeVersionDTO[effective_from]" has a null value in JSON.');
        assert(json.containsKey(r'effective_to'), 'Required key "RecipeVersionDTO[effective_to]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "RecipeVersionDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RecipeVersionDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "RecipeVersionDTO[items]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "RecipeVersionDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "RecipeVersionDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'recipe_id'), 'Required key "RecipeVersionDTO[recipe_id]" is missing from JSON.');
        assert(json[r'recipe_id'] != null, 'Required key "RecipeVersionDTO[recipe_id]" has a null value in JSON.');
        assert(json.containsKey(r'version_number'), 'Required key "RecipeVersionDTO[version_number]" is missing from JSON.');
        assert(json[r'version_number'] != null, 'Required key "RecipeVersionDTO[version_number]" has a null value in JSON.');
        assert(json.containsKey(r'yield_portions'), 'Required key "RecipeVersionDTO[yield_portions]" is missing from JSON.');
        assert(json[r'yield_portions'] != null, 'Required key "RecipeVersionDTO[yield_portions]" has a null value in JSON.');
        return true;
      }());

      return RecipeVersionDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        effectiveFrom: mapDateTime(json, r'effective_from', r'')!,
        effectiveTo: mapDateTime(json, r'effective_to', r''),
        id: mapValueOfType<String>(json, r'id')!,
        items: RecipeItemDTO.listFromJson(json[r'items']),
        notes: mapValueOfType<String>(json, r'notes')!,
        recipeId: mapValueOfType<String>(json, r'recipe_id')!,
        versionNumber: mapValueOfType<int>(json, r'version_number')!,
        yieldPortions: mapValueOfType<String>(json, r'yield_portions')!,
      );
    }
    return null;
  }

  static List<RecipeVersionDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RecipeVersionDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RecipeVersionDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RecipeVersionDTO> mapFromJson(dynamic json) {
    final map = <String, RecipeVersionDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RecipeVersionDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RecipeVersionDTO-objects as value to a dart map
  static Map<String, List<RecipeVersionDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RecipeVersionDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RecipeVersionDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'effective_from',
    'effective_to',
    'id',
    'items',
    'notes',
    'recipe_id',
    'version_number',
    'yield_portions',
  };
}

