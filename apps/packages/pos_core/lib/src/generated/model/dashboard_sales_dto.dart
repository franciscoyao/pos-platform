//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class DashboardSalesDTO {
  /// Returns a new [DashboardSalesDTO] instance.
  DashboardSalesDTO({
    required this.paidBills,
    required this.paymentsCents,
    required this.refundsCents,
    required this.totalCents,
    required this.vatCents,
  });

  int paidBills;

  int paymentsCents;

  int refundsCents;

  int totalCents;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DashboardSalesDTO &&
    other.paidBills == paidBills &&
    other.paymentsCents == paymentsCents &&
    other.refundsCents == refundsCents &&
    other.totalCents == totalCents &&
    other.vatCents == vatCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (paidBills.hashCode) +
    (paymentsCents.hashCode) +
    (refundsCents.hashCode) +
    (totalCents.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'DashboardSalesDTO[paidBills=$paidBills, paymentsCents=$paymentsCents, refundsCents=$refundsCents, totalCents=$totalCents, vatCents=$vatCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'paid_bills'] = this.paidBills;
      json[r'payments_cents'] = this.paymentsCents;
      json[r'refunds_cents'] = this.refundsCents;
      json[r'total_cents'] = this.totalCents;
      json[r'vat_cents'] = this.vatCents;
    return json;
  }

  /// Returns a new [DashboardSalesDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DashboardSalesDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'paid_bills'), 'Required key "DashboardSalesDTO[paid_bills]" is missing from JSON.');
        assert(json[r'paid_bills'] != null, 'Required key "DashboardSalesDTO[paid_bills]" has a null value in JSON.');
        assert(json.containsKey(r'payments_cents'), 'Required key "DashboardSalesDTO[payments_cents]" is missing from JSON.');
        assert(json[r'payments_cents'] != null, 'Required key "DashboardSalesDTO[payments_cents]" has a null value in JSON.');
        assert(json.containsKey(r'refunds_cents'), 'Required key "DashboardSalesDTO[refunds_cents]" is missing from JSON.');
        assert(json[r'refunds_cents'] != null, 'Required key "DashboardSalesDTO[refunds_cents]" has a null value in JSON.');
        assert(json.containsKey(r'total_cents'), 'Required key "DashboardSalesDTO[total_cents]" is missing from JSON.');
        assert(json[r'total_cents'] != null, 'Required key "DashboardSalesDTO[total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "DashboardSalesDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "DashboardSalesDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return DashboardSalesDTO(
        paidBills: mapValueOfType<int>(json, r'paid_bills')!,
        paymentsCents: mapValueOfType<int>(json, r'payments_cents')!,
        refundsCents: mapValueOfType<int>(json, r'refunds_cents')!,
        totalCents: mapValueOfType<int>(json, r'total_cents')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
      );
    }
    return null;
  }

  static List<DashboardSalesDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DashboardSalesDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DashboardSalesDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DashboardSalesDTO> mapFromJson(dynamic json) {
    final map = <String, DashboardSalesDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DashboardSalesDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DashboardSalesDTO-objects as value to a dart map
  static Map<String, List<DashboardSalesDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DashboardSalesDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DashboardSalesDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'paid_bills',
    'payments_cents',
    'refunds_cents',
    'total_cents',
    'vat_cents',
  };
}

