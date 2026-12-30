//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PurchaseCreateInput {
  /// Returns a new [PurchaseCreateInput] instance.
  PurchaseCreateInput({
    this.currency,
    this.deliveredAt,
    this.deliveryFeeCents,
    required this.idempotencyKey,
    this.invoiceReference,
    this.items = const [],
    this.notes,
    this.orderedAt,
    this.sourceDocumentHash,
    this.status,
    required this.supplierId,
  });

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
  DateTime? deliveredAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? deliveryFeeCents;

  String idempotencyKey;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? invoiceReference;

  List<PurchaseItemInput>? items;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? notes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? orderedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sourceDocumentHash;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? status;

  String supplierId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PurchaseCreateInput &&
    other.currency == currency &&
    other.deliveredAt == deliveredAt &&
    other.deliveryFeeCents == deliveryFeeCents &&
    other.idempotencyKey == idempotencyKey &&
    other.invoiceReference == invoiceReference &&
    _deepEquality.equals(other.items, items) &&
    other.notes == notes &&
    other.orderedAt == orderedAt &&
    other.sourceDocumentHash == sourceDocumentHash &&
    other.status == status &&
    other.supplierId == supplierId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (currency == null ? 0 : currency!.hashCode) +
    (deliveredAt == null ? 0 : deliveredAt!.hashCode) +
    (deliveryFeeCents == null ? 0 : deliveryFeeCents!.hashCode) +
    (idempotencyKey.hashCode) +
    (invoiceReference == null ? 0 : invoiceReference!.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (orderedAt == null ? 0 : orderedAt!.hashCode) +
    (sourceDocumentHash == null ? 0 : sourceDocumentHash!.hashCode) +
    (status == null ? 0 : status!.hashCode) +
    (supplierId.hashCode);

  @override
  String toString() => 'PurchaseCreateInput[currency=$currency, deliveredAt=$deliveredAt, deliveryFeeCents=$deliveryFeeCents, idempotencyKey=$idempotencyKey, invoiceReference=$invoiceReference, items=$items, notes=$notes, orderedAt=$orderedAt, sourceDocumentHash=$sourceDocumentHash, status=$status, supplierId=$supplierId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.currency != null) {
      json[r'currency'] = this.currency;
    } else {
      json[r'currency'] = null;
    }
    if (this.deliveredAt != null) {
      json[r'delivered_at'] = this.deliveredAt!.toUtc().toIso8601String();
    } else {
      json[r'delivered_at'] = null;
    }
    if (this.deliveryFeeCents != null) {
      json[r'delivery_fee_cents'] = this.deliveryFeeCents;
    } else {
      json[r'delivery_fee_cents'] = null;
    }
      json[r'idempotency_key'] = this.idempotencyKey;
    if (this.invoiceReference != null) {
      json[r'invoice_reference'] = this.invoiceReference;
    } else {
      json[r'invoice_reference'] = null;
    }
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
    if (this.orderedAt != null) {
      json[r'ordered_at'] = this.orderedAt!.toUtc().toIso8601String();
    } else {
      json[r'ordered_at'] = null;
    }
    if (this.sourceDocumentHash != null) {
      json[r'source_document_hash'] = this.sourceDocumentHash;
    } else {
      json[r'source_document_hash'] = null;
    }
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
      json[r'supplier_id'] = this.supplierId;
    return json;
  }

  /// Returns a new [PurchaseCreateInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PurchaseCreateInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'idempotency_key'), 'Required key "PurchaseCreateInput[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "PurchaseCreateInput[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "PurchaseCreateInput[items]" is missing from JSON.');
        assert(json.containsKey(r'supplier_id'), 'Required key "PurchaseCreateInput[supplier_id]" is missing from JSON.');
        assert(json[r'supplier_id'] != null, 'Required key "PurchaseCreateInput[supplier_id]" has a null value in JSON.');
        return true;
      }());

      return PurchaseCreateInput(
        currency: mapValueOfType<String>(json, r'currency'),
        deliveredAt: mapDateTime(json, r'delivered_at', r''),
        deliveryFeeCents: mapValueOfType<int>(json, r'delivery_fee_cents'),
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        invoiceReference: mapValueOfType<String>(json, r'invoice_reference'),
        items: PurchaseItemInput.listFromJson(json[r'items']),
        notes: mapValueOfType<String>(json, r'notes'),
        orderedAt: mapDateTime(json, r'ordered_at', r''),
        sourceDocumentHash: mapValueOfType<String>(json, r'source_document_hash'),
        status: mapValueOfType<String>(json, r'status'),
        supplierId: mapValueOfType<String>(json, r'supplier_id')!,
      );
    }
    return null;
  }

  static List<PurchaseCreateInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PurchaseCreateInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PurchaseCreateInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PurchaseCreateInput> mapFromJson(dynamic json) {
    final map = <String, PurchaseCreateInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PurchaseCreateInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PurchaseCreateInput-objects as value to a dart map
  static Map<String, List<PurchaseCreateInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PurchaseCreateInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PurchaseCreateInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'idempotency_key',
    'items',
    'supplier_id',
  };
}

