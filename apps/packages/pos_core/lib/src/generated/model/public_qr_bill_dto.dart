//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicQRBillDTO {
  /// Returns a new [PublicQRBillDTO] instance.
  PublicQRBillDTO({
    required this.discountCents,
    required this.id,
    required this.paidCents,
    required this.remainingCents,
    required this.status,
    required this.subtotalCents,
    required this.totalCents,
    required this.vatCents,
  });

  int discountCents;

  String id;

  int paidCents;

  int remainingCents;

  String status;

  int subtotalCents;

  int totalCents;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicQRBillDTO &&
    other.discountCents == discountCents &&
    other.id == id &&
    other.paidCents == paidCents &&
    other.remainingCents == remainingCents &&
    other.status == status &&
    other.subtotalCents == subtotalCents &&
    other.totalCents == totalCents &&
    other.vatCents == vatCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (discountCents.hashCode) +
    (id.hashCode) +
    (paidCents.hashCode) +
    (remainingCents.hashCode) +
    (status.hashCode) +
    (subtotalCents.hashCode) +
    (totalCents.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'PublicQRBillDTO[discountCents=$discountCents, id=$id, paidCents=$paidCents, remainingCents=$remainingCents, status=$status, subtotalCents=$subtotalCents, totalCents=$totalCents, vatCents=$vatCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'discount_cents'] = this.discountCents;
      json[r'id'] = this.id;
      json[r'paid_cents'] = this.paidCents;
      json[r'remaining_cents'] = this.remainingCents;
      json[r'status'] = this.status;
      json[r'subtotal_cents'] = this.subtotalCents;
      json[r'total_cents'] = this.totalCents;
      json[r'vat_cents'] = this.vatCents;
    return json;
  }

  /// Returns a new [PublicQRBillDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicQRBillDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'discount_cents'), 'Required key "PublicQRBillDTO[discount_cents]" is missing from JSON.');
        assert(json[r'discount_cents'] != null, 'Required key "PublicQRBillDTO[discount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PublicQRBillDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PublicQRBillDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'paid_cents'), 'Required key "PublicQRBillDTO[paid_cents]" is missing from JSON.');
        assert(json[r'paid_cents'] != null, 'Required key "PublicQRBillDTO[paid_cents]" has a null value in JSON.');
        assert(json.containsKey(r'remaining_cents'), 'Required key "PublicQRBillDTO[remaining_cents]" is missing from JSON.');
        assert(json[r'remaining_cents'] != null, 'Required key "PublicQRBillDTO[remaining_cents]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "PublicQRBillDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "PublicQRBillDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'subtotal_cents'), 'Required key "PublicQRBillDTO[subtotal_cents]" is missing from JSON.');
        assert(json[r'subtotal_cents'] != null, 'Required key "PublicQRBillDTO[subtotal_cents]" has a null value in JSON.');
        assert(json.containsKey(r'total_cents'), 'Required key "PublicQRBillDTO[total_cents]" is missing from JSON.');
        assert(json[r'total_cents'] != null, 'Required key "PublicQRBillDTO[total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "PublicQRBillDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "PublicQRBillDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return PublicQRBillDTO(
        discountCents: mapValueOfType<int>(json, r'discount_cents')!,
        id: mapValueOfType<String>(json, r'id')!,
        paidCents: mapValueOfType<int>(json, r'paid_cents')!,
        remainingCents: mapValueOfType<int>(json, r'remaining_cents')!,
        status: mapValueOfType<String>(json, r'status')!,
        subtotalCents: mapValueOfType<int>(json, r'subtotal_cents')!,
        totalCents: mapValueOfType<int>(json, r'total_cents')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
      );
    }
    return null;
  }

  static List<PublicQRBillDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicQRBillDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicQRBillDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicQRBillDTO> mapFromJson(dynamic json) {
    final map = <String, PublicQRBillDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicQRBillDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicQRBillDTO-objects as value to a dart map
  static Map<String, List<PublicQRBillDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicQRBillDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicQRBillDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'discount_cents',
    'id',
    'paid_cents',
    'remaining_cents',
    'status',
    'subtotal_cents',
    'total_cents',
    'vat_cents',
  };
}

