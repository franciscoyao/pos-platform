//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AiSyncSnapshotDTO {
  /// Returns a new [AiSyncSnapshotDTO] instance.
  AiSyncSnapshotDTO({
    required this.currency,
    required this.cursor,
    required this.generatedAt,
    this.ingredients = const [],
    this.inventoryPositions = const [],
    this.priceHistory = const [],
    this.recentPurchases = const [],
    this.recipes = const [],
    required this.restaurantId,
    required this.restaurantName,
    this.salesDaily = const [],
    this.supplierProducts = const [],
    this.suppliers = const [],
    required this.timezone,
  });

  String currency;

  String cursor;

  DateTime generatedAt;

  List<IngredientDTO>? ingredients;

  List<InventoryPositionDTO>? inventoryPositions;

  List<PriceHistoryDTO>? priceHistory;

  List<PurchaseRecordDTO>? recentPurchases;

  List<RecipeDTO>? recipes;

  String restaurantId;

  String restaurantName;

  List<Object>? salesDaily;

  List<SupplierProductDTO>? supplierProducts;

  List<SupplierDTO>? suppliers;

  String timezone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiSyncSnapshotDTO &&
    other.currency == currency &&
    other.cursor == cursor &&
    other.generatedAt == generatedAt &&
    _deepEquality.equals(other.ingredients, ingredients) &&
    _deepEquality.equals(other.inventoryPositions, inventoryPositions) &&
    _deepEquality.equals(other.priceHistory, priceHistory) &&
    _deepEquality.equals(other.recentPurchases, recentPurchases) &&
    _deepEquality.equals(other.recipes, recipes) &&
    other.restaurantId == restaurantId &&
    other.restaurantName == restaurantName &&
    _deepEquality.equals(other.salesDaily, salesDaily) &&
    _deepEquality.equals(other.supplierProducts, supplierProducts) &&
    _deepEquality.equals(other.suppliers, suppliers) &&
    other.timezone == timezone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (currency.hashCode) +
    (cursor.hashCode) +
    (generatedAt.hashCode) +
    (ingredients == null ? 0 : ingredients!.hashCode) +
    (inventoryPositions == null ? 0 : inventoryPositions!.hashCode) +
    (priceHistory == null ? 0 : priceHistory!.hashCode) +
    (recentPurchases == null ? 0 : recentPurchases!.hashCode) +
    (recipes == null ? 0 : recipes!.hashCode) +
    (restaurantId.hashCode) +
    (restaurantName.hashCode) +
    (salesDaily == null ? 0 : salesDaily!.hashCode) +
    (supplierProducts == null ? 0 : supplierProducts!.hashCode) +
    (suppliers == null ? 0 : suppliers!.hashCode) +
    (timezone.hashCode);

  @override
  String toString() => 'AiSyncSnapshotDTO[currency=$currency, cursor=$cursor, generatedAt=$generatedAt, ingredients=$ingredients, inventoryPositions=$inventoryPositions, priceHistory=$priceHistory, recentPurchases=$recentPurchases, recipes=$recipes, restaurantId=$restaurantId, restaurantName=$restaurantName, salesDaily=$salesDaily, supplierProducts=$supplierProducts, suppliers=$suppliers, timezone=$timezone]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'currency'] = this.currency;
      json[r'cursor'] = this.cursor;
      json[r'generated_at'] = this.generatedAt.toUtc().toIso8601String();
    if (this.ingredients != null) {
      json[r'ingredients'] = this.ingredients;
    } else {
      json[r'ingredients'] = null;
    }
    if (this.inventoryPositions != null) {
      json[r'inventory_positions'] = this.inventoryPositions;
    } else {
      json[r'inventory_positions'] = null;
    }
    if (this.priceHistory != null) {
      json[r'price_history'] = this.priceHistory;
    } else {
      json[r'price_history'] = null;
    }
    if (this.recentPurchases != null) {
      json[r'recent_purchases'] = this.recentPurchases;
    } else {
      json[r'recent_purchases'] = null;
    }
    if (this.recipes != null) {
      json[r'recipes'] = this.recipes;
    } else {
      json[r'recipes'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'restaurant_name'] = this.restaurantName;
    if (this.salesDaily != null) {
      json[r'sales_daily'] = this.salesDaily;
    } else {
      json[r'sales_daily'] = null;
    }
    if (this.supplierProducts != null) {
      json[r'supplier_products'] = this.supplierProducts;
    } else {
      json[r'supplier_products'] = null;
    }
    if (this.suppliers != null) {
      json[r'suppliers'] = this.suppliers;
    } else {
      json[r'suppliers'] = null;
    }
      json[r'timezone'] = this.timezone;
    return json;
  }

  /// Returns a new [AiSyncSnapshotDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiSyncSnapshotDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'currency'), 'Required key "AiSyncSnapshotDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "AiSyncSnapshotDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'cursor'), 'Required key "AiSyncSnapshotDTO[cursor]" is missing from JSON.');
        assert(json[r'cursor'] != null, 'Required key "AiSyncSnapshotDTO[cursor]" has a null value in JSON.');
        assert(json.containsKey(r'generated_at'), 'Required key "AiSyncSnapshotDTO[generated_at]" is missing from JSON.');
        assert(json[r'generated_at'] != null, 'Required key "AiSyncSnapshotDTO[generated_at]" has a null value in JSON.');
        assert(json.containsKey(r'ingredients'), 'Required key "AiSyncSnapshotDTO[ingredients]" is missing from JSON.');
        assert(json.containsKey(r'inventory_positions'), 'Required key "AiSyncSnapshotDTO[inventory_positions]" is missing from JSON.');
        assert(json.containsKey(r'price_history'), 'Required key "AiSyncSnapshotDTO[price_history]" is missing from JSON.');
        assert(json.containsKey(r'recent_purchases'), 'Required key "AiSyncSnapshotDTO[recent_purchases]" is missing from JSON.');
        assert(json.containsKey(r'recipes'), 'Required key "AiSyncSnapshotDTO[recipes]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "AiSyncSnapshotDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "AiSyncSnapshotDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "AiSyncSnapshotDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "AiSyncSnapshotDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'sales_daily'), 'Required key "AiSyncSnapshotDTO[sales_daily]" is missing from JSON.');
        assert(json.containsKey(r'supplier_products'), 'Required key "AiSyncSnapshotDTO[supplier_products]" is missing from JSON.');
        assert(json.containsKey(r'suppliers'), 'Required key "AiSyncSnapshotDTO[suppliers]" is missing from JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "AiSyncSnapshotDTO[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "AiSyncSnapshotDTO[timezone]" has a null value in JSON.');
        return true;
      }());

      return AiSyncSnapshotDTO(
        currency: mapValueOfType<String>(json, r'currency')!,
        cursor: mapValueOfType<String>(json, r'cursor')!,
        generatedAt: mapDateTime(json, r'generated_at', r'')!,
        ingredients: IngredientDTO.listFromJson(json[r'ingredients']),
        inventoryPositions: InventoryPositionDTO.listFromJson(json[r'inventory_positions']),
        priceHistory: PriceHistoryDTO.listFromJson(json[r'price_history']),
        recentPurchases: PurchaseRecordDTO.listFromJson(json[r'recent_purchases']),
        recipes: RecipeDTO.listFromJson(json[r'recipes']),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        salesDaily: json[r'sales_daily'] is Iterable
            ? (json[r'sales_daily'] as Iterable).cast<Object>().toList(growable: false)
            : const [],
        supplierProducts: SupplierProductDTO.listFromJson(json[r'supplier_products']),
        suppliers: SupplierDTO.listFromJson(json[r'suppliers']),
        timezone: mapValueOfType<String>(json, r'timezone')!,
      );
    }
    return null;
  }

  static List<AiSyncSnapshotDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiSyncSnapshotDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiSyncSnapshotDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiSyncSnapshotDTO> mapFromJson(dynamic json) {
    final map = <String, AiSyncSnapshotDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiSyncSnapshotDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiSyncSnapshotDTO-objects as value to a dart map
  static Map<String, List<AiSyncSnapshotDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiSyncSnapshotDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiSyncSnapshotDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'currency',
    'cursor',
    'generated_at',
    'ingredients',
    'inventory_positions',
    'price_history',
    'recent_purchases',
    'recipes',
    'restaurant_id',
    'restaurant_name',
    'sales_daily',
    'supplier_products',
    'suppliers',
    'timezone',
  };
}

