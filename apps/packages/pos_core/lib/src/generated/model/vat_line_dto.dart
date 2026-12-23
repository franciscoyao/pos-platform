//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class VatLineDTO {
  /// Returns a new [VatLineDTO] instance.
  VatLineDTO({
    required this.grossCents,
    required this.netCents,
    required this.rateBps,
    required this.vatCents,
  });

  int grossCents;

  int netCents;

  int rateBps;

  int vatCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is VatLineDTO &&
    other.grossCents == grossCents &&
    other.netCents == netCents &&
    other.rateBps == rateBps &&
    other.vatCents == vatCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (grossCents.hashCode) +
    (netCents.hashCode) +
    (rateBps.hashCode) +
    (vatCents.hashCode);

  @override
  String toString() => 'VatLineDTO[grossCents=$grossCents, netCents=$netCents, rateBps=$rateBps, vatCents=$vatCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'gross_cents'] = this.grossCents;
      json[r'net_cents'] = this.netCents;
      json[r'rate_bps'] = this.rateBps;
      json[r'vat_cents'] = this.vatCents;
    return json;
  }

  /// Returns a new [VatLineDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VatLineDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'gross_cents'), 'Required key "VatLineDTO[gross_cents]" is missing from JSON.');
        assert(json[r'gross_cents'] != null, 'Required key "VatLineDTO[gross_cents]" has a null value in JSON.');
        assert(json.containsKey(r'net_cents'), 'Required key "VatLineDTO[net_cents]" is missing from JSON.');
        assert(json[r'net_cents'] != null, 'Required key "VatLineDTO[net_cents]" has a null value in JSON.');
        assert(json.containsKey(r'rate_bps'), 'Required key "VatLineDTO[rate_bps]" is missing from JSON.');
        assert(json[r'rate_bps'] != null, 'Required key "VatLineDTO[rate_bps]" has a null value in JSON.');
        assert(json.containsKey(r'vat_cents'), 'Required key "VatLineDTO[vat_cents]" is missing from JSON.');
        assert(json[r'vat_cents'] != null, 'Required key "VatLineDTO[vat_cents]" has a null value in JSON.');
        return true;
      }());

      return VatLineDTO(
        grossCents: mapValueOfType<int>(json, r'gross_cents')!,
        netCents: mapValueOfType<int>(json, r'net_cents')!,
        rateBps: mapValueOfType<int>(json, r'rate_bps')!,
        vatCents: mapValueOfType<int>(json, r'vat_cents')!,
      );
    }
    return null;
  }

  static List<VatLineDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VatLineDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VatLineDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VatLineDTO> mapFromJson(dynamic json) {
    final map = <String, VatLineDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VatLineDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VatLineDTO-objects as value to a dart map
  static Map<String, List<VatLineDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<VatLineDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VatLineDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'gross_cents',
    'net_cents',
    'rate_bps',
    'vat_cents',
  };
}

