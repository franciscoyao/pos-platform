//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PurchaseRecordDTO {
  /// Returns a new [PurchaseRecordDTO] instance.
  PurchaseRecordDTO({
    required this.createdAt,
    required this.currency,
    required this.deliveredAt,
    required this.deliveryFeeCents,
    required this.discountCents,
    required this.id,
    required this.idempotencyKey,
    required this.invoiceReference,
    this.items = const [],
    required this.notes,
    required this.orderedAt,
    required this.restaurantId,
    required this.sourceDocumentHash,
    required this.status,
    required this.subtotalCents,
    required this.supplierId,
    required this.supplierName,
    required this.totalCents,
    required this.vatCents,
  });

  DateTime createdAt;

  String currency;

  DateTime? deliveredAt;

  int deliveryFeeCents;

  int discountCents;

  String id;

  String idempotencyKey;

  String invoiceReference;

  List<PurchaseItemDTO>? items;

  String notes;

  DateTime? orderedAt;

  String restaurantId;

  String sourceDocumentHash;

  String status;

  int subtotalCents;

  String supplierId;

  String supplierName;

  int totalCents;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PurchaseRecordDTO &&
    other.createdAt == createdAt &&
    other.currency == currency &&
    other.deliveredAt == deliveredAt &&
    other.deliveryFeeCents == deliveryFeeCents &&
    other.discountCents == discountCents &&
    other.id == id &&
    other.idempotencyKey == idempotencyKey &&
    other.invoiceReference == invoiceReference &&
    _deepEquality.equals(other.items, items) &&
    other.notes == notes &&
    other.orderedAt == orderedAt &&
    other.restaurantId == restaurantId &&
    other.sourceDocumentHash == sourceDocumentHash &&
    other.status == status &&
    other.subtotalCents == subtotalCents &&
    other.supplierId == supplierId &&
    other.supplierName == supplierName &&
    other.totalCents == totalCents &&
    other.vatCents == vatCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (currency.hashCode) +
    (deliveredAt == null ? 0 : deliveredAt!.hashCode) +
    (deliveryFeeCents.hashCode) +
    (discountCents.hashCode) +
    (id.hashCode) +
    (idempotencyKey.hashCode) +
    (invoiceReference.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (notes.hashCode) +
    (orderedAt == null ? 0 : orderedAt!.hashCode) +
    (restaurantId.hashCode) +
    (sourceDocumentHash.hashCode) +
    (status.hashCode) +
    (subtotalCents.hashCode) +
    (supplierId.hashCode) +
    (supplierName.hashCode) +
    (totalCents.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'PurchaseRecordDTO[createdAt=$createdAt, currency=$currency, deliveredAt=$deliveredAt, deliveryFeeCents=$deliveryFeeCents, discountCents=$discountCents, id=$id, idempotencyKey=$idempotencyKey, invoiceReference=$invoiceReference, items=$items, notes=$notes, orderedAt=$orderedAt, restaurantId=$restaurantId, sourceDocumentHash=$sourceDocumentHash, status=$status, subtotalCents=$subtotalCents, supplierId=$supplierId, supplierName=$supplierName, totalCents=$totalCents, vatCents=$vatCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'currency'] = this.currency;
    if (this.deliveredAt != null) {
      json[r'delivered_at'] = this.deliveredAt!.toUtc().toIso8601String();
    } else {
      json[r'delivered_at'] = null;
    }
      json[r'delivery_fee_cents'] = this.deliveryFeeCents;
      json[r'discount_cents'] = this.discountCents;
      json[r'id'] = this.id;
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'invoice_reference'] = this.invoiceReference;
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'notes'] = this.notes;
    if (this.orderedAt != null) {
      json[r'ordered_at'] = this.orderedAt!.toUtc().toIso8601String();
    } else {
      json[r'ordered_at'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'source_document_hash'] = this.sourceDocumentHash;
      json[r'status'] = this.status;
      json[r'subtotal_cents'] = this.subtotalCents;
      json[r'supplier_id'] = this.supplierId;
      json[r'supplier_name'] = this.supplierName;
      json[r'total_cents'] = this.totalCents;
      json[r'vat_cents'] = this.vatCents;
    return json;
  }

  /// Returns a new [PurchaseRecordDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PurchaseRecordDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "PurchaseRecordDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "PurchaseRecordDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "PurchaseRecordDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "PurchaseRecordDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'delivered_at'), 'Required key "PurchaseRecordDTO[delivered_at]" is missing from JSON.');
        assert(json.containsKey(r'delivery_fee_cents'), 'Required key "PurchaseRecordDTO[delivery_fee_cents]" is missing from JSON.');
        assert(json[r'delivery_fee_cents'] != null, 'Required key "PurchaseRecordDTO[delivery_fee_cents]" has a null value in JSON.');
        assert(json.containsKey(r'discount_cents'), 'Required key "PurchaseRecordDTO[discount_cents]" is missing from JSON.');
        assert(json[r'discount_cents'] != null, 'Required key "PurchaseRecordDTO[discount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PurchaseRecordDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PurchaseRecordDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'idempotency_key'), 'Required key "PurchaseRecordDTO[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "PurchaseRecordDTO[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'invoice_reference'), 'Required key "PurchaseRecordDTO[invoice_reference]" is missing from JSON.');
        assert(json[r'invoice_reference'] != null, 'Required key "PurchaseRecordDTO[invoice_reference]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "PurchaseRecordDTO[items]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "PurchaseRecordDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "PurchaseRecordDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'ordered_at'), 'Required key "PurchaseRecordDTO[ordered_at]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "PurchaseRecordDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "PurchaseRecordDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'source_document_hash'), 'Required key "PurchaseRecordDTO[source_document_hash]" is missing from JSON.');
        assert(json[r'source_document_hash'] != null, 'Required key "PurchaseRecordDTO[source_document_hash]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "PurchaseRecordDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "PurchaseRecordDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'subtotal_cents'), 'Required key "PurchaseRecordDTO[subtotal_cents]" is missing from JSON.');
        assert(json[r'subtotal_cents'] != null, 'Required key "PurchaseRecordDTO[subtotal_cents]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_id'), 'Required key "PurchaseRecordDTO[supplier_id]" is missing from JSON.');
        assert(json[r'supplier_id'] != null, 'Required key "PurchaseRecordDTO[supplier_id]" has a null value in JSON.');
        assert(json.containsKey(r'supplier_name'), 'Required key "PurchaseRecordDTO[supplier_name]" is missing from JSON.');
        assert(json[r'supplier_name'] != null, 'Required key "PurchaseRecordDTO[supplier_name]" has a null value in JSON.');
        assert(json.containsKey(r'total_cents'), 'Required key "PurchaseRecordDTO[total_cents]" is missing from JSON.');
        assert(json[r'total_cents'] != null, 'Required key "PurchaseRecordDTO[total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "PurchaseRecordDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "PurchaseRecordDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return PurchaseRecordDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        deliveredAt: mapDateTime(json, r'delivered_at', r''),
        deliveryFeeCents: mapValueOfType<int>(json, r'delivery_fee_cents')!,
        discountCents: mapValueOfType<int>(json, r'discount_cents')!,
        id: mapValueOfType<String>(json, r'id')!,
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        invoiceReference: mapValueOfType<String>(json, r'invoice_reference')!,
        items: PurchaseItemDTO.listFromJson(json[r'items']),
        notes: mapValueOfType<String>(json, r'notes')!,
        orderedAt: mapDateTime(json, r'ordered_at', r''),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        sourceDocumentHash: mapValueOfType<String>(json, r'source_document_hash')!,
        status: mapValueOfType<String>(json, r'status')!,
        subtotalCents: mapValueOfType<int>(json, r'subtotal_cents')!,
        supplierId: mapValueOfType<String>(json, r'supplier_id')!,
        supplierName: mapValueOfType<String>(json, r'supplier_name')!,
        totalCents: mapValueOfType<int>(json, r'total_cents')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
      );
    }
    return null;
  }

  static List<PurchaseRecordDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PurchaseRecordDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PurchaseRecordDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PurchaseRecordDTO> mapFromJson(dynamic json) {
    final map = <String, PurchaseRecordDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PurchaseRecordDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PurchaseRecordDTO-objects as value to a dart map
  static Map<String, List<PurchaseRecordDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PurchaseRecordDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PurchaseRecordDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'currency',
    'delivered_at',
    'delivery_fee_cents',
    'discount_cents',
    'id',
    'idempotency_key',
    'invoice_reference',
    'items',
    'notes',
    'ordered_at',
    'restaurant_id',
    'source_document_hash',
    'status',
    'subtotal_cents',
    'supplier_id',
    'supplier_name',
    'total_cents',
    'vat_cents',
  };
}

