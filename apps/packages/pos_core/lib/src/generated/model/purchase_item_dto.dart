//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PurchaseItemDTO {
  /// Returns a new [PurchaseItemDTO] instance.
  PurchaseItemDTO({
    required this.baseQuantity,
    required this.description,
    required this.discountBps,
    required this.id,
    required this.ingredientId,
    required this.ingredientName,
    required this.lineTotalCents,
    required this.packCount,
    required this.packSize,
    required this.packUnit,
    required this.supplierProductId,
    required this.unitPriceCents,
    required this.vatCents,
    required this.vatRateBps,
  });

  String baseQuantity;

  String description;

  int discountBps;

  String id;

  String ingredientId;

  String ingredientName;

  int lineTotalCents;

  String packCount;

  String packSize;

  String packUnit;

  String? supplierProductId;

  int unitPriceCents;

  int vatCents;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PurchaseItemDTO &&
    other.baseQuantity == baseQuantity &&
    other.description == description &&
    other.discountBps == discountBps &&
    other.id == id &&
    other.ingredientId == ingredientId &&
    other.ingredientName == ingredientName &&
    other.lineTotalCents == lineTotalCents &&
    other.packCount == packCount &&
    other.packSize == packSize &&
    other.packUnit == packUnit &&
    other.supplierProductId == supplierProductId &&
    other.unitPriceCents == unitPriceCents &&
    other.vatCents == vatCents &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (baseQuantity.hashCode) +
    (description.hashCode) +
    (discountBps.hashCode) +
    (id.hashCode) +
    (ingredientId.hashCode) +
    (ingredientName.hashCode) +
    (lineTotalCents.hashCode) +
    (packCount.hashCode) +
    (packSize.hashCode) +
    (packUnit.hashCode) +
    (supplierProductId == null ? 0 : supplierProductId!.hashCode) +
    (unitPriceCents.hashCode) +
    (vatCents.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'PurchaseItemDTO[baseQuantity=$baseQuantity, description=$description, discountBps=$discountBps, id=$id, ingredientId=$ingredientId, ingredientName=$ingredientName, lineTotalCents=$lineTotalCents, packCount=$packCount, packSize=$packSize, packUnit=$packUnit, supplierProductId=$supplierProductId, unitPriceCents=$unitPriceCents, vatCents=$vatCents, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'base_quantity'] = this.baseQuantity;
      json[r'description'] = this.description;
      json[r'discount_bps'] = this.discountBps;
      json[r'id'] = this.id;
      json[r'ingredient_id'] = this.ingredientId;
      json[r'ingredient_name'] = this.ingredientName;
      json[r'line_total_cents'] = this.lineTotalCents;
      json[r'pack_count'] = this.packCount;
      json[r'pack_size'] = this.packSize;
      json[r'pack_unit'] = this.packUnit;
    if (this.supplierProductId != null) {
      json[r'supplier_product_id'] = this.supplierProductId;
    } else {
      json[r'supplier_product_id'] = null;
    }
      json[r'unit_price_cents'] = this.unitPriceCents;
      json[r'vat_cents'] = this.vatCents;
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [PurchaseItemDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PurchaseItemDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_quantity'), 'Required key "PurchaseItemDTO[base_quantity]" is missing from JSON.');
        assert(json[r'base_quantity'] != null, 'Required key "PurchaseItemDTO[base_quantity]" has a null value in JSON.');
        assert(json.containsKey(r'description'), 'Required key "PurchaseItemDTO[description]" is missing from JSON.');
        assert(json[r'description'] != null, 'Required key "PurchaseItemDTO[description]" has a null value in JSON.');
        assert(json.containsKey(r'discount_bps'), 'Required key "PurchaseItemDTO[discount_bps]" is missing from JSON.');
        assert(json[r'discount_bps'] != null, 'Required key "PurchaseItemDTO[discount_bps]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PurchaseItemDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PurchaseItemDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "PurchaseItemDTO[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "PurchaseItemDTO[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_name'), 'Required key "PurchaseItemDTO[ingredient_name]" is missing from JSON.');
        assert(json[r'ingredient_name'] != null, 'Required key "PurchaseItemDTO[ingredient_name]" has a null value in JSON.');
        assert(json.containsKey(r'line_total_cents'), 'Required key "PurchaseItemDTO[line_total_cents]" is missing from JSON.');
        assert(json[r'line_total_cents'] != null, 'Required key "PurchaseItemDTO[line_total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'pack_count'), 'Required key "PurchaseItemDTO[pack_count]" is missing from JSON.');
        assert(json[r'pack_count'] != null, 'Required key "PurchaseItemDTO[pack_count]" has a null value in JSON.');
        assert(json.containsKey(r'pack_size'), 'Required key "PurchaseItemDTO[pack_size]" is missing from JSON.');
        assert(json[r'pack_size'] != null, 'Required key "PurchaseItemDTO[pack_size]" has a null value in JSON.');
        assert(json.containsKey(r'pack_unit'), 'Required key "PurchaseItemDTO[pack_unit]" is missing from JSON.');
        assert(json[r'pack_unit'] != null, 'Required key "PurchaseItemDTO[pack_unit]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_product_id'), 'Required key "PurchaseItemDTO[supplier_product_id]" is missing from JSON.');
        assert(json.containsKey(r'unit_price_cents'), 'Required key "PurchaseItemDTO[unit_price_cents]" is missing from JSON.');
        assert(json[r'unit_price_cents'] != null, 'Required key "PurchaseItemDTO[unit_price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "PurchaseItemDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "PurchaseItemDTO[vat_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "PurchaseItemDTO[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "PurchaseItemDTO[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return PurchaseItemDTO(
        baseQuantity: mapValueOfType<String>(json, r'base_quantity')!,
        description: mapValueOfType<String>(json, r'description')!,
        discountBps: mapValueOfType<int>(json, r'discount_bps')!,
        id: mapValueOfType<String>(json, r'id')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        ingredientName: mapValueOfType<String>(json, r'ingredient_name')!,
        lineTotalCents: mapValueOfType<int>(json, r'line_total_cents')!,
        packCount: mapValueOfType<String>(json, r'pack_count')!,
        packSize: mapValueOfType<String>(json, r'pack_size')!,
        packUnit: mapValueOfType<String>(json, r'pack_unit')!,
        supplierProductId: mapValueOfType<String>(json, r'supplier_product_id'),
        unitPriceCents: mapValueOfType<int>(json, r'unit_price_cents')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<PurchaseItemDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PurchaseItemDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PurchaseItemDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PurchaseItemDTO> mapFromJson(dynamic json) {
    final map = <String, PurchaseItemDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PurchaseItemDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PurchaseItemDTO-objects as value to a dart map
  static Map<String, List<PurchaseItemDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PurchaseItemDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PurchaseItemDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_quantity',
    'description',
    'discount_bps',
    'id',
    'ingredient_id',
    'ingredient_name',
    'line_total_cents',
    'pack_count',
    'pack_size',
    'pack_unit',
    'supplier_product_id',
    'unit_price_cents',
    'vat_cents',
    'vat_rate_bps',
  };
}

