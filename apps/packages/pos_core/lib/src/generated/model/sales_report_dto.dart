//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SalesReportDTO {
  /// Returns a new [SalesReportDTO] instance.
  SalesReportDTO({
    this.byPaymentMethod = const [],
    this.byRestaurant = const [],
    required this.currency,
    this.daily = const [],
    required this.from,
    required this.generatedAt,
    required this.restaurantCount,
    required this.restaurantId,
    this.shifts = const [],
    required this.summary,
    required this.timezone,
    required this.to,
    this.vatBreakdown = const [],
  });

  List<SalesReportPaymentMethodDTO>? byPaymentMethod;

  List<SalesReportRestaurantDTO>? byRestaurant;

  String currency;

  List<SalesReportDayDTO>? daily;

  String from;

  DateTime generatedAt;

  int restaurantCount;

  String? restaurantId;

  List<SalesReportShiftDTO>? shifts;

  SalesReportSummaryDTO summary;

  String timezone;

  String to;

  List<SalesReportVatDTO>? vatBreakdown;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SalesReportDTO &&
    _deepEquality.equals(other.byPaymentMethod, byPaymentMethod) &&
    _deepEquality.equals(other.byRestaurant, byRestaurant) &&
    other.currency == currency &&
    _deepEquality.equals(other.daily, daily) &&
    other.from == from &&
    other.generatedAt == generatedAt &&
    other.restaurantCount == restaurantCount &&
    other.restaurantId == restaurantId &&
    _deepEquality.equals(other.shifts, shifts) &&
    other.summary == summary &&
    other.timezone == timezone &&
    other.to == to &&
    _deepEquality.equals(other.vatBreakdown, vatBreakdown);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (byPaymentMethod == null ? 0 : byPaymentMethod!.hashCode) +
    (byRestaurant == null ? 0 : byRestaurant!.hashCode) +
    (currency.hashCode) +
    (daily == null ? 0 : daily!.hashCode) +
    (from.hashCode) +
    (generatedAt.hashCode) +
    (restaurantCount.hashCode) +
    (restaurantId == null ? 0 : restaurantId!.hashCode) +
    (shifts == null ? 0 : shifts!.hashCode) +
    (summary.hashCode) +
    (timezone.hashCode) +
    (to.hashCode) +
    (vatBreakdown == null ? 0 : vatBreakdown!.hashCode);

  @override
  String toString() => 'SalesReportDTO[byPaymentMethod=$byPaymentMethod, byRestaurant=$byRestaurant, currency=$currency, daily=$daily, from=$from, generatedAt=$generatedAt, restaurantCount=$restaurantCount, restaurantId=$restaurantId, shifts=$shifts, summary=$summary, timezone=$timezone, to=$to, vatBreakdown=$vatBreakdown]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.byPaymentMethod != null) {
      json[r'by_payment_method'] = this.byPaymentMethod;
    } else {
      json[r'by_payment_method'] = null;
    }
    if (this.byRestaurant != null) {
      json[r'by_restaurant'] = this.byRestaurant;
    } else {
      json[r'by_restaurant'] = null;
    }
      json[r'currency'] = this.currency;
    if (this.daily != null) {
      json[r'daily'] = this.daily;
    } else {
      json[r'daily'] = null;
    }
      json[r'from'] = this.from;
      json[r'generated_at'] = this.generatedAt.toUtc().toIso8601String();
      json[r'restaurant_count'] = this.restaurantCount;
    if (this.restaurantId != null) {
      json[r'restaurant_id'] = this.restaurantId;
    } else {
      json[r'restaurant_id'] = null;
    }
    if (this.shifts != null) {
      json[r'shifts'] = this.shifts;
    } else {
      json[r'shifts'] = null;
    }
      json[r'summary'] = this.summary;
      json[r'timezone'] = this.timezone;
      json[r'to'] = this.to;
    if (this.vatBreakdown != null) {
      json[r'vat_breakdown'] = this.vatBreakdown;
    } else {
      json[r'vat_breakdown'] = null;
    }
    return json;
  }

  /// Returns a new [SalesReportDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SalesReportDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'by_payment_method'), 'Required key "SalesReportDTO[by_payment_method]" is missing from JSON.');
        assert(json.containsKey(r'by_restaurant'), 'Required key "SalesReportDTO[by_restaurant]" is missing from JSON.');
        assert(json.containsKey(r'currency'), 'Required key "SalesReportDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "SalesReportDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'daily'), 'Required key "SalesReportDTO[daily]" is missing from JSON.');
        assert(json.containsKey(r'from'), 'Required key "SalesReportDTO[from]" is missing from JSON.');
        assert(json[r'from'] != null, 'Required key "SalesReportDTO[from]" has a null value in JSON.');
        assert(json.containsKey(r'generated_at'), 'Required key "SalesReportDTO[generated_at]" is missing from JSON.');
        assert(json[r'generated_at'] != null, 'Required key "SalesReportDTO[generated_at]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_count'), 'Required key "SalesReportDTO[restaurant_count]" is missing from JSON.');
        assert(json[r'restaurant_count'] != null, 'Required key "SalesReportDTO[restaurant_count]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "SalesReportDTO[restaurant_id]" is missing from JSON.');
        assert(json.containsKey(r'shifts'), 'Required key "SalesReportDTO[shifts]" is missing from JSON.');
        assert(json.containsKey(r'summary'), 'Required key "SalesReportDTO[summary]" is missing from JSON.');
        assert(json[r'summary'] != null, 'Required key "SalesReportDTO[summary]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "SalesReportDTO[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "SalesReportDTO[timezone]" has a null value in JSON.');
        assert(json.containsKey(r'to'), 'Required key "SalesReportDTO[to]" is missing from JSON.');
        assert(json[r'to'] != null, 'Required key "SalesReportDTO[to]" has a null value in JSON.');
        assert(json.containsKey(r'vat_breakdown'), 'Required key "SalesReportDTO[vat_breakdown]" is missing from JSON.');
        return true;
      }());

      return SalesReportDTO(
        byPaymentMethod: SalesReportPaymentMethodDTO.listFromJson(json[r'by_payment_method']),
        byRestaurant: SalesReportRestaurantDTO.listFromJson(json[r'by_restaurant']),
        currency: mapValueOfType<String>(json, r'currency')!,
        daily: SalesReportDayDTO.listFromJson(json[r'daily']),
        from: mapValueOfType<String>(json, r'from')!,
        generatedAt: mapDateTime(json, r'generated_at', r'')!,
        restaurantCount: mapValueOfType<int>(json, r'restaurant_count')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id'),
        shifts: SalesReportShiftDTO.listFromJson(json[r'shifts']),
        summary: SalesReportSummaryDTO.fromJson(json[r'summary'])!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
        to: mapValueOfType<String>(json, r'to')!,
        vatBreakdown: SalesReportVatDTO.listFromJson(json[r'vat_breakdown']),
      );
    }
    return null;
  }

  static List<SalesReportDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SalesReportDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SalesReportDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SalesReportDTO> mapFromJson(dynamic json) {
    final map = <String, SalesReportDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SalesReportDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SalesReportDTO-objects as value to a dart map
  static Map<String, List<SalesReportDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SalesReportDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SalesReportDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'by_payment_method',
    'by_restaurant',
    'currency',
    'daily',
    'from',
    'generated_at',
    'restaurant_count',
    'restaurant_id',
    'shifts',
    'summary',
    'timezone',
    'to',
    'vat_breakdown',
  };
}

