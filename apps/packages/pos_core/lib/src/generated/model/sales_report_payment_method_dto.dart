//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SalesReportPaymentMethodDTO {
  /// Returns a new [SalesReportPaymentMethodDTO] instance.
  SalesReportPaymentMethodDTO({
    required this.method,
    required this.netCents,
    required this.paymentsCents,
    required this.refundsCents,
  });

  String method;

  int netCents;

  int paymentsCents;

  int refundsCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SalesReportPaymentMethodDTO &&
    other.method == method &&
    other.netCents == netCents &&
    other.paymentsCents == paymentsCents &&
    other.refundsCents == refundsCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (method.hashCode) +
    (netCents.hashCode) +
    (paymentsCents.hashCode) +
    (refundsCents.hashCode);

  @override
  String toString() => 'SalesReportPaymentMethodDTO[method=$method, netCents=$netCents, paymentsCents=$paymentsCents, refundsCents=$refundsCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'method'] = this.method;
      json[r'net_cents'] = this.netCents;
      json[r'payments_cents'] = this.paymentsCents;
      json[r'refunds_cents'] = this.refundsCents;
    return json;
  }

  /// Returns a new [SalesReportPaymentMethodDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SalesReportPaymentMethodDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'method'), 'Required key "SalesReportPaymentMethodDTO[method]" is missing from JSON.');
        assert(json[r'method'] != null, 'Required key "SalesReportPaymentMethodDTO[method]" has a null value in JSON.');
        assert(json.containsKey(r'net_cents'), 'Required key "SalesReportPaymentMethodDTO[net_cents]" is missing from JSON.');
        assert(json[r'net_cents'] != null, 'Required key "SalesReportPaymentMethodDTO[net_cents]" has a null value in JSON.');
        assert(json.containsKey(r'payments_cents'), 'Required key "SalesReportPaymentMethodDTO[payments_cents]" is missing from JSON.');
        assert(json[r'payments_cents'] != null, 'Required key "SalesReportPaymentMethodDTO[payments_cents]" has a null value in JSON.');
        assert(json.containsKey(r'refunds_cents'), 'Required key "SalesReportPaymentMethodDTO[refunds_cents]" is missing from JSON.');
        assert(json[r'refunds_cents'] != null, 'Required key "SalesReportPaymentMethodDTO[refunds_cents]" has a null value in JSON.');
        return true;
      }());

      return SalesReportPaymentMethodDTO(
        method: mapValueOfType<String>(json, r'method')!,
        netCents: mapValueOfType<int>(json, r'net_cents')!,
        paymentsCents: mapValueOfType<int>(json, r'payments_cents')!,
        refundsCents: mapValueOfType<int>(json, r'refunds_cents')!,
      );
    }
    return null;
  }

  static List<SalesReportPaymentMethodDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SalesReportPaymentMethodDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SalesReportPaymentMethodDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SalesReportPaymentMethodDTO> mapFromJson(dynamic json) {
    final map = <String, SalesReportPaymentMethodDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SalesReportPaymentMethodDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SalesReportPaymentMethodDTO-objects as value to a dart map
  static Map<String, List<SalesReportPaymentMethodDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SalesReportPaymentMethodDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SalesReportPaymentMethodDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'method',
    'net_cents',
    'payments_cents',
    'refunds_cents',
  };
}

