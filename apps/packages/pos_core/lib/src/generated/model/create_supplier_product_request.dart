//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CreateSupplierProductRequest {
  /// Returns a new [CreateSupplierProductRequest] instance.
  CreateSupplierProductRequest({
    this.active,
    required this.baseQtyPerPack,
    this.catalogProductId,
    required this.description,
    this.discountBps,
    this.ingredientId,
    required this.packSize,
    required this.packUnit,
    this.specGrade,
    this.storageState,
    required this.supplierId,
    this.supplierSku,
    required this.vatRateBps,
    this.yieldBpsOverride,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? active;

  String baseQtyPerPack;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? catalogProductId;

  String description;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? discountBps;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ingredientId;

  String packSize;

  String packUnit;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? specGrade;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? storageState;

  String supplierId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? supplierSku;

  int vatRateBps;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? yieldBpsOverride;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateSupplierProductRequest &&
    other.active == active &&
    other.baseQtyPerPack == baseQtyPerPack &&
    other.catalogProductId == catalogProductId &&
    other.description == description &&
    other.discountBps == discountBps &&
    other.ingredientId == ingredientId &&
    other.packSize == packSize &&
    other.packUnit == packUnit &&
    other.specGrade == specGrade &&
    other.storageState == storageState &&
    other.supplierId == supplierId &&
    other.supplierSku == supplierSku &&
    other.vatRateBps == vatRateBps &&
    other.yieldBpsOverride == yieldBpsOverride;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active == null ? 0 : active!.hashCode) +
    (baseQtyPerPack.hashCode) +
    (catalogProductId == null ? 0 : catalogProductId!.hashCode) +
    (description.hashCode) +
    (discountBps == null ? 0 : discountBps!.hashCode) +
    (ingredientId == null ? 0 : ingredientId!.hashCode) +
    (packSize.hashCode) +
    (packUnit.hashCode) +
    (specGrade == null ? 0 : specGrade!.hashCode) +
    (storageState == null ? 0 : storageState!.hashCode) +
    (supplierId.hashCode) +
    (supplierSku == null ? 0 : supplierSku!.hashCode) +
    (vatRateBps.hashCode) +
    (yieldBpsOverride == null ? 0 : yieldBpsOverride!.hashCode);

  @override
  String toString() => 'CreateSupplierProductRequest[active=$active, baseQtyPerPack=$baseQtyPerPack, catalogProductId=$catalogProductId, description=$description, discountBps=$discountBps, ingredientId=$ingredientId, packSize=$packSize, packUnit=$packUnit, specGrade=$specGrade, storageState=$storageState, supplierId=$supplierId, supplierSku=$supplierSku, vatRateBps=$vatRateBps, yieldBpsOverride=$yieldBpsOverride]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.active != null) {
      json[r'active'] = this.active;
    } else {
      json[r'active'] = null;
    }
      json[r'base_qty_per_pack'] = this.baseQtyPerPack;
    if (this.catalogProductId != null) {
      json[r'catalog_product_id'] = this.catalogProductId;
    } else {
      json[r'catalog_product_id'] = null;
    }
      json[r'description'] = this.description;
    if (this.discountBps != null) {
      json[r'discount_bps'] = this.discountBps;
    } else {
      json[r'discount_bps'] = null;
    }
    if (this.ingredientId != null) {
      json[r'ingredient_id'] = this.ingredientId;
    } else {
      json[r'ingredient_id'] = null;
    }
      json[r'pack_size'] = this.packSize;
      json[r'pack_unit'] = this.packUnit;
    if (this.specGrade != null) {
      json[r'spec_grade'] = this.specGrade;
    } else {
      json[r'spec_grade'] = null;
    }
    if (this.storageState != null) {
      json[r'storage_state'] = this.storageState;
    } else {
      json[r'storage_state'] = null;
    }
      json[r'supplier_id'] = this.supplierId;
    if (this.supplierSku != null) {
      json[r'supplier_sku'] = this.supplierSku;
    } else {
      json[r'supplier_sku'] = null;
    }
      json[r'vat_rate_bps'] = this.vatRateBps;
    if (this.yieldBpsOverride != null) {
      json[r'yield_bps_override'] = this.yieldBpsOverride;
    } else {
      json[r'yield_bps_override'] = null;
    }
    return json;
  }

  /// Returns a new [CreateSupplierProductRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateSupplierProductRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_qty_per_pack'), 'Required key "CreateSupplierProductRequest[base_qty_per_pack]" is missing from JSON.');
        assert(json[r'base_qty_per_pack'] != null, 'Required key "CreateSupplierProductRequest[base_qty_per_pack]" has a null value in JSON.');
        assert(json.containsKey(r'description'), 'Required key "CreateSupplierProductRequest[description]" is missing from JSON.');
        assert(json[r'description'] != null, 'Required key "CreateSupplierProductRequest[description]" has a null value in JSON.');
        assert(json.containsKey(r'pack_size'), 'Required key "CreateSupplierProductRequest[pack_size]" is missing from JSON.');
        assert(json[r'pack_size'] != null, 'Required key "CreateSupplierProductRequest[pack_size]" has a null value in JSON.');
        assert(json.containsKey(r'pack_unit'), 'Required key "CreateSupplierProductRequest[pack_unit]" is missing from JSON.');
        assert(json[r'pack_unit'] != null, 'Required key "CreateSupplierProductRequest[pack_unit]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_id'), 'Required key "CreateSupplierProductRequest[supplier_id]" is missing from JSON.');
        assert(json[r'supplier_id'] != null, 'Required key "CreateSupplierProductRequest[supplier_id]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "CreateSupplierProductRequest[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "CreateSupplierProductRequest[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return CreateSupplierProductRequest(
        active: mapValueOfType<bool>(json, r'active'),
        baseQtyPerPack: mapValueOfType<String>(json, r'base_qty_per_pack')!,
        catalogProductId: mapValueOfType<String>(json, r'catalog_product_id'),
        description: mapValueOfType<String>(json, r'description')!,
        discountBps: mapValueOfType<int>(json, r'discount_bps'),
        ingredientId: mapValueOfType<String>(json, r'ingredient_id'),
        packSize: mapValueOfType<String>(json, r'pack_size')!,
        packUnit: mapValueOfType<String>(json, r'pack_unit')!,
        specGrade: mapValueOfType<String>(json, r'spec_grade'),
        storageState: mapValueOfType<String>(json, r'storage_state'),
        supplierId: mapValueOfType<String>(json, r'supplier_id')!,
        supplierSku: mapValueOfType<String>(json, r'supplier_sku'),
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
        yieldBpsOverride: mapValueOfType<int>(json, r'yield_bps_override'),
      );
    }
    return null;
  }

  static List<CreateSupplierProductRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateSupplierProductRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateSupplierProductRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateSupplierProductRequest> mapFromJson(dynamic json) {
    final map = <String, CreateSupplierProductRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateSupplierProductRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateSupplierProductRequest-objects as value to a dart map
  static Map<String, List<CreateSupplierProductRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateSupplierProductRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateSupplierProductRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_qty_per_pack',
    'description',
    'pack_size',
    'pack_unit',
    'supplier_id',
    'vat_rate_bps',
  };
}

