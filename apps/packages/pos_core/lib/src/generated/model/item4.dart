//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class Item4 {
  /// Returns a new [Item4] instance.
  Item4({
    required this.countedQty,
    required this.ingredientId,
  });

  String countedQty;

  String ingredientId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Item4 &&
    other.countedQty == countedQty &&
    other.ingredientId == ingredientId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (countedQty.hashCode) +
    (ingredientId.hashCode);

  @override
  String toString() => 'Item4[countedQty=$countedQty, ingredientId=$ingredientId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'counted_qty'] = this.countedQty;
      json[r'ingredient_id'] = this.ingredientId;
    return json;
  }

  /// Returns a new [Item4] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Item4? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'counted_qty'), 'Required key "Item4[counted_qty]" is missing from JSON.');
        assert(json[r'counted_qty'] != null, 'Required key "Item4[counted_qty]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "Item4[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "Item4[ingredient_id]" has a null value in JSON.');
        return true;
      }());

      return Item4(
        countedQty: mapValueOfType<String>(json, r'counted_qty')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
      );
    }
    return null;
  }

  static List<Item4> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Item4>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Item4.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Item4> mapFromJson(dynamic json) {
    final map = <String, Item4>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Item4.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Item4-objects as value to a dart map
  static Map<String, List<Item4>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Item4>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Item4.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'counted_qty',
    'ingredient_id',
  };
}

