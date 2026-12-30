//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class IngredientInputBody {
  /// Returns a new [IngredientInputBody] instance.
  IngredientInputBody({
    this.active,
    required this.baseUnit,
    this.catalogProductId,
    this.category,
    required this.name,
    this.parLevelQty,
    this.safetyStockQty,
    this.specification,
    this.storageState,
    this.wasteAllowanceBps,
    this.yieldBps,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? active;

  String baseUnit;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? catalogProductId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? category;

  String name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? parLevelQty;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? safetyStockQty;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? specification;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? storageState;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? wasteAllowanceBps;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? yieldBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is IngredientInputBody &&
    other.active == active &&
    other.baseUnit == baseUnit &&
    other.catalogProductId == catalogProductId &&
    other.category == category &&
    other.name == name &&
    other.parLevelQty == parLevelQty &&
    other.safetyStockQty == safetyStockQty &&
    other.specification == specification &&
    other.storageState == storageState &&
    other.wasteAllowanceBps == wasteAllowanceBps &&
    other.yieldBps == yieldBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active == null ? 0 : active!.hashCode) +
    (baseUnit.hashCode) +
    (catalogProductId == null ? 0 : catalogProductId!.hashCode) +
    (category == null ? 0 : category!.hashCode) +
    (name.hashCode) +
    (parLevelQty == null ? 0 : parLevelQty!.hashCode) +
    (safetyStockQty == null ? 0 : safetyStockQty!.hashCode) +
    (specification == null ? 0 : specification!.hashCode) +
    (storageState == null ? 0 : storageState!.hashCode) +
    (wasteAllowanceBps == null ? 0 : wasteAllowanceBps!.hashCode) +
    (yieldBps == null ? 0 : yieldBps!.hashCode);

  @override
  String toString() => 'IngredientInputBody[active=$active, baseUnit=$baseUnit, catalogProductId=$catalogProductId, category=$category, name=$name, parLevelQty=$parLevelQty, safetyStockQty=$safetyStockQty, specification=$specification, storageState=$storageState, wasteAllowanceBps=$wasteAllowanceBps, yieldBps=$yieldBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.active != null) {
      json[r'active'] = this.active;
    } else {
      json[r'active'] = null;
    }
      json[r'base_unit'] = this.baseUnit;
    if (this.catalogProductId != null) {
      json[r'catalog_product_id'] = this.catalogProductId;
    } else {
      json[r'catalog_product_id'] = null;
    }
    if (this.category != null) {
      json[r'category'] = this.category;
    } else {
      json[r'category'] = null;
    }
      json[r'name'] = this.name;
    if (this.parLevelQty != null) {
      json[r'par_level_qty'] = this.parLevelQty;
    } else {
      json[r'par_level_qty'] = null;
    }
    if (this.safetyStockQty != null) {
      json[r'safety_stock_qty'] = this.safetyStockQty;
    } else {
      json[r'safety_stock_qty'] = null;
    }
    if (this.specification != null) {
      json[r'specification'] = this.specification;
    } else {
      json[r'specification'] = null;
    }
    if (this.storageState != null) {
      json[r'storage_state'] = this.storageState;
    } else {
      json[r'storage_state'] = null;
    }
    if (this.wasteAllowanceBps != null) {
      json[r'waste_allowance_bps'] = this.wasteAllowanceBps;
    } else {
      json[r'waste_allowance_bps'] = null;
    }
    if (this.yieldBps != null) {
      json[r'yield_bps'] = this.yieldBps;
    } else {
      json[r'yield_bps'] = null;
    }
    return json;
  }

  /// Returns a new [IngredientInputBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static IngredientInputBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_unit'), 'Required key "IngredientInputBody[base_unit]" is missing from JSON.');
        assert(json[r'base_unit'] != null, 'Required key "IngredientInputBody[base_unit]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "IngredientInputBody[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "IngredientInputBody[name]" has a null value in JSON.');
        return true;
      }());

      return IngredientInputBody(
        active: mapValueOfType<bool>(json, r'active'),
        baseUnit: mapValueOfType<String>(json, r'base_unit')!,
        catalogProductId: mapValueOfType<String>(json, r'catalog_product_id'),
        category: mapValueOfType<String>(json, r'category'),
        name: mapValueOfType<String>(json, r'name')!,
        parLevelQty: mapValueOfType<String>(json, r'par_level_qty'),
        safetyStockQty: mapValueOfType<String>(json, r'safety_stock_qty'),
        specification: mapValueOfType<String>(json, r'specification'),
        storageState: mapValueOfType<String>(json, r'storage_state'),
        wasteAllowanceBps: mapValueOfType<int>(json, r'waste_allowance_bps'),
        yieldBps: mapValueOfType<int>(json, r'yield_bps'),
      );
    }
    return null;
  }

  static List<IngredientInputBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <IngredientInputBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = IngredientInputBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, IngredientInputBody> mapFromJson(dynamic json) {
    final map = <String, IngredientInputBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = IngredientInputBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of IngredientInputBody-objects as value to a dart map
  static Map<String, List<IngredientInputBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<IngredientInputBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = IngredientInputBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_unit',
    'name',
  };
}

