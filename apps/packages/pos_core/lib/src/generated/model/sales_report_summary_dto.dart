//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SalesReportSummaryDTO {
  /// Returns a new [SalesReportSummaryDTO] instance.
  SalesReportSummaryDTO({
    required this.averageTicketCents,
    required this.discountCents,
    required this.grossSalesCents,
    required this.netReceivedCents,
    required this.netSalesCents,
    required this.paidBills,
    required this.paymentsCents,
    required this.refundsCents,
    required this.vatCents,
  });

  int averageTicketCents;

  int discountCents;

  int grossSalesCents;

  int netReceivedCents;

  int netSalesCents;

  int paidBills;

  int paymentsCents;

  int refundsCents;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SalesReportSummaryDTO &&
    other.averageTicketCents == averageTicketCents &&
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
    (averageTicketCents.hashCode) +
    (discountCents.hashCode) +
    (grossSalesCents.hashCode) +
    (netReceivedCents.hashCode) +
    (netSalesCents.hashCode) +
    (paidBills.hashCode) +
    (paymentsCents.hashCode) +
    (refundsCents.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'SalesReportSummaryDTO[averageTicketCents=$averageTicketCents, discountCents=$discountCents, grossSalesCents=$grossSalesCents, netReceivedCents=$netReceivedCents, netSalesCents=$netSalesCents, paidBills=$paidBills, paymentsCents=$paymentsCents, refundsCents=$refundsCents, vatCents=$vatCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'average_ticket_cents'] = this.averageTicketCents;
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

  /// Returns a new [SalesReportSummaryDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SalesReportSummaryDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'average_ticket_cents'), 'Required key "SalesReportSummaryDTO[average_ticket_cents]" is missing from JSON.');
        assert(json[r'average_ticket_cents'] != null, 'Required key "SalesReportSummaryDTO[average_ticket_cents]" has a null value in JSON.');
        assert(json.containsKey(r'discount_cents'), 'Required key "SalesReportSummaryDTO[discount_cents]" is missing from JSON.');
        assert(json[r'discount_cents'] != null, 'Required key "SalesReportSummaryDTO[discount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'gross_sales_cents'), 'Required key "SalesReportSummaryDTO[gross_sales_cents]" is missing from JSON.');
        assert(json[r'gross_sales_cents'] != null, 'Required key "SalesReportSummaryDTO[gross_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'net_received_cents'), 'Required key "SalesReportSummaryDTO[net_received_cents]" is missing from JSON.');
        assert(json[r'net_received_cents'] != null, 'Required key "SalesReportSummaryDTO[net_received_cents]" has a null value in JSON.');
        assert(json.containsKey(r'net_sales_cents'), 'Required key "SalesReportSummaryDTO[net_sales_cents]" is missing from JSON.');
        assert(json[r'net_sales_cents'] != null, 'Required key "SalesReportSummaryDTO[net_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'paid_bills'), 'Required key "SalesReportSummaryDTO[paid_bills]" is missing from JSON.');
        assert(json[r'paid_bills'] != null, 'Required key "SalesReportSummaryDTO[paid_bills]" has a null value in JSON.');
        assert(json.containsKey(r'payments_cents'), 'Required key "SalesReportSummaryDTO[payments_cents]" is missing from JSON.');
        assert(json[r'payments_cents'] != null, 'Required key "SalesReportSummaryDTO[payments_cents]" has a null value in JSON.');
        assert(json.containsKey(r'refunds_cents'), 'Required key "SalesReportSummaryDTO[refunds_cents]" is missing from JSON.');
        assert(json[r'refunds_cents'] != null, 'Required key "SalesReportSummaryDTO[refunds_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "SalesReportSummaryDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "SalesReportSummaryDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return SalesReportSummaryDTO(
        averageTicketCents: mapValueOfType<int>(json, r'average_ticket_cents')!,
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

  static List<SalesReportSummaryDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SalesReportSummaryDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SalesReportSummaryDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SalesReportSummaryDTO> mapFromJson(dynamic json) {
    final map = <String, SalesReportSummaryDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SalesReportSummaryDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SalesReportSummaryDTO-objects as value to a dart map
  static Map<String, List<SalesReportSummaryDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SalesReportSummaryDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SalesReportSummaryDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'average_ticket_cents',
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

