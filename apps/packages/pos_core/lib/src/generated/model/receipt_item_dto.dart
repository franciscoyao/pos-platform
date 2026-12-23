//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReceiptItemDTO {
  /// Returns a new [ReceiptItemDTO] instance.
  ReceiptItemDTO({
    required this.lineTotalCents,
    required this.modifiers,
    required this.name,
    required this.quantity,
    required this.vatCents,
    required this.vatRateBps,
  });

  int lineTotalCents;

  String modifiers;

  String name;

  int quantity;

  int vatCents;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReceiptItemDTO &&
    other.lineTotalCents == lineTotalCents &&
    other.modifiers == modifiers &&
    other.name == name &&
    other.quantity == quantity &&
    other.vatCents == vatCents &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (lineTotalCents.hashCode) +
    (modifiers.hashCode) +
    (name.hashCode) +
    (quantity.hashCode) +
    (vatCents.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'ReceiptItemDTO[lineTotalCents=$lineTotalCents, modifiers=$modifiers, name=$name, quantity=$quantity, vatCents=$vatCents, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'line_total_cents'] = this.lineTotalCents;
      json[r'modifiers'] = this.modifiers;
      json[r'name'] = this.name;
      json[r'quantity'] = this.quantity;
      json[r'vat_cents'] = this.vatCents;
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [ReceiptItemDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReceiptItemDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'line_total_cents'), 'Required key "ReceiptItemDTO[line_total_cents]" is missing from JSON.');
        assert(json[r'line_total_cents'] != null, 'Required key "ReceiptItemDTO[line_total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'modifiers'), 'Required key "ReceiptItemDTO[modifiers]" is missing from JSON.');
        assert(json[r'modifiers'] != null, 'Required key "ReceiptItemDTO[modifiers]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "ReceiptItemDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "ReceiptItemDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "ReceiptItemDTO[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "ReceiptItemDTO[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "ReceiptItemDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "ReceiptItemDTO[vat_cents]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "ReceiptItemDTO[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "ReceiptItemDTO[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return ReceiptItemDTO(
        lineTotalCents: mapValueOfType<int>(json, r'line_total_cents')!,
        modifiers: mapValueOfType<String>(json, r'modifiers')!,
        name: mapValueOfType<String>(json, r'name')!,
        quantity: mapValueOfType<int>(json, r'quantity')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<ReceiptItemDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReceiptItemDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReceiptItemDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReceiptItemDTO> mapFromJson(dynamic json) {
    final map = <String, ReceiptItemDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReceiptItemDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReceiptItemDTO-objects as value to a dart map
  static Map<String, List<ReceiptItemDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReceiptItemDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReceiptItemDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'line_total_cents',
    'modifiers',
    'name',
    'quantity',
    'vat_cents',
    'vat_rate_bps',
  };
}

