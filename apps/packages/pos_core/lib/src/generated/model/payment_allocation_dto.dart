//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PaymentAllocationDTO {
  /// Returns a new [PaymentAllocationDTO] instance.
  PaymentAllocationDTO({
    required this.amountCents,
    required this.billItemId,
    required this.namePt,
  });

  int amountCents;

  String billItemId;

  String namePt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaymentAllocationDTO &&
    other.amountCents == amountCents &&
    other.billItemId == billItemId &&
    other.namePt == namePt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amountCents.hashCode) +
    (billItemId.hashCode) +
    (namePt.hashCode);

  @override
  String toString() => 'PaymentAllocationDTO[amountCents=$amountCents, billItemId=$billItemId, namePt=$namePt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount_cents'] = this.amountCents;
      json[r'bill_item_id'] = this.billItemId;
      json[r'name_pt'] = this.namePt;
    return json;
  }

  /// Returns a new [PaymentAllocationDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaymentAllocationDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount_cents'), 'Required key "PaymentAllocationDTO[amount_cents]" is missing from JSON.');
        assert(json[r'amount_cents'] != null, 'Required key "PaymentAllocationDTO[amount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'bill_item_id'), 'Required key "PaymentAllocationDTO[bill_item_id]" is missing from JSON.');
        assert(json[r'bill_item_id'] != null, 'Required key "PaymentAllocationDTO[bill_item_id]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "PaymentAllocationDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "PaymentAllocationDTO[name_pt]" has a null value in JSON.');
        return true;
      }());

      return PaymentAllocationDTO(
        amountCents: mapValueOfType<int>(json, r'amount_cents')!,
        billItemId: mapValueOfType<String>(json, r'bill_item_id')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
      );
    }
    return null;
  }

  static List<PaymentAllocationDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaymentAllocationDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaymentAllocationDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaymentAllocationDTO> mapFromJson(dynamic json) {
    final map = <String, PaymentAllocationDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaymentAllocationDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaymentAllocationDTO-objects as value to a dart map
  static Map<String, List<PaymentAllocationDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaymentAllocationDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaymentAllocationDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount_cents',
    'bill_item_id',
    'name_pt',
  };
}

