//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReceiptDTO {
  /// Returns a new [ReceiptDTO] instance.
  ReceiptDTO({
    required this.address,
    required this.billId,
    required this.disclaimer,
    required this.discountCents,
    required this.email,
    required this.fiscalStatus,
    required this.issuedAt,
    this.items = const [],
    required this.nonFiscal,
    required this.orderType,
    required this.paidCents,
    this.payments = const [],
    required this.phone,
    required this.pickupNumber,
    required this.restaurantName,
    required this.subtotalCents,
    required this.tableLabel,
    required this.totalCents,
    this.vatBreakdown = const [],
    required this.vatCents,
  });

  String address;

  String billId;

  String disclaimer;

  int discountCents;

  String email;

  String fiscalStatus;

  DateTime issuedAt;

  List<ReceiptItemDTO>? items;

  bool nonFiscal;

  String orderType;

  int paidCents;

  List<PaymentDTO>? payments;

  String phone;

  int? pickupNumber;

  String restaurantName;

  int subtotalCents;

  String tableLabel;

  int totalCents;

  List<VatLineDTO>? vatBreakdown;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReceiptDTO &&
    other.address == address &&
    other.billId == billId &&
    other.disclaimer == disclaimer &&
    other.discountCents == discountCents &&
    other.email == email &&
    other.fiscalStatus == fiscalStatus &&
    other.issuedAt == issuedAt &&
    _deepEquality.equals(other.items, items) &&
    other.nonFiscal == nonFiscal &&
    other.orderType == orderType &&
    other.paidCents == paidCents &&
    _deepEquality.equals(other.payments, payments) &&
    other.phone == phone &&
    other.pickupNumber == pickupNumber &&
    other.restaurantName == restaurantName &&
    other.subtotalCents == subtotalCents &&
    other.tableLabel == tableLabel &&
    other.totalCents == totalCents &&
    _deepEquality.equals(other.vatBreakdown, vatBreakdown) &&
    other.vatCents == vatCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (address.hashCode) +
    (billId.hashCode) +
    (disclaimer.hashCode) +
    (discountCents.hashCode) +
    (email.hashCode) +
    (fiscalStatus.hashCode) +
    (issuedAt.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (nonFiscal.hashCode) +
    (orderType.hashCode) +
    (paidCents.hashCode) +
    (payments == null ? 0 : payments!.hashCode) +
    (phone.hashCode) +
    (pickupNumber == null ? 0 : pickupNumber!.hashCode) +
    (restaurantName.hashCode) +
    (subtotalCents.hashCode) +
    (tableLabel.hashCode) +
    (totalCents.hashCode) +
    (vatBreakdown == null ? 0 : vatBreakdown!.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'ReceiptDTO[address=$address, billId=$billId, disclaimer=$disclaimer, discountCents=$discountCents, email=$email, fiscalStatus=$fiscalStatus, issuedAt=$issuedAt, items=$items, nonFiscal=$nonFiscal, orderType=$orderType, paidCents=$paidCents, payments=$payments, phone=$phone, pickupNumber=$pickupNumber, restaurantName=$restaurantName, subtotalCents=$subtotalCents, tableLabel=$tableLabel, totalCents=$totalCents, vatBreakdown=$vatBreakdown, vatCents=$vatCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'address'] = this.address;
      json[r'bill_id'] = this.billId;
      json[r'disclaimer'] = this.disclaimer;
      json[r'discount_cents'] = this.discountCents;
      json[r'email'] = this.email;
      json[r'fiscal_status'] = this.fiscalStatus;
      json[r'issued_at'] = this.issuedAt.toUtc().toIso8601String();
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'non_fiscal'] = this.nonFiscal;
      json[r'order_type'] = this.orderType;
      json[r'paid_cents'] = this.paidCents;
    if (this.payments != null) {
      json[r'payments'] = this.payments;
    } else {
      json[r'payments'] = null;
    }
      json[r'phone'] = this.phone;
    if (this.pickupNumber != null) {
      json[r'pickup_number'] = this.pickupNumber;
    } else {
      json[r'pickup_number'] = null;
    }
      json[r'restaurant_name'] = this.restaurantName;
      json[r'subtotal_cents'] = this.subtotalCents;
      json[r'table_label'] = this.tableLabel;
      json[r'total_cents'] = this.totalCents;
    if (this.vatBreakdown != null) {
      json[r'vat_breakdown'] = this.vatBreakdown;
    } else {
      json[r'vat_breakdown'] = null;
    }
      json[r'vat_cents'] = this.vatCents;
    return json;
  }

  /// Returns a new [ReceiptDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReceiptDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'address'), 'Required key "ReceiptDTO[address]" is missing from JSON.');
        assert(json[r'address'] != null, 'Required key "ReceiptDTO[address]" has a null value in JSON.');
        assert(json.containsKey(r'bill_id'), 'Required key "ReceiptDTO[bill_id]" is missing from JSON.');
        assert(json[r'bill_id'] != null, 'Required key "ReceiptDTO[bill_id]" has a null value in JSON.');
        assert(json.containsKey(r'disclaimer'), 'Required key "ReceiptDTO[disclaimer]" is missing from JSON.');
        assert(json[r'disclaimer'] != null, 'Required key "ReceiptDTO[disclaimer]" has a null value in JSON.');
        assert(json.containsKey(r'discount_cents'), 'Required key "ReceiptDTO[discount_cents]" is missing from JSON.');
        assert(json[r'discount_cents'] != null, 'Required key "ReceiptDTO[discount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "ReceiptDTO[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "ReceiptDTO[email]" has a null value in JSON.');
        assert(json.containsKey(r'fiscal_status'), 'Required key "ReceiptDTO[fiscal_status]" is missing from JSON.');
        assert(json[r'fiscal_status'] != null, 'Required key "ReceiptDTO[fiscal_status]" has a null value in JSON.');
        assert(json.containsKey(r'issued_at'), 'Required key "ReceiptDTO[issued_at]" is missing from JSON.');
        assert(json[r'issued_at'] != null, 'Required key "ReceiptDTO[issued_at]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "ReceiptDTO[items]" is missing from JSON.');
        assert(json.containsKey(r'non_fiscal'), 'Required key "ReceiptDTO[non_fiscal]" is missing from JSON.');
        assert(json[r'non_fiscal'] != null, 'Required key "ReceiptDTO[non_fiscal]" has a null value in JSON.');
        assert(json.containsKey(r'order_type'), 'Required key "ReceiptDTO[order_type]" is missing from JSON.');
        assert(json[r'order_type'] != null, 'Required key "ReceiptDTO[order_type]" has a null value in JSON.');
        assert(json.containsKey(r'paid_cents'), 'Required key "ReceiptDTO[paid_cents]" is missing from JSON.');
        assert(json[r'paid_cents'] != null, 'Required key "ReceiptDTO[paid_cents]" has a null value in JSON.');
        assert(json.containsKey(r'payments'), 'Required key "ReceiptDTO[payments]" is missing from JSON.');
        assert(json.containsKey(r'phone'), 'Required key "ReceiptDTO[phone]" is missing from JSON.');
        assert(json[r'phone'] != null, 'Required key "ReceiptDTO[phone]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_number'), 'Required key "ReceiptDTO[pickup_number]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "ReceiptDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "ReceiptDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'subtotal_cents'), 'Required key "ReceiptDTO[subtotal_cents]" is missing from JSON.');
        assert(json[r'subtotal_cents'] != null, 'Required key "ReceiptDTO[subtotal_cents]" has a null value in JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "ReceiptDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "ReceiptDTO[table_label]" has a null value in JSON.');
        assert(json.containsKey(r'total_cents'), 'Required key "ReceiptDTO[total_cents]" is missing from JSON.');
        assert(json[r'total_cents'] != null, 'Required key "ReceiptDTO[total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_breakdown'), 'Required key "ReceiptDTO[vat_breakdown]" is missing from JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "ReceiptDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "ReceiptDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return ReceiptDTO(
        address: mapValueOfType<String>(json, r'address')!,
        billId: mapValueOfType<String>(json, r'bill_id')!,
        disclaimer: mapValueOfType<String>(json, r'disclaimer')!,
        discountCents: mapValueOfType<int>(json, r'discount_cents')!,
        email: mapValueOfType<String>(json, r'email')!,
        fiscalStatus: mapValueOfType<String>(json, r'fiscal_status')!,
        issuedAt: mapDateTime(json, r'issued_at', r'')!,
        items: ReceiptItemDTO.listFromJson(json[r'items']),
        nonFiscal: mapValueOfType<bool>(json, r'non_fiscal')!,
        orderType: mapValueOfType<String>(json, r'order_type')!,
        paidCents: mapValueOfType<int>(json, r'paid_cents')!,
        payments: PaymentDTO.listFromJson(json[r'payments']),
        phone: mapValueOfType<String>(json, r'phone')!,
        pickupNumber: mapValueOfType<int>(json, r'pickup_number'),
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        subtotalCents: mapValueOfType<int>(json, r'subtotal_cents')!,
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
        totalCents: mapValueOfType<int>(json, r'total_cents')!,
        vatBreakdown: VatLineDTO.listFromJson(json[r'vat_breakdown']),
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
      );
    }
    return null;
  }

  static List<ReceiptDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReceiptDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReceiptDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReceiptDTO> mapFromJson(dynamic json) {
    final map = <String, ReceiptDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReceiptDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReceiptDTO-objects as value to a dart map
  static Map<String, List<ReceiptDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReceiptDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReceiptDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'address',
    'bill_id',
    'disclaimer',
    'discount_cents',
    'email',
    'fiscal_status',
    'issued_at',
    'items',
    'non_fiscal',
    'order_type',
    'paid_cents',
    'payments',
    'phone',
    'pickup_number',
    'restaurant_name',
    'subtotal_cents',
    'table_label',
    'total_cents',
    'vat_breakdown',
    'vat_cents',
  };
}

