//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AddBillDiscountRequest {
  /// Returns a new [AddBillDiscountRequest] instance.
  AddBillDiscountRequest({
    required this.amountCents,
    required this.reason,
  });

  int amountCents;

  String reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AddBillDiscountRequest &&
    other.amountCents == amountCents &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amountCents.hashCode) +
    (reason.hashCode);

  @override
  String toString() => 'AddBillDiscountRequest[amountCents=$amountCents, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount_cents'] = this.amountCents;
      json[r'reason'] = this.reason;
    return json;
  }

  /// Returns a new [AddBillDiscountRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AddBillDiscountRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount_cents'), 'Required key "AddBillDiscountRequest[amount_cents]" is missing from JSON.');
        assert(json[r'amount_cents'] != null, 'Required key "AddBillDiscountRequest[amount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "AddBillDiscountRequest[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "AddBillDiscountRequest[reason]" has a null value in JSON.');
        return true;
      }());

      return AddBillDiscountRequest(
        amountCents: mapValueOfType<int>(json, r'amount_cents')!,
        reason: mapValueOfType<String>(json, r'reason')!,
      );
    }
    return null;
  }

  static List<AddBillDiscountRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AddBillDiscountRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AddBillDiscountRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AddBillDiscountRequest> mapFromJson(dynamic json) {
    final map = <String, AddBillDiscountRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AddBillDiscountRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AddBillDiscountRequest-objects as value to a dart map
  static Map<String, List<AddBillDiscountRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AddBillDiscountRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AddBillDiscountRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount_cents',
    'reason',
  };
}

