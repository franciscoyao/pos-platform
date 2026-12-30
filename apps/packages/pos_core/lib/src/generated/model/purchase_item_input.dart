//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PurchaseItemInput {
  /// Returns a new [PurchaseItemInput] instance.
  PurchaseItemInput({
    required this.baseQuantity,
    this.description,
    this.discountBps,
    required this.ingredientId,
    required this.packCount,
    required this.packSize,
    required this.packUnit,
    this.supplierProductId,
    required this.unitPriceCents,
    required this.vatRateBps,
  });

  String baseQuantity;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? description;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? discountBps;

  String ingredientId;

  String packCount;

  String packSize;

  String packUnit;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? supplierProductId;

  int unitPriceCents;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PurchaseItemInput &&
    other.baseQuantity == baseQuantity &&
    other.description == description &&
    other.discountBps == discountBps &&
    other.ingredientId == ingredientId &&
    other.packCount == packCount &&
    other.packSize == packSize &&
    other.packUnit == packUnit &&
    other.supplierProductId == supplierProductId &&
    other.unitPriceCents == unitPriceCents &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (baseQuantity.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (discountBps == null ? 0 : discountBps!.hashCode) +
    (ingredientId.hashCode) +
    (packCount.hashCode) +
    (packSize.hashCode) +
    (packUnit.hashCode) +
    (supplierProductId == null ? 0 : supplierProductId!.hashCode) +
    (unitPriceCents.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'PurchaseItemInput[baseQuantity=$baseQuantity, description=$description, discountBps=$discountBps, ingredientId=$ingredientId, packCount=$packCount, packSize=$packSize, packUnit=$packUnit, supplierProductId=$supplierProductId, unitPriceCents=$unitPriceCents, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'base_quantity'] = this.baseQuantity;
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
    if (this.discountBps != null) {
      json[r'discount_bps'] = this.discountBps;
    } else {
      json[r'discount_bps'] = null;
    }
      json[r'ingredient_id'] = this.ingredientId;
      json[r'pack_count'] = this.packCount;
      json[r'pack_size'] = this.packSize;
      json[r'pack_unit'] = this.packUnit;
    if (this.supplierProductId != null) {
      json[r'supplier_product_id'] = this.supplierProductId;
    } else {
      json[r'supplier_product_id'] = null;
    }
      json[r'unit_price_cents'] = this.unitPriceCents;
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [PurchaseItemInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PurchaseItemInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_quantity'), 'Required key "PurchaseItemInput[base_quantity]" is missing from JSON.');
        assert(json[r'base_quantity'] != null, 'Required key "PurchaseItemInput[base_quantity]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "PurchaseItemInput[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "PurchaseItemInput[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'pack_count'), 'Required key "PurchaseItemInput[pack_count]" is missing from JSON.');
        assert(json[r'pack_count'] != null, 'Required key "PurchaseItemInput[pack_count]" has a null value in JSON.');
        assert(json.containsKey(r'pack_size'), 'Required key "PurchaseItemInput[pack_size]" is missing from JSON.');
        assert(json[r'pack_size'] != null, 'Required key "PurchaseItemInput[pack_size]" has a null value in JSON.');
        assert(json.containsKey(r'pack_unit'), 'Required key "PurchaseItemInput[pack_unit]" is missing from JSON.');
        assert(json[r'pack_unit'] != null, 'Required key "PurchaseItemInput[pack_unit]" has a null value in JSON.');
        assert(json.containsKey(r'unit_price_cents'), 'Required key "PurchaseItemInput[unit_price_cents]" is missing from JSON.');
        assert(json[r'unit_price_cents'] != null, 'Required key "PurchaseItemInput[unit_price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "PurchaseItemInput[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "PurchaseItemInput[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return PurchaseItemInput(
        baseQuantity: mapValueOfType<String>(json, r'base_quantity')!,
        description: mapValueOfType<String>(json, r'description'),
        discountBps: mapValueOfType<int>(json, r'discount_bps'),
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        packCount: mapValueOfType<String>(json, r'pack_count')!,
        packSize: mapValueOfType<String>(json, r'pack_size')!,
        packUnit: mapValueOfType<String>(json, r'pack_unit')!,
        supplierProductId: mapValueOfType<String>(json, r'supplier_product_id'),
        unitPriceCents: mapValueOfType<int>(json, r'unit_price_cents')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<PurchaseItemInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PurchaseItemInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PurchaseItemInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PurchaseItemInput> mapFromJson(dynamic json) {
    final map = <String, PurchaseItemInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PurchaseItemInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PurchaseItemInput-objects as value to a dart map
  static Map<String, List<PurchaseItemInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PurchaseItemInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PurchaseItemInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_quantity',
    'ingredient_id',
    'pack_count',
    'pack_size',
    'pack_unit',
    'unit_price_cents',
    'vat_rate_bps',
  };
}

