//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SalesReportDayDTO {
  /// Returns a new [SalesReportDayDTO] instance.
  SalesReportDayDTO({
    required this.date,
    required this.discountCents,
    required this.grossSalesCents,
    required this.netReceivedCents,
    required this.netSalesCents,
    required this.paidBills,
    required this.paymentsCents,
    required this.refundsCents,
    required this.vatCents,
  });

  String date;

  int discountCents;

  int grossSalesCents;

  int netReceivedCents;

  int netSalesCents;

  int paidBills;

  int paymentsCents;

  int refundsCents;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SalesReportDayDTO &&
    other.date == date &&
    other.discountCents == discountCents &&
    other.grossSalesCents == grossSalesCents &&
    other.netReceivedCents == netReceivedCents &&
    other.netSalesCents == netSalesCents &&
    other.paidBills == paidBills &&
    other.paymentsCents == paymentsCents &&
    other.refundsCents == refundsCents &&
    other.vatCents == vatCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (date.hashCode) +
    (discountCents.hashCode) +
    (grossSalesCents.hashCode) +
    (netReceivedCents.hashCode) +
    (netSalesCents.hashCode) +
    (paidBills.hashCode) +
    (paymentsCents.hashCode) +
    (refundsCents.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'SalesReportDayDTO[date=$date, discountCents=$discountCents, grossSalesCents=$grossSalesCents, netReceivedCents=$netReceivedCents, netSalesCents=$netSalesCents, paidBills=$paidBills, paymentsCents=$paymentsCents, refundsCents=$refundsCents, vatCents=$vatCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'date'] = this.date;
      json[r'discount_cents'] = this.discountCents;
      json[r'gross_sales_cents'] = this.grossSalesCents;
      json[r'net_received_cents'] = this.netReceivedCents;
      json[r'net_sales_cents'] = this.netSalesCents;
      json[r'paid_bills'] = this.paidBills;
      json[r'payments_cents'] = this.paymentsCents;
      json[r'refunds_cents'] = this.refundsCents;
      json[r'vat_cents'] = this.vatCents;
    return json;
  }

  /// Returns a new [SalesReportDayDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SalesReportDayDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'date'), 'Required key "SalesReportDayDTO[date]" is missing from JSON.');
        assert(json[r'date'] != null, 'Required key "SalesReportDayDTO[date]" has a null value in JSON.');
        assert(json.containsKey(r'discount_cents'), 'Required key "SalesReportDayDTO[discount_cents]" is missing from JSON.');
        assert(json[r'discount_cents'] != null, 'Required key "SalesReportDayDTO[discount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'gross_sales_cents'), 'Required key "SalesReportDayDTO[gross_sales_cents]" is missing from JSON.');
        assert(json[r'gross_sales_cents'] != null, 'Required key "SalesReportDayDTO[gross_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'net_received_cents'), 'Required key "SalesReportDayDTO[net_received_cents]" is missing from JSON.');
        assert(json[r'net_received_cents'] != null, 'Required key "SalesReportDayDTO[net_received_cents]" has a null value in JSON.');
        assert(json.containsKey(r'net_sales_cents'), 'Required key "SalesReportDayDTO[net_sales_cents]" is missing from JSON.');
        assert(json[r'net_sales_cents'] != null, 'Required key "SalesReportDayDTO[net_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'paid_bills'), 'Required key "SalesReportDayDTO[paid_bills]" is missing from JSON.');
        assert(json[r'paid_bills'] != null, 'Required key "SalesReportDayDTO[paid_bills]" has a null value in JSON.');
        assert(json.containsKey(r'payments_cents'), 'Required key "SalesReportDayDTO[payments_cents]" is missing from JSON.');
        assert(json[r'payments_cents'] != null, 'Required key "SalesReportDayDTO[payments_cents]" has a null value in JSON.');
        assert(json.containsKey(r'refunds_cents'), 'Required key "SalesReportDayDTO[refunds_cents]" is missing from JSON.');
        assert(json[r'refunds_cents'] != null, 'Required key "SalesReportDayDTO[refunds_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "SalesReportDayDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "SalesReportDayDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return SalesReportDayDTO(
        date: mapValueOfType<String>(json, r'date')!,
        discountCents: mapValueOfType<int>(json, r'discount_cents')!,
        grossSalesCents: mapValueOfType<int>(json, r'gross_sales_cents')!,
        netReceivedCents: mapValueOfType<int>(json, r'net_received_cents')!,
        netSalesCents: mapValueOfType<int>(json, r'net_sales_cents')!,
        paidBills: mapValueOfType<int>(json, r'paid_bills')!,
        paymentsCents: mapValueOfType<int>(json, r'payments_cents')!,
        refundsCents: mapValueOfType<int>(json, r'refunds_cents')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
      );
    }
    return null;
  }

  static List<SalesReportDayDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SalesReportDayDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SalesReportDayDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SalesReportDayDTO> mapFromJson(dynamic json) {
    final map = <String, SalesReportDayDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SalesReportDayDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SalesReportDayDTO-objects as value to a dart map
  static Map<String, List<SalesReportDayDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SalesReportDayDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SalesReportDayDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'date',
    'discount_cents',
    'gross_sales_cents',
    'net_received_cents',
    'net_sales_cents',
    'paid_bills',
    'payments_cents',
    'refunds_cents',
    'vat_cents',
  };
}

