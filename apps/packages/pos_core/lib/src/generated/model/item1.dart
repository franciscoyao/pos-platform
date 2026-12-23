//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class Item1 {
  /// Returns a new [Item1] instance.
  Item1({
    required this.nameEn,
    required this.namePt,
    required this.priceAdjustmentCents,
  });

  String nameEn;

  String namePt;

  int priceAdjustmentCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Item1 &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.priceAdjustmentCents == priceAdjustmentCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (priceAdjustmentCents.hashCode);

  @override
  String toString() => 'Item1[nameEn=$nameEn, namePt=$namePt, priceAdjustmentCents=$priceAdjustmentCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
      json[r'price_adjustment_cents'] = this.priceAdjustmentCents;
    return json;
  }

  /// Returns a new [Item1] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Item1? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name_en'), 'Required key "Item1[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "Item1[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "Item1[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "Item1[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'price_adjustment_cents'), 'Required key "Item1[price_adjustment_cents]" is missing from JSON.');
        assert(json[r'price_adjustment_cents'] != null, 'Required key "Item1[price_adjustment_cents]" has a null value in JSON.');
        return true;
      }());

      return Item1(
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        priceAdjustmentCents: mapValueOfType<int>(json, r'price_adjustment_cents')!,
      );
    }
    return null;
  }

  static List<Item1> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Item1>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Item1.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Item1> mapFromJson(dynamic json) {
    final map = <String, Item1>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Item1.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Item1-objects as value to a dart map
  static Map<String, List<Item1>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Item1>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Item1.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name_en',
    'name_pt',
    'price_adjustment_cents',
  };
}

