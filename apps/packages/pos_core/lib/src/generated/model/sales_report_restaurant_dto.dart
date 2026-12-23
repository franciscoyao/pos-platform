//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SalesReportRestaurantDTO {
  /// Returns a new [SalesReportRestaurantDTO] instance.
  SalesReportRestaurantDTO({
    required this.averageTicketCents,
    required this.discountCents,
    required this.grossSalesCents,
    required this.netReceivedCents,
    required this.netSalesCents,
    required this.paidBills,
    required this.paymentsCents,
    required this.refundsCents,
    required this.restaurantId,
    required this.restaurantName,
    required this.timezone,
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

  String restaurantId;

  String restaurantName;

  String timezone;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SalesReportRestaurantDTO &&
    other.averageTicketCents == averageTicketCents &&
    other.discountCents == discountCents &&
    other.grossSalesCents == grossSalesCents &&
    other.netReceivedCents == netReceivedCents &&
    other.netSalesCents == netSalesCents &&
    other.paidBills == paidBills &&
    other.paymentsCents == paymentsCents &&
    other.refundsCents == refundsCents &&
    other.restaurantId == restaurantId &&
    other.restaurantName == restaurantName &&
    other.timezone == timezone &&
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
    (restaurantId.hashCode) +
    (restaurantName.hashCode) +
    (timezone.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'SalesReportRestaurantDTO[averageTicketCents=$averageTicketCents, discountCents=$discountCents, grossSalesCents=$grossSalesCents, netReceivedCents=$netReceivedCents, netSalesCents=$netSalesCents, paidBills=$paidBills, paymentsCents=$paymentsCents, refundsCents=$refundsCents, restaurantId=$restaurantId, restaurantName=$restaurantName, timezone=$timezone, vatCents=$vatCents]';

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
      json[r'restaurant_id'] = this.restaurantId;
      json[r'restaurant_name'] = this.restaurantName;
      json[r'timezone'] = this.timezone;
      json[r'vat_cents'] = this.vatCents;
    return json;
  }

  /// Returns a new [SalesReportRestaurantDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SalesReportRestaurantDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'average_ticket_cents'), 'Required key "SalesReportRestaurantDTO[average_ticket_cents]" is missing from JSON.');
        assert(json[r'average_ticket_cents'] != null, 'Required key "SalesReportRestaurantDTO[average_ticket_cents]" has a null value in JSON.');
        assert(json.containsKey(r'discount_cents'), 'Required key "SalesReportRestaurantDTO[discount_cents]" is missing from JSON.');
        assert(json[r'discount_cents'] != null, 'Required key "SalesReportRestaurantDTO[discount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'gross_sales_cents'), 'Required key "SalesReportRestaurantDTO[gross_sales_cents]" is missing from JSON.');
        assert(json[r'gross_sales_cents'] != null, 'Required key "SalesReportRestaurantDTO[gross_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'net_received_cents'), 'Required key "SalesReportRestaurantDTO[net_received_cents]" is missing from JSON.');
        assert(json[r'net_received_cents'] != null, 'Required key "SalesReportRestaurantDTO[net_received_cents]" has a null value in JSON.');
        assert(json.containsKey(r'net_sales_cents'), 'Required key "SalesReportRestaurantDTO[net_sales_cents]" is missing from JSON.');
        assert(json[r'net_sales_cents'] != null, 'Required key "SalesReportRestaurantDTO[net_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'paid_bills'), 'Required key "SalesReportRestaurantDTO[paid_bills]" is missing from JSON.');
        assert(json[r'paid_bills'] != null, 'Required key "SalesReportRestaurantDTO[paid_bills]" has a null value in JSON.');
        assert(json.containsKey(r'payments_cents'), 'Required key "SalesReportRestaurantDTO[payments_cents]" is missing from JSON.');
        assert(json[r'payments_cents'] != null, 'Required key "SalesReportRestaurantDTO[payments_cents]" has a null value in JSON.');
        assert(json.containsKey(r'refunds_cents'), 'Required key "SalesReportRestaurantDTO[refunds_cents]" is missing from JSON.');
        assert(json[r'refunds_cents'] != null, 'Required key "SalesReportRestaurantDTO[refunds_cents]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "SalesReportRestaurantDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "SalesReportRestaurantDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "SalesReportRestaurantDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "SalesReportRestaurantDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "SalesReportRestaurantDTO[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "SalesReportRestaurantDTO[timezone]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "SalesReportRestaurantDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "SalesReportRestaurantDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return SalesReportRestaurantDTO(
        averageTicketCents: mapValueOfType<int>(json, r'average_ticket_cents')!,
        discountCents: mapValueOfType<int>(json, r'discount_cents')!,
        grossSalesCents: mapValueOfType<int>(json, r'gross_sales_cents')!,
        netReceivedCents: mapValueOfType<int>(json, r'net_received_cents')!,
        netSalesCents: mapValueOfType<int>(json, r'net_sales_cents')!,
        paidBills: mapValueOfType<int>(json, r'paid_bills')!,
        paymentsCents: mapValueOfType<int>(json, r'payments_cents')!,
        refundsCents: mapValueOfType<int>(json, r'refunds_cents')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
      );
    }
    return null;
  }

  static List<SalesReportRestaurantDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SalesReportRestaurantDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SalesReportRestaurantDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SalesReportRestaurantDTO> mapFromJson(dynamic json) {
    final map = <String, SalesReportRestaurantDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SalesReportRestaurantDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SalesReportRestaurantDTO-objects as value to a dart map
  static Map<String, List<SalesReportRestaurantDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SalesReportRestaurantDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SalesReportRestaurantDTO.listFromJson(entry.value, growable: growable,);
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
    'restaurant_id',
    'restaurant_name',
    'timezone',
    'vat_cents',
  };
}

