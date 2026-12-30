//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PriceHistoryDTO {
  /// Returns a new [PriceHistoryDTO] instance.
  PriceHistoryDTO({
    required this.baseQtyPerPack,
    this.baseUnit,
    required this.currency,
    required this.deliveryFeeCents,
    required this.discountBps,
    required this.id,
    required this.idempotencyKey,
    required this.ingredientId,
    this.ingredientName,
    required this.observedAt,
    required this.packSize,
    required this.packUnit,
    required this.priceCents,
    required this.restaurantId,
    required this.sourceRef,
    required this.sourceType,
    required this.supplierId,
    this.supplierName,
    required this.supplierProductId,
    required this.vatRateBps,
  });

  String baseQtyPerPack;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? baseUnit;

  String currency;

  int deliveryFeeCents;

  int discountBps;

  String id;

  String idempotencyKey;

  String ingredientId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ingredientName;

  DateTime observedAt;

  String packSize;

  String packUnit;

  int priceCents;

  String restaurantId;

  String sourceRef;

  String sourceType;

  String supplierId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? supplierName;

  String? supplierProductId;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PriceHistoryDTO &&
    other.baseQtyPerPack == baseQtyPerPack &&
    other.baseUnit == baseUnit &&
    other.currency == currency &&
    other.deliveryFeeCents == deliveryFeeCents &&
    other.discountBps == discountBps &&
    other.id == id &&
    other.idempotencyKey == idempotencyKey &&
    other.ingredientId == ingredientId &&
    other.ingredientName == ingredientName &&
    other.observedAt == observedAt &&
    other.packSize == packSize &&
    other.packUnit == packUnit &&
    other.priceCents == priceCents &&
    other.restaurantId == restaurantId &&
    other.sourceRef == sourceRef &&
    other.sourceType == sourceType &&
    other.supplierId == supplierId &&
    other.supplierName == supplierName &&
    other.supplierProductId == supplierProductId &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (baseQtyPerPack.hashCode) +
    (baseUnit == null ? 0 : baseUnit!.hashCode) +
    (currency.hashCode) +
    (deliveryFeeCents.hashCode) +
    (discountBps.hashCode) +
    (id.hashCode) +
    (idempotencyKey.hashCode) +
    (ingredientId.hashCode) +
    (ingredientName == null ? 0 : ingredientName!.hashCode) +
    (observedAt.hashCode) +
    (packSize.hashCode) +
    (packUnit.hashCode) +
    (priceCents.hashCode) +
    (restaurantId.hashCode) +
    (sourceRef.hashCode) +
    (sourceType.hashCode) +
    (supplierId.hashCode) +
    (supplierName == null ? 0 : supplierName!.hashCode) +
    (supplierProductId == null ? 0 : supplierProductId!.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'PriceHistoryDTO[baseQtyPerPack=$baseQtyPerPack, baseUnit=$baseUnit, currency=$currency, deliveryFeeCents=$deliveryFeeCents, discountBps=$discountBps, id=$id, idempotencyKey=$idempotencyKey, ingredientId=$ingredientId, ingredientName=$ingredientName, observedAt=$observedAt, packSize=$packSize, packUnit=$packUnit, priceCents=$priceCents, restaurantId=$restaurantId, sourceRef=$sourceRef, sourceType=$sourceType, supplierId=$supplierId, supplierName=$supplierName, supplierProductId=$supplierProductId, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'base_qty_per_pack'] = this.baseQtyPerPack;
    if (this.baseUnit != null) {
      json[r'base_unit'] = this.baseUnit;
    } else {
      json[r'base_unit'] = null;
    }
      json[r'currency'] = this.currency;
      json[r'delivery_fee_cents'] = this.deliveryFeeCents;
      json[r'discount_bps'] = this.discountBps;
      json[r'id'] = this.id;
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'ingredient_id'] = this.ingredientId;
    if (this.ingredientName != null) {
      json[r'ingredient_name'] = this.ingredientName;
    } else {
      json[r'ingredient_name'] = null;
    }
      json[r'observed_at'] = this.observedAt.toUtc().toIso8601String();
      json[r'pack_size'] = this.packSize;
      json[r'pack_unit'] = this.packUnit;
      json[r'price_cents'] = this.priceCents;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'source_ref'] = this.sourceRef;
      json[r'source_type'] = this.sourceType;
      json[r'supplier_id'] = this.supplierId;
    if (this.supplierName != null) {
      json[r'supplier_name'] = this.supplierName;
    } else {
      json[r'supplier_name'] = null;
    }
    if (this.supplierProductId != null) {
      json[r'supplier_product_id'] = this.supplierProductId;
    } else {
      json[r'supplier_product_id'] = null;
    }
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [PriceHistoryDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PriceHistoryDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_qty_per_pack'), 'Required key "PriceHistoryDTO[base_qty_per_pack]" is missing from JSON.');
        assert(json[r'base_qty_per_pack'] != null, 'Required key "PriceHistoryDTO[base_qty_per_pack]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "PriceHistoryDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "PriceHistoryDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'delivery_fee_cents'), 'Required key "PriceHistoryDTO[delivery_fee_cents]" is missing from JSON.');
        assert(json[r'delivery_fee_cents'] != null, 'Required key "PriceHistoryDTO[delivery_fee_cents]" has a null value in JSON.');
        assert(json.containsKey(r'discount_bps'), 'Required key "PriceHistoryDTO[discount_bps]" is missing from JSON.');
        assert(json[r'discount_bps'] != null, 'Required key "PriceHistoryDTO[discount_bps]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PriceHistoryDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PriceHistoryDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'idempotency_key'), 'Required key "PriceHistoryDTO[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "PriceHistoryDTO[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "PriceHistoryDTO[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "PriceHistoryDTO[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'observed_at'), 'Required key "PriceHistoryDTO[observed_at]" is missing from JSON.');
        assert(json[r'observed_at'] != null, 'Required key "PriceHistoryDTO[observed_at]" has a null value in JSON.');
        assert(json.containsKey(r'pack_size'), 'Required key "PriceHistoryDTO[pack_size]" is missing from JSON.');
        assert(json[r'pack_size'] != null, 'Required key "PriceHistoryDTO[pack_size]" has a null value in JSON.');
        assert(json.containsKey(r'pack_unit'), 'Required key "PriceHistoryDTO[pack_unit]" is missing from JSON.');
        assert(json[r'pack_unit'] != null, 'Required key "PriceHistoryDTO[pack_unit]" has a null value in JSON.');
        assert(json.containsKey(r'price_cents'), 'Required key "PriceHistoryDTO[price_cents]" is missing from JSON.');
        assert(json[r'price_cents'] != null, 'Required key "PriceHistoryDTO[price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "PriceHistoryDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "PriceHistoryDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'source_ref'), 'Required key "PriceHistoryDTO[source_ref]" is missing from JSON.');
        assert(json[r'source_ref'] != null, 'Required key "PriceHistoryDTO[source_ref]" has a null value in JSON.');
        assert(json.containsKey(r'source_type'), 'Required key "PriceHistoryDTO[source_type]" is missing from JSON.');
        assert(json[r'source_type'] != null, 'Required key "PriceHistoryDTO[source_type]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_id'), 'Required key "PriceHistoryDTO[supplier_id]" is missing from JSON.');
        assert(json[r'supplier_id'] != null, 'Required key "PriceHistoryDTO[supplier_id]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_product_id'), 'Required key "PriceHistoryDTO[supplier_product_id]" is missing from JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "PriceHistoryDTO[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "PriceHistoryDTO[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return PriceHistoryDTO(
        baseQtyPerPack: mapValueOfType<String>(json, r'base_qty_per_pack')!,
        baseUnit: mapValueOfType<String>(json, r'base_unit'),
        currency: mapValueOfType<String>(json, r'currency')!,
        deliveryFeeCents: mapValueOfType<int>(json, r'delivery_fee_cents')!,
        discountBps: mapValueOfType<int>(json, r'discount_bps')!,
        id: mapValueOfType<String>(json, r'id')!,
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        ingredientName: mapValueOfType<String>(json, r'ingredient_name'),
        observedAt: mapDateTime(json, r'observed_at', r'')!,
        packSize: mapValueOfType<String>(json, r'pack_size')!,
        packUnit: mapValueOfType<String>(json, r'pack_unit')!,
        priceCents: mapValueOfType<int>(json, r'price_cents')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        sourceRef: mapValueOfType<String>(json, r'source_ref')!,
        sourceType: mapValueOfType<String>(json, r'source_type')!,
        supplierId: mapValueOfType<String>(json, r'supplier_id')!,
        supplierName: mapValueOfType<String>(json, r'supplier_name'),
        supplierProductId: mapValueOfType<String>(json, r'supplier_product_id'),
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<PriceHistoryDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PriceHistoryDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PriceHistoryDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PriceHistoryDTO> mapFromJson(dynamic json) {
    final map = <String, PriceHistoryDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PriceHistoryDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PriceHistoryDTO-objects as value to a dart map
  static Map<String, List<PriceHistoryDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PriceHistoryDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PriceHistoryDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_qty_per_pack',
    'currency',
    'delivery_fee_cents',
    'discount_bps',
    'id',
    'idempotency_key',
    'ingredient_id',
    'observed_at',
    'pack_size',
    'pack_unit',
    'price_cents',
    'restaurant_id',
    'source_ref',
    'source_type',
    'supplier_id',
    'supplier_product_id',
    'vat_rate_bps',
  };
}

