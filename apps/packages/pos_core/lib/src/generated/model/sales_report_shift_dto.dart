//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SalesReportShiftDTO {
  /// Returns a new [SalesReportShiftDTO] instance.
  SalesReportShiftDTO({
    required this.cashRefundsCents,
    required this.cashSalesCents,
    required this.closedAt,
    required this.closedBy,
    required this.closedByName,
    required this.countedClosingCents,
    required this.differenceCents,
    required this.expectedClosingCents,
    required this.id,
    required this.notes,
    required this.openedAt,
    required this.openedBy,
    required this.openedByName,
    required this.openingFloatCents,
    required this.payInCents,
    required this.payOutCents,
    required this.recordedExpectedClosingCents,
    required this.restaurantId,
    required this.restaurantName,
    required this.status,
  });

  int cashRefundsCents;

  int cashSalesCents;

  DateTime? closedAt;

  String? closedBy;

  String closedByName;

  int? countedClosingCents;

  int? differenceCents;

  int expectedClosingCents;

  String id;

  String notes;

  DateTime openedAt;

  String? openedBy;

  String openedByName;

  int openingFloatCents;

  int payInCents;

  int payOutCents;

  int? recordedExpectedClosingCents;

  String restaurantId;

  String restaurantName;

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SalesReportShiftDTO &&
    other.cashRefundsCents == cashRefundsCents &&
    other.cashSalesCents == cashSalesCents &&
    other.closedAt == closedAt &&
    other.closedBy == closedBy &&
    other.closedByName == closedByName &&
    other.countedClosingCents == countedClosingCents &&
    other.differenceCents == differenceCents &&
    other.expectedClosingCents == expectedClosingCents &&
    other.id == id &&
    other.notes == notes &&
    other.openedAt == openedAt &&
    other.openedBy == openedBy &&
    other.openedByName == openedByName &&
    other.openingFloatCents == openingFloatCents &&
    other.payInCents == payInCents &&
    other.payOutCents == payOutCents &&
    other.recordedExpectedClosingCents == recordedExpectedClosingCents &&
    other.restaurantId == restaurantId &&
    other.restaurantName == restaurantName &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (cashRefundsCents.hashCode) +
    (cashSalesCents.hashCode) +
    (closedAt == null ? 0 : closedAt!.hashCode) +
    (closedBy == null ? 0 : closedBy!.hashCode) +
    (closedByName.hashCode) +
    (countedClosingCents == null ? 0 : countedClosingCents!.hashCode) +
    (differenceCents == null ? 0 : differenceCents!.hashCode) +
    (expectedClosingCents.hashCode) +
    (id.hashCode) +
    (notes.hashCode) +
    (openedAt.hashCode) +
    (openedBy == null ? 0 : openedBy!.hashCode) +
    (openedByName.hashCode) +
    (openingFloatCents.hashCode) +
    (payInCents.hashCode) +
    (payOutCents.hashCode) +
    (recordedExpectedClosingCents == null ? 0 : recordedExpectedClosingCents!.hashCode) +
    (restaurantId.hashCode) +
    (restaurantName.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'SalesReportShiftDTO[cashRefundsCents=$cashRefundsCents, cashSalesCents=$cashSalesCents, closedAt=$closedAt, closedBy=$closedBy, closedByName=$closedByName, countedClosingCents=$countedClosingCents, differenceCents=$differenceCents, expectedClosingCents=$expectedClosingCents, id=$id, notes=$notes, openedAt=$openedAt, openedBy=$openedBy, openedByName=$openedByName, openingFloatCents=$openingFloatCents, payInCents=$payInCents, payOutCents=$payOutCents, recordedExpectedClosingCents=$recordedExpectedClosingCents, restaurantId=$restaurantId, restaurantName=$restaurantName, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'cash_refunds_cents'] = this.cashRefundsCents;
      json[r'cash_sales_cents'] = this.cashSalesCents;
    if (this.closedAt != null) {
      json[r'closed_at'] = this.closedAt!.toUtc().toIso8601String();
    } else {
      json[r'closed_at'] = null;
    }
    if (this.closedBy != null) {
      json[r'closed_by'] = this.closedBy;
    } else {
      json[r'closed_by'] = null;
    }
      json[r'closed_by_name'] = this.closedByName;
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
      json[r'id'] = this.id;
      json[r'notes'] = this.notes;
      json[r'opened_at'] = this.openedAt.toUtc().toIso8601String();
    if (this.openedBy != null) {
      json[r'opened_by'] = this.openedBy;
    } else {
      json[r'opened_by'] = null;
    }
      json[r'opened_by_name'] = this.openedByName;
      json[r'opening_float_cents'] = this.openingFloatCents;
      json[r'pay_in_cents'] = this.payInCents;
      json[r'pay_out_cents'] = this.payOutCents;
    if (this.recordedExpectedClosingCents != null) {
      json[r'recorded_expected_closing_cents'] = this.recordedExpectedClosingCents;
    } else {
      json[r'recorded_expected_closing_cents'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'restaurant_name'] = this.restaurantName;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [SalesReportShiftDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SalesReportShiftDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'cash_refunds_cents'), 'Required key "SalesReportShiftDTO[cash_refunds_cents]" is missing from JSON.');
        assert(json[r'cash_refunds_cents'] != null, 'Required key "SalesReportShiftDTO[cash_refunds_cents]" has a null value in JSON.');
        assert(json.containsKey(r'cash_sales_cents'), 'Required key "SalesReportShiftDTO[cash_sales_cents]" is missing from JSON.');
        assert(json[r'cash_sales_cents'] != null, 'Required key "SalesReportShiftDTO[cash_sales_cents]" has a null value in JSON.');
        assert(json.containsKey(r'closed_at'), 'Required key "SalesReportShiftDTO[closed_at]" is missing from JSON.');
        assert(json.containsKey(r'closed_by'), 'Required key "SalesReportShiftDTO[closed_by]" is missing from JSON.');
        assert(json.containsKey(r'closed_by_name'), 'Required key "SalesReportShiftDTO[closed_by_name]" is missing from JSON.');
        assert(json[r'closed_by_name'] != null, 'Required key "SalesReportShiftDTO[closed_by_name]" has a null value in JSON.');
        assert(json.containsKey(r'counted_closing_cents'), 'Required key "SalesReportShiftDTO[counted_closing_cents]" is missing from JSON.');
        assert(json.containsKey(r'difference_cents'), 'Required key "SalesReportShiftDTO[difference_cents]" is missing from JSON.');
        assert(json.containsKey(r'expected_closing_cents'), 'Required key "SalesReportShiftDTO[expected_closing_cents]" is missing from JSON.');
        assert(json[r'expected_closing_cents'] != null, 'Required key "SalesReportShiftDTO[expected_closing_cents]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "SalesReportShiftDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "SalesReportShiftDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "SalesReportShiftDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "SalesReportShiftDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'opened_at'), 'Required key "SalesReportShiftDTO[opened_at]" is missing from JSON.');
        assert(json[r'opened_at'] != null, 'Required key "SalesReportShiftDTO[opened_at]" has a null value in JSON.');
        assert(json.containsKey(r'opened_by'), 'Required key "SalesReportShiftDTO[opened_by]" is missing from JSON.');
        assert(json.containsKey(r'opened_by_name'), 'Required key "SalesReportShiftDTO[opened_by_name]" is missing from JSON.');
        assert(json[r'opened_by_name'] != null, 'Required key "SalesReportShiftDTO[opened_by_name]" has a null value in JSON.');
        assert(json.containsKey(r'opening_float_cents'), 'Required key "SalesReportShiftDTO[opening_float_cents]" is missing from JSON.');
        assert(json[r'opening_float_cents'] != null, 'Required key "SalesReportShiftDTO[opening_float_cents]" has a null value in JSON.');
        assert(json.containsKey(r'pay_in_cents'), 'Required key "SalesReportShiftDTO[pay_in_cents]" is missing from JSON.');
        assert(json[r'pay_in_cents'] != null, 'Required key "SalesReportShiftDTO[pay_in_cents]" has a null value in JSON.');
        assert(json.containsKey(r'pay_out_cents'), 'Required key "SalesReportShiftDTO[pay_out_cents]" is missing from JSON.');
        assert(json[r'pay_out_cents'] != null, 'Required key "SalesReportShiftDTO[pay_out_cents]" has a null value in JSON.');
        assert(json.containsKey(r'recorded_expected_closing_cents'), 'Required key "SalesReportShiftDTO[recorded_expected_closing_cents]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "SalesReportShiftDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "SalesReportShiftDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "SalesReportShiftDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "SalesReportShiftDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "SalesReportShiftDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "SalesReportShiftDTO[status]" has a null value in JSON.');
        return true;
      }());

      return SalesReportShiftDTO(
        cashRefundsCents: mapValueOfType<int>(json, r'cash_refunds_cents')!,
        cashSalesCents: mapValueOfType<int>(json, r'cash_sales_cents')!,
        closedAt: mapDateTime(json, r'closed_at', r''),
        closedBy: mapValueOfType<String>(json, r'closed_by'),
        closedByName: mapValueOfType<String>(json, r'closed_by_name')!,
        countedClosingCents: mapValueOfType<int>(json, r'counted_closing_cents'),
        differenceCents: mapValueOfType<int>(json, r'difference_cents'),
        expectedClosingCents: mapValueOfType<int>(json, r'expected_closing_cents')!,
        id: mapValueOfType<String>(json, r'id')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        openedAt: mapDateTime(json, r'opened_at', r'')!,
        openedBy: mapValueOfType<String>(json, r'opened_by'),
        openedByName: mapValueOfType<String>(json, r'opened_by_name')!,
        openingFloatCents: mapValueOfType<int>(json, r'opening_float_cents')!,
        payInCents: mapValueOfType<int>(json, r'pay_in_cents')!,
        payOutCents: mapValueOfType<int>(json, r'pay_out_cents')!,
        recordedExpectedClosingCents: mapValueOfType<int>(json, r'recorded_expected_closing_cents'),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<SalesReportShiftDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SalesReportShiftDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SalesReportShiftDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SalesReportShiftDTO> mapFromJson(dynamic json) {
    final map = <String, SalesReportShiftDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SalesReportShiftDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SalesReportShiftDTO-objects as value to a dart map
  static Map<String, List<SalesReportShiftDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SalesReportShiftDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SalesReportShiftDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'cash_refunds_cents',
    'cash_sales_cents',
    'closed_at',
    'closed_by',
    'closed_by_name',
    'counted_closing_cents',
    'difference_cents',
    'expected_closing_cents',
    'id',
    'notes',
    'opened_at',
    'opened_by',
    'opened_by_name',
    'opening_float_cents',
    'pay_in_cents',
    'pay_out_cents',
    'recorded_expected_closing_cents',
    'restaurant_id',
    'restaurant_name',
    'status',
  };
}

