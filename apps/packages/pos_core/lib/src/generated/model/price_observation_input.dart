//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PriceObservationInput {
  /// Returns a new [PriceObservationInput] instance.
  PriceObservationInput({
    required this.baseQtyPerPack,
    this.currency,
    this.deliveryFeeCents,
    this.discountBps,
    required this.idempotencyKey,
    required this.ingredientId,
    this.observedAt,
    required this.packSize,
    required this.packUnit,
    required this.priceCents,
    this.sourceRef,
    this.sourceType,
    required this.supplierId,
    this.supplierProductId,
    required this.vatRateBps,
  });

  String baseQtyPerPack;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? currency;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? deliveryFeeCents;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? discountBps;

  String idempotencyKey;

  String ingredientId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? observedAt;

  String packSize;

  String packUnit;

  int priceCents;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sourceRef;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sourceType;

  String supplierId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? supplierProductId;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PriceObservationInput &&
    other.baseQtyPerPack == baseQtyPerPack &&
    other.currency == currency &&
    other.deliveryFeeCents == deliveryFeeCents &&
    other.discountBps == discountBps &&
    other.idempotencyKey == idempotencyKey &&
    other.ingredientId == ingredientId &&
    other.observedAt == observedAt &&
    other.packSize == packSize &&
    other.packUnit == packUnit &&
    other.priceCents == priceCents &&
    other.sourceRef == sourceRef &&
    other.sourceType == sourceType &&
    other.supplierId == supplierId &&
    other.supplierProductId == supplierProductId &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (baseQtyPerPack.hashCode) +
    (currency == null ? 0 : currency!.hashCode) +
    (deliveryFeeCents == null ? 0 : deliveryFeeCents!.hashCode) +
    (discountBps == null ? 0 : discountBps!.hashCode) +
    (idempotencyKey.hashCode) +
    (ingredientId.hashCode) +
    (observedAt == null ? 0 : observedAt!.hashCode) +
    (packSize.hashCode) +
    (packUnit.hashCode) +
    (priceCents.hashCode) +
    (sourceRef == null ? 0 : sourceRef!.hashCode) +
    (sourceType == null ? 0 : sourceType!.hashCode) +
    (supplierId.hashCode) +
    (supplierProductId == null ? 0 : supplierProductId!.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'PriceObservationInput[baseQtyPerPack=$baseQtyPerPack, currency=$currency, deliveryFeeCents=$deliveryFeeCents, discountBps=$discountBps, idempotencyKey=$idempotencyKey, ingredientId=$ingredientId, observedAt=$observedAt, packSize=$packSize, packUnit=$packUnit, priceCents=$priceCents, sourceRef=$sourceRef, sourceType=$sourceType, supplierId=$supplierId, supplierProductId=$supplierProductId, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'base_qty_per_pack'] = this.baseQtyPerPack;
    if (this.currency != null) {
      json[r'currency'] = this.currency;
    } else {
      json[r'currency'] = null;
    }
    if (this.deliveryFeeCents != null) {
      json[r'delivery_fee_cents'] = this.deliveryFeeCents;
    } else {
      json[r'delivery_fee_cents'] = null;
    }
    if (this.discountBps != null) {
      json[r'discount_bps'] = this.discountBps;
    } else {
      json[r'discount_bps'] = null;
    }
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'ingredient_id'] = this.ingredientId;
    if (this.observedAt != null) {
      json[r'observed_at'] = this.observedAt!.toUtc().toIso8601String();
    } else {
      json[r'observed_at'] = null;
    }
      json[r'pack_size'] = this.packSize;
      json[r'pack_unit'] = this.packUnit;
      json[r'price_cents'] = this.priceCents;
    if (this.sourceRef != null) {
      json[r'source_ref'] = this.sourceRef;
    } else {
      json[r'source_ref'] = null;
    }
    if (this.sourceType != null) {
      json[r'source_type'] = this.sourceType;
    } else {
      json[r'source_type'] = null;
    }
      json[r'supplier_id'] = this.supplierId;
    if (this.supplierProductId != null) {
      json[r'supplier_product_id'] = this.supplierProductId;
    } else {
      json[r'supplier_product_id'] = null;
    }
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [PriceObservationInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PriceObservationInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_qty_per_pack'), 'Required key "PriceObservationInput[base_qty_per_pack]" is missing from JSON.');
        assert(json[r'base_qty_per_pack'] != null, 'Required key "PriceObservationInput[base_qty_per_pack]" has a null value in JSON.');
        assert(json.containsKey(r'idempotency_key'), 'Required key "PriceObservationInput[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "PriceObservationInput[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "PriceObservationInput[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "PriceObservationInput[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'pack_size'), 'Required key "PriceObservationInput[pack_size]" is missing from JSON.');
        assert(json[r'pack_size'] != null, 'Required key "PriceObservationInput[pack_size]" has a null value in JSON.');
        assert(json.containsKey(r'pack_unit'), 'Required key "PriceObservationInput[pack_unit]" is missing from JSON.');
        assert(json[r'pack_unit'] != null, 'Required key "PriceObservationInput[pack_unit]" has a null value in JSON.');
        assert(json.containsKey(r'price_cents'), 'Required key "PriceObservationInput[price_cents]" is missing from JSON.');
        assert(json[r'price_cents'] != null, 'Required key "PriceObservationInput[price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_id'), 'Required key "PriceObservationInput[supplier_id]" is missing from JSON.');
        assert(json[r'supplier_id'] != null, 'Required key "PriceObservationInput[supplier_id]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "PriceObservationInput[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "PriceObservationInput[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return PriceObservationInput(
        baseQtyPerPack: mapValueOfType<String>(json, r'base_qty_per_pack')!,
        currency: mapValueOfType<String>(json, r'currency'),
        deliveryFeeCents: mapValueOfType<int>(json, r'delivery_fee_cents'),
        discountBps: mapValueOfType<int>(json, r'discount_bps'),
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        observedAt: mapDateTime(json, r'observed_at', r''),
        packSize: mapValueOfType<String>(json, r'pack_size')!,
        packUnit: mapValueOfType<String>(json, r'pack_unit')!,
        priceCents: mapValueOfType<int>(json, r'price_cents')!,
        sourceRef: mapValueOfType<String>(json, r'source_ref'),
        sourceType: mapValueOfType<String>(json, r'source_type'),
        supplierId: mapValueOfType<String>(json, r'supplier_id')!,
        supplierProductId: mapValueOfType<String>(json, r'supplier_product_id'),
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<PriceObservationInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PriceObservationInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PriceObservationInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PriceObservationInput> mapFromJson(dynamic json) {
    final map = <String, PriceObservationInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PriceObservationInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PriceObservationInput-objects as value to a dart map
  static Map<String, List<PriceObservationInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PriceObservationInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PriceObservationInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_qty_per_pack',
    'idempotency_key',
    'ingredient_id',
    'pack_size',
    'pack_unit',
    'price_cents',
    'supplier_id',
    'vat_rate_bps',
  };
}

