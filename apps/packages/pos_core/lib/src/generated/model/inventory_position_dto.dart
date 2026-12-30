//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class InventoryPositionDTO {
  /// Returns a new [InventoryPositionDTO] instance.
  InventoryPositionDTO({
    required this.baseUnit,
    required this.belowSafetyStock,
    required this.category,
    required this.id,
    required this.ingredientId,
    required this.ingredientName,
    required this.location,
    required this.onHandQty,
    required this.parLevelQty,
    required this.restaurantId,
    required this.safetyStockQty,
    required this.storageState,
    required this.updatedAt,
    required this.usableQty,
    required this.wasteAllowanceBps,
    required this.yieldBps,
  });

  String baseUnit;

  bool belowSafetyStock;

  String category;

  String id;

  String ingredientId;

  String ingredientName;

  String location;

  String onHandQty;

  String parLevelQty;

  String restaurantId;

  String safetyStockQty;

  String storageState;

  DateTime updatedAt;

  String usableQty;

  int wasteAllowanceBps;

  int yieldBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InventoryPositionDTO &&
    other.baseUnit == baseUnit &&
    other.belowSafetyStock == belowSafetyStock &&
    other.category == category &&
    other.id == id &&
    other.ingredientId == ingredientId &&
    other.ingredientName == ingredientName &&
    other.location == location &&
    other.onHandQty == onHandQty &&
    other.parLevelQty == parLevelQty &&
    other.restaurantId == restaurantId &&
    other.safetyStockQty == safetyStockQty &&
    other.storageState == storageState &&
    other.updatedAt == updatedAt &&
    other.usableQty == usableQty &&
    other.wasteAllowanceBps == wasteAllowanceBps &&
    other.yieldBps == yieldBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (baseUnit.hashCode) +
    (belowSafetyStock.hashCode) +
    (category.hashCode) +
    (id.hashCode) +
    (ingredientId.hashCode) +
    (ingredientName.hashCode) +
    (location.hashCode) +
    (onHandQty.hashCode) +
    (parLevelQty.hashCode) +
    (restaurantId.hashCode) +
    (safetyStockQty.hashCode) +
    (storageState.hashCode) +
    (updatedAt.hashCode) +
    (usableQty.hashCode) +
    (wasteAllowanceBps.hashCode) +
    (yieldBps.hashCode);

  @override
  String toString() => 'InventoryPositionDTO[baseUnit=$baseUnit, belowSafetyStock=$belowSafetyStock, category=$category, id=$id, ingredientId=$ingredientId, ingredientName=$ingredientName, location=$location, onHandQty=$onHandQty, parLevelQty=$parLevelQty, restaurantId=$restaurantId, safetyStockQty=$safetyStockQty, storageState=$storageState, updatedAt=$updatedAt, usableQty=$usableQty, wasteAllowanceBps=$wasteAllowanceBps, yieldBps=$yieldBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'base_unit'] = this.baseUnit;
      json[r'below_safety_stock'] = this.belowSafetyStock;
      json[r'category'] = this.category;
      json[r'id'] = this.id;
      json[r'ingredient_id'] = this.ingredientId;
      json[r'ingredient_name'] = this.ingredientName;
      json[r'location'] = this.location;
      json[r'on_hand_qty'] = this.onHandQty;
      json[r'par_level_qty'] = this.parLevelQty;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'safety_stock_qty'] = this.safetyStockQty;
      json[r'storage_state'] = this.storageState;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'usable_qty'] = this.usableQty;
      json[r'waste_allowance_bps'] = this.wasteAllowanceBps;
      json[r'yield_bps'] = this.yieldBps;
    return json;
  }

  /// Returns a new [InventoryPositionDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InventoryPositionDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_unit'), 'Required key "InventoryPositionDTO[base_unit]" is missing from JSON.');
        assert(json[r'base_unit'] != null, 'Required key "InventoryPositionDTO[base_unit]" has a null value in JSON.');
        assert(json.containsKey(r'below_safety_stock'), 'Required key "InventoryPositionDTO[below_safety_stock]" is missing from JSON.');
        assert(json[r'below_safety_stock'] != null, 'Required key "InventoryPositionDTO[below_safety_stock]" has a null value in JSON.');
        assert(json.containsKey(r'category'), 'Required key "InventoryPositionDTO[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "InventoryPositionDTO[category]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "InventoryPositionDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "InventoryPositionDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "InventoryPositionDTO[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "InventoryPositionDTO[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_name'), 'Required key "InventoryPositionDTO[ingredient_name]" is missing from JSON.');
        assert(json[r'ingredient_name'] != null, 'Required key "InventoryPositionDTO[ingredient_name]" has a null value in JSON.');
        assert(json.containsKey(r'location'), 'Required key "InventoryPositionDTO[location]" is missing from JSON.');
        assert(json[r'location'] != null, 'Required key "InventoryPositionDTO[location]" has a null value in JSON.');
        assert(json.containsKey(r'on_hand_qty'), 'Required key "InventoryPositionDTO[on_hand_qty]" is missing from JSON.');
        assert(json[r'on_hand_qty'] != null, 'Required key "InventoryPositionDTO[on_hand_qty]" has a null value in JSON.');
        assert(json.containsKey(r'par_level_qty'), 'Required key "InventoryPositionDTO[par_level_qty]" is missing from JSON.');
        assert(json[r'par_level_qty'] != null, 'Required key "InventoryPositionDTO[par_level_qty]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "InventoryPositionDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "InventoryPositionDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'safety_stock_qty'), 'Required key "InventoryPositionDTO[safety_stock_qty]" is missing from JSON.');
        assert(json[r'safety_stock_qty'] != null, 'Required key "InventoryPositionDTO[safety_stock_qty]" has a null value in JSON.');
        assert(json.containsKey(r'storage_state'), 'Required key "InventoryPositionDTO[storage_state]" is missing from JSON.');
        assert(json[r'storage_state'] != null, 'Required key "InventoryPositionDTO[storage_state]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "InventoryPositionDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "InventoryPositionDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'usable_qty'), 'Required key "InventoryPositionDTO[usable_qty]" is missing from JSON.');
        assert(json[r'usable_qty'] != null, 'Required key "InventoryPositionDTO[usable_qty]" has a null value in JSON.');
        assert(json.containsKey(r'waste_allowance_bps'), 'Required key "InventoryPositionDTO[waste_allowance_bps]" is missing from JSON.');
        assert(json[r'waste_allowance_bps'] != null, 'Required key "InventoryPositionDTO[waste_allowance_bps]" has a null value in JSON.');
        assert(json.containsKey(r'yield_bps'), 'Required key "InventoryPositionDTO[yield_bps]" is missing from JSON.');
        assert(json[r'yield_bps'] != null, 'Required key "InventoryPositionDTO[yield_bps]" has a null value in JSON.');
        return true;
      }());

      return InventoryPositionDTO(
        baseUnit: mapValueOfType<String>(json, r'base_unit')!,
        belowSafetyStock: mapValueOfType<bool>(json, r'below_safety_stock')!,
        category: mapValueOfType<String>(json, r'category')!,
        id: mapValueOfType<String>(json, r'id')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        ingredientName: mapValueOfType<String>(json, r'ingredient_name')!,
        location: mapValueOfType<String>(json, r'location')!,
        onHandQty: mapValueOfType<String>(json, r'on_hand_qty')!,
        parLevelQty: mapValueOfType<String>(json, r'par_level_qty')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        safetyStockQty: mapValueOfType<String>(json, r'safety_stock_qty')!,
        storageState: mapValueOfType<String>(json, r'storage_state')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        usableQty: mapValueOfType<String>(json, r'usable_qty')!,
        wasteAllowanceBps: mapValueOfType<int>(json, r'waste_allowance_bps')!,
        yieldBps: mapValueOfType<int>(json, r'yield_bps')!,
      );
    }
    return null;
  }

  static List<InventoryPositionDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InventoryPositionDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InventoryPositionDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InventoryPositionDTO> mapFromJson(dynamic json) {
    final map = <String, InventoryPositionDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InventoryPositionDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InventoryPositionDTO-objects as value to a dart map
  static Map<String, List<InventoryPositionDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InventoryPositionDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InventoryPositionDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_unit',
    'below_safety_stock',
    'category',
    'id',
    'ingredient_id',
    'ingredient_name',
    'location',
    'on_hand_qty',
    'par_level_qty',
    'restaurant_id',
    'safety_stock_qty',
    'storage_state',
    'updated_at',
    'usable_qty',
    'waste_allowance_bps',
    'yield_bps',
  };
}

