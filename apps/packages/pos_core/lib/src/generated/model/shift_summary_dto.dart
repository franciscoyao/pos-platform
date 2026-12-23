//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ShiftSummaryDTO {
  /// Returns a new [ShiftSummaryDTO] instance.
  ShiftSummaryDTO({
    required this.cashRefundsCents,
    required this.cashSalesCents,
    required this.countedClosingCents,
    required this.differenceCents,
    required this.expectedClosingCents,
    required this.openingFloatCents,
    required this.payInCents,
    required this.payOutCents,
  });

  int cashRefundsCents;

  int cashSalesCents;

  int? countedClosingCents;

  int? differenceCents;

  int expectedClosingCents;

  int openingFloatCents;

  int payInCents;

  int payOutCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShiftSummaryDTO &&
    other.cashRefundsCents == cashRefundsCents &&
    other.cashSalesCents == cashSalesCents &&
    other.countedClosingCents == countedClosingCents &&
    other.differenceCents == differenceCents &&
    other.expectedClosingCents == expectedClosingCents &&
    other.openingFloatCents == openingFloatCents &&
    other.payInCents == payInCents &&
    other.payOutCents == payOutCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (cashRefundsCents.hashCode) +
    (cashSalesCents.hashCode) +
    (countedClosingCents == null ? 0 : countedClosingCents!.hashCode) +
    (differenceCents == null ? 0 : differenceCents!.hashCode) +
    (expectedClosingCents.hashCode) +
    (openingFloatCents.hashCode) +
    (payInCents.hashCode) +
    (payOutCents.hashCode);

  @override
  String toString() => 'ShiftSummaryDTO[cashRefundsCents=$cashRefundsCents, cashSalesCents=$cashSalesCents, countedClosingCents=$countedClosingCents, differenceCents=$differenceCents, expectedClosingCents=$expectedClosingCents, openingFloatCents=$openingFloatCents, payInCents=$payInCents, payOutCents=$payOutCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'cash_refunds_cents'] = this.cashRefundsCents;
      json[r'cash_sales_cents'] = this.cashSalesCents;
    if (this.countedClosingCents != null) {
      json[r'counted_closing_cents'] = this.countedClosingCents;
    } else {
      json[r'counted_closing_cents'] = null;
    }
    if (this.differenceCents != null) {
      json[r'difference_cents'] = this.differenceCents;
    } else {
      json[r'difference_cents'] = null;
    }
      json[r'expected_closing_cents'] = this.expectedClosingCents;
      json[r'opening_float_cents'] = this.openingFloatCents;
      json[r'pay_in_cents'] = this.payInCents;
      json[r'pay_out_cents'] = this.payOutCents;
    return json;
  }

  /// Returns a new [ShiftSummaryDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShiftSummaryDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'cash_refunds_cents'), 'Required key "ShiftSummaryDTO[cash_refunds_cents]" is missing from JSON.');
        assert(json[r'cash_refunds_cents'] != null, 'Required key "ShiftSummaryDTO[cash_refunds_cents]" has a null value in JSON.');
        assert(json.containsKey(r'cash_sales_cents'), 'Required key "ShiftSummaryDTO[cash_sales_cents]" is missing from JSON.');
        assert(json[r'cash_sales_cents'] != null, 'Required key "ShiftSummaryDTO[cash_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'counted_closing_cents'), 'Required key "ShiftSummaryDTO[counted_closing_cents]" is missing from JSON.');
        assert(json.containsKey(r'difference_cents'), 'Required key "ShiftSummaryDTO[difference_cents]" is missing from JSON.');
        assert(json.containsKey(r'expected_closing_cents'), 'Required key "ShiftSummaryDTO[expected_closing_cents]" is missing from JSON.');
        assert(json[r'expected_closing_cents'] != null, 'Required key "ShiftSummaryDTO[expected_closing_cents]" has a null value in JSON.');
        assert(json.containsKey(r'opening_float_cents'), 'Required key "ShiftSummaryDTO[opening_float_cents]" is missing from JSON.');
        assert(json[r'opening_float_cents'] != null, 'Required key "ShiftSummaryDTO[opening_float_cents]" has a null value in JSON.');
        assert(json.containsKey(r'pay_in_cents'), 'Required key "ShiftSummaryDTO[pay_in_cents]" is missing from JSON.');
        assert(json[r'pay_in_cents'] != null, 'Required key "ShiftSummaryDTO[pay_in_cents]" has a null value in JSON.');
        assert(json.containsKey(r'pay_out_cents'), 'Required key "ShiftSummaryDTO[pay_out_cents]" is missing from JSON.');
        assert(json[r'pay_out_cents'] != null, 'Required key "ShiftSummaryDTO[pay_out_cents]" has a null value in JSON.');
        return true;
      }());

      return ShiftSummaryDTO(
        cashRefundsCents: mapValueOfType<int>(json, r'cash_refunds_cents')!,
        cashSalesCents: mapValueOfType<int>(json, r'cash_sales_cents')!,
        countedClosingCents: mapValueOfType<int>(json, r'counted_closing_cents'),
        differenceCents: mapValueOfType<int>(json, r'difference_cents'),
        expectedClosingCents: mapValueOfType<int>(json, r'expected_closing_cents')!,
        openingFloatCents: mapValueOfType<int>(json, r'opening_float_cents')!,
        payInCents: mapValueOfType<int>(json, r'pay_in_cents')!,
        payOutCents: mapValueOfType<int>(json, r'pay_out_cents')!,
      );
    }
    return null;
  }

  static List<ShiftSummaryDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShiftSummaryDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShiftSummaryDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShiftSummaryDTO> mapFromJson(dynamic json) {
    final map = <String, ShiftSummaryDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShiftSummaryDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShiftSummaryDTO-objects as value to a dart map
  static Map<String, List<ShiftSummaryDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShiftSummaryDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShiftSummaryDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'cash_refunds_cents',
    'cash_sales_cents',
    'counted_closing_cents',
    'difference_cents',
    'expected_closing_cents',
    'opening_float_cents',
    'pay_in_cents',
    'pay_out_cents',
  };
}

