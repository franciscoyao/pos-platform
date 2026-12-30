//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SupplierProductDTO {
  /// Returns a new [SupplierProductDTO] instance.
  SupplierProductDTO({
    required this.active,
    required this.baseQtyPerPack,
    required this.catalogProductId,
    required this.createdAt,
    required this.description,
    required this.discountBps,
    required this.id,
    required this.ingredientId,
    this.ingredientName,
    required this.packSize,
    required this.packUnit,
    required this.restaurantId,
    required this.specGrade,
    required this.storageState,
    required this.supplierId,
    this.supplierName,
    required this.supplierSku,
    required this.updatedAt,
    required this.vatRateBps,
    required this.yieldBpsOverride,
  });

  bool active;

  String baseQtyPerPack;

  String? catalogProductId;

  DateTime createdAt;

  String description;

  int discountBps;

  String id;

  String? ingredientId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ingredientName;

  String packSize;

  String packUnit;

  String restaurantId;

  String specGrade;

  String storageState;

  String supplierId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? supplierName;

  String supplierSku;

  DateTime updatedAt;

  int vatRateBps;

  int? yieldBpsOverride;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SupplierProductDTO &&
    other.active == active &&
    other.baseQtyPerPack == baseQtyPerPack &&
    other.catalogProductId == catalogProductId &&
    other.createdAt == createdAt &&
    other.description == description &&
    other.discountBps == discountBps &&
    other.id == id &&
    other.ingredientId == ingredientId &&
    other.ingredientName == ingredientName &&
    other.packSize == packSize &&
    other.packUnit == packUnit &&
    other.restaurantId == restaurantId &&
    other.specGrade == specGrade &&
    other.storageState == storageState &&
    other.supplierId == supplierId &&
    other.supplierName == supplierName &&
    other.supplierSku == supplierSku &&
    other.updatedAt == updatedAt &&
    other.vatRateBps == vatRateBps &&
    other.yieldBpsOverride == yieldBpsOverride;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (baseQtyPerPack.hashCode) +
    (catalogProductId == null ? 0 : catalogProductId!.hashCode) +
    (createdAt.hashCode) +
    (description.hashCode) +
    (discountBps.hashCode) +
    (id.hashCode) +
    (ingredientId == null ? 0 : ingredientId!.hashCode) +
    (ingredientName == null ? 0 : ingredientName!.hashCode) +
    (packSize.hashCode) +
    (packUnit.hashCode) +
    (restaurantId.hashCode) +
    (specGrade.hashCode) +
    (storageState.hashCode) +
    (supplierId.hashCode) +
    (supplierName == null ? 0 : supplierName!.hashCode) +
    (supplierSku.hashCode) +
    (updatedAt.hashCode) +
    (vatRateBps.hashCode) +
    (yieldBpsOverride == null ? 0 : yieldBpsOverride!.hashCode);

  @override
  String toString() => 'SupplierProductDTO[active=$active, baseQtyPerPack=$baseQtyPerPack, catalogProductId=$catalogProductId, createdAt=$createdAt, description=$description, discountBps=$discountBps, id=$id, ingredientId=$ingredientId, ingredientName=$ingredientName, packSize=$packSize, packUnit=$packUnit, restaurantId=$restaurantId, specGrade=$specGrade, storageState=$storageState, supplierId=$supplierId, supplierName=$supplierName, supplierSku=$supplierSku, updatedAt=$updatedAt, vatRateBps=$vatRateBps, yieldBpsOverride=$yieldBpsOverride]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
      json[r'base_qty_per_pack'] = this.baseQtyPerPack;
    if (this.catalogProductId != null) {
      json[r'catalog_product_id'] = this.catalogProductId;
    } else {
      json[r'catalog_product_id'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'description'] = this.description;
      json[r'discount_bps'] = this.discountBps;
      json[r'id'] = this.id;
    if (this.ingredientId != null) {
      json[r'ingredient_id'] = this.ingredientId;
    } else {
      json[r'ingredient_id'] = null;
    }
    if (this.ingredientName != null) {
      json[r'ingredient_name'] = this.ingredientName;
    } else {
      json[r'ingredient_name'] = null;
    }
      json[r'pack_size'] = this.packSize;
      json[r'pack_unit'] = this.packUnit;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'spec_grade'] = this.specGrade;
      json[r'storage_state'] = this.storageState;
      json[r'supplier_id'] = this.supplierId;
    if (this.supplierName != null) {
      json[r'supplier_name'] = this.supplierName;
    } else {
      json[r'supplier_name'] = null;
    }
      json[r'supplier_sku'] = this.supplierSku;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'vat_rate_bps'] = this.vatRateBps;
    if (this.yieldBpsOverride != null) {
      json[r'yield_bps_override'] = this.yieldBpsOverride;
    } else {
      json[r'yield_bps_override'] = null;
    }
    return json;
  }

  /// Returns a new [SupplierProductDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SupplierProductDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "SupplierProductDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "SupplierProductDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'base_qty_per_pack'), 'Required key "SupplierProductDTO[base_qty_per_pack]" is missing from JSON.');
        assert(json[r'base_qty_per_pack'] != null, 'Required key "SupplierProductDTO[base_qty_per_pack]" has a null value in JSON.');
        assert(json.containsKey(r'catalog_product_id'), 'Required key "SupplierProductDTO[catalog_product_id]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "SupplierProductDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "SupplierProductDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'description'), 'Required key "SupplierProductDTO[description]" is missing from JSON.');
        assert(json[r'description'] != null, 'Required key "SupplierProductDTO[description]" has a null value in JSON.');
        assert(json.containsKey(r'discount_bps'), 'Required key "SupplierProductDTO[discount_bps]" is missing from JSON.');
        assert(json[r'discount_bps'] != null, 'Required key "SupplierProductDTO[discount_bps]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "SupplierProductDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "SupplierProductDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "SupplierProductDTO[ingredient_id]" is missing from JSON.');
        assert(json.containsKey(r'pack_size'), 'Required key "SupplierProductDTO[pack_size]" is missing from JSON.');
        assert(json[r'pack_size'] != null, 'Required key "SupplierProductDTO[pack_size]" has a null value in JSON.');
        assert(json.containsKey(r'pack_unit'), 'Required key "SupplierProductDTO[pack_unit]" is missing from JSON.');
        assert(json[r'pack_unit'] != null, 'Required key "SupplierProductDTO[pack_unit]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "SupplierProductDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "SupplierProductDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'spec_grade'), 'Required key "SupplierProductDTO[spec_grade]" is missing from JSON.');
        assert(json[r'spec_grade'] != null, 'Required key "SupplierProductDTO[spec_grade]" has a null value in JSON.');
        assert(json.containsKey(r'storage_state'), 'Required key "SupplierProductDTO[storage_state]" is missing from JSON.');
        assert(json[r'storage_state'] != null, 'Required key "SupplierProductDTO[storage_state]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_id'), 'Required key "SupplierProductDTO[supplier_id]" is missing from JSON.');
        assert(json[r'supplier_id'] != null, 'Required key "SupplierProductDTO[supplier_id]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_sku'), 'Required key "SupplierProductDTO[supplier_sku]" is missing from JSON.');
        assert(json[r'supplier_sku'] != null, 'Required key "SupplierProductDTO[supplier_sku]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "SupplierProductDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "SupplierProductDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "SupplierProductDTO[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "SupplierProductDTO[vat_rate_bps]" has a null value in JSON.');
        assert(json.containsKey(r'yield_bps_override'), 'Required key "SupplierProductDTO[yield_bps_override]" is missing from JSON.');
        return true;
      }());

      return SupplierProductDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        baseQtyPerPack: mapValueOfType<String>(json, r'base_qty_per_pack')!,
        catalogProductId: mapValueOfType<String>(json, r'catalog_product_id'),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        description: mapValueOfType<String>(json, r'description')!,
        discountBps: mapValueOfType<int>(json, r'discount_bps')!,
        id: mapValueOfType<String>(json, r'id')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id'),
        ingredientName: mapValueOfType<String>(json, r'ingredient_name'),
        packSize: mapValueOfType<String>(json, r'pack_size')!,
        packUnit: mapValueOfType<String>(json, r'pack_unit')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        specGrade: mapValueOfType<String>(json, r'spec_grade')!,
        storageState: mapValueOfType<String>(json, r'storage_state')!,
        supplierId: mapValueOfType<String>(json, r'supplier_id')!,
        supplierName: mapValueOfType<String>(json, r'supplier_name'),
        supplierSku: mapValueOfType<String>(json, r'supplier_sku')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
        yieldBpsOverride: mapValueOfType<int>(json, r'yield_bps_override'),
      );
    }
    return null;
  }

  static List<SupplierProductDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SupplierProductDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SupplierProductDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SupplierProductDTO> mapFromJson(dynamic json) {
    final map = <String, SupplierProductDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SupplierProductDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SupplierProductDTO-objects as value to a dart map
  static Map<String, List<SupplierProductDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SupplierProductDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SupplierProductDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'base_qty_per_pack',
    'catalog_product_id',
    'created_at',
    'description',
    'discount_bps',
    'id',
    'ingredient_id',
    'pack_size',
    'pack_unit',
    'restaurant_id',
    'spec_grade',
    'storage_state',
    'supplier_id',
    'supplier_sku',
    'updated_at',
    'vat_rate_bps',
    'yield_bps_override',
  };
}

