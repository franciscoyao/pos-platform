//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class IngredientDTO {
  /// Returns a new [IngredientDTO] instance.
  IngredientDTO({
    required this.active,
    required this.baseUnit,
    required this.catalogProductId,
    required this.category,
    required this.createdAt,
    required this.id,
    required this.name,
    required this.parLevelQty,
    required this.restaurantId,
    required this.safetyStockQty,
    required this.specification,
    required this.storageState,
    required this.updatedAt,
    required this.wasteAllowanceBps,
    required this.yieldBps,
  });

  bool active;

  String baseUnit;

  String? catalogProductId;

  String category;

  DateTime createdAt;

  String id;

  String name;

  String parLevelQty;

  String restaurantId;

  String safetyStockQty;

  String specification;

  String storageState;

  DateTime updatedAt;

  int wasteAllowanceBps;

  int yieldBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is IngredientDTO &&
    other.active == active &&
    other.baseUnit == baseUnit &&
    other.catalogProductId == catalogProductId &&
    other.category == category &&
    other.createdAt == createdAt &&
    other.id == id &&
    other.name == name &&
    other.parLevelQty == parLevelQty &&
    other.restaurantId == restaurantId &&
    other.safetyStockQty == safetyStockQty &&
    other.specification == specification &&
    other.storageState == storageState &&
    other.updatedAt == updatedAt &&
    other.wasteAllowanceBps == wasteAllowanceBps &&
    other.yieldBps == yieldBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (baseUnit.hashCode) +
    (catalogProductId == null ? 0 : catalogProductId!.hashCode) +
    (category.hashCode) +
    (createdAt.hashCode) +
    (id.hashCode) +
    (name.hashCode) +
    (parLevelQty.hashCode) +
    (restaurantId.hashCode) +
    (safetyStockQty.hashCode) +
    (specification.hashCode) +
    (storageState.hashCode) +
    (updatedAt.hashCode) +
    (wasteAllowanceBps.hashCode) +
    (yieldBps.hashCode);

  @override
  String toString() => 'IngredientDTO[active=$active, baseUnit=$baseUnit, catalogProductId=$catalogProductId, category=$category, createdAt=$createdAt, id=$id, name=$name, parLevelQty=$parLevelQty, restaurantId=$restaurantId, safetyStockQty=$safetyStockQty, specification=$specification, storageState=$storageState, updatedAt=$updatedAt, wasteAllowanceBps=$wasteAllowanceBps, yieldBps=$yieldBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
      json[r'base_unit'] = this.baseUnit;
    if (this.catalogProductId != null) {
      json[r'catalog_product_id'] = this.catalogProductId;
    } else {
      json[r'catalog_product_id'] = null;
    }
      json[r'category'] = this.category;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'par_level_qty'] = this.parLevelQty;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'safety_stock_qty'] = this.safetyStockQty;
      json[r'specification'] = this.specification;
      json[r'storage_state'] = this.storageState;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'waste_allowance_bps'] = this.wasteAllowanceBps;
      json[r'yield_bps'] = this.yieldBps;
    return json;
  }

  /// Returns a new [IngredientDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static IngredientDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "IngredientDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "IngredientDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'base_unit'), 'Required key "IngredientDTO[base_unit]" is missing from JSON.');
        assert(json[r'base_unit'] != null, 'Required key "IngredientDTO[base_unit]" has a null value in JSON.');
        assert(json.containsKey(r'catalog_product_id'), 'Required key "IngredientDTO[catalog_product_id]" is missing from JSON.');
        assert(json.containsKey(r'category'), 'Required key "IngredientDTO[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "IngredientDTO[category]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "IngredientDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "IngredientDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "IngredientDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "IngredientDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "IngredientDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "IngredientDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'par_level_qty'), 'Required key "IngredientDTO[par_level_qty]" is missing from JSON.');
        assert(json[r'par_level_qty'] != null, 'Required key "IngredientDTO[par_level_qty]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "IngredientDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "IngredientDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'safety_stock_qty'), 'Required key "IngredientDTO[safety_stock_qty]" is missing from JSON.');
        assert(json[r'safety_stock_qty'] != null, 'Required key "IngredientDTO[safety_stock_qty]" has a null value in JSON.');
        assert(json.containsKey(r'specification'), 'Required key "IngredientDTO[specification]" is missing from JSON.');
        assert(json[r'specification'] != null, 'Required key "IngredientDTO[specification]" has a null value in JSON.');
        assert(json.containsKey(r'storage_state'), 'Required key "IngredientDTO[storage_state]" is missing from JSON.');
        assert(json[r'storage_state'] != null, 'Required key "IngredientDTO[storage_state]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "IngredientDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "IngredientDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'waste_allowance_bps'), 'Required key "IngredientDTO[waste_allowance_bps]" is missing from JSON.');
        assert(json[r'waste_allowance_bps'] != null, 'Required key "IngredientDTO[waste_allowance_bps]" has a null value in JSON.');
        assert(json.containsKey(r'yield_bps'), 'Required key "IngredientDTO[yield_bps]" is missing from JSON.');
        assert(json[r'yield_bps'] != null, 'Required key "IngredientDTO[yield_bps]" has a null value in JSON.');
        return true;
      }());

      return IngredientDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        baseUnit: mapValueOfType<String>(json, r'base_unit')!,
        catalogProductId: mapValueOfType<String>(json, r'catalog_product_id'),
        category: mapValueOfType<String>(json, r'category')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        parLevelQty: mapValueOfType<String>(json, r'par_level_qty')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        safetyStockQty: mapValueOfType<String>(json, r'safety_stock_qty')!,
        specification: mapValueOfType<String>(json, r'specification')!,
        storageState: mapValueOfType<String>(json, r'storage_state')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        wasteAllowanceBps: mapValueOfType<int>(json, r'waste_allowance_bps')!,
        yieldBps: mapValueOfType<int>(json, r'yield_bps')!,
      );
    }
    return null;
  }

  static List<IngredientDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <IngredientDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = IngredientDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, IngredientDTO> mapFromJson(dynamic json) {
    final map = <String, IngredientDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = IngredientDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of IngredientDTO-objects as value to a dart map
  static Map<String, List<IngredientDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<IngredientDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = IngredientDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'base_unit',
    'catalog_product_id',
    'category',
    'created_at',
    'id',
    'name',
    'par_level_qty',
    'restaurant_id',
    'safety_stock_qty',
    'specification',
    'storage_state',
    'updated_at',
    'waste_allowance_bps',
    'yield_bps',
  };
}

