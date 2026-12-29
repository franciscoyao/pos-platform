//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AnalyticsProductDTO {
  /// Returns a new [AnalyticsProductDTO] instance.
  AnalyticsProductDTO({
    required this.name,
    required this.nameEn,
    required this.netCents,
    required this.quantity,
  });

  String name;

  String nameEn;

  int netCents;

  int quantity;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AnalyticsProductDTO &&
    other.name == name &&
    other.nameEn == nameEn &&
    other.netCents == netCents &&
    other.quantity == quantity;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (nameEn.hashCode) +
    (netCents.hashCode) +
    (quantity.hashCode);

  @override
  String toString() => 'AnalyticsProductDTO[name=$name, nameEn=$nameEn, netCents=$netCents, quantity=$quantity]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
      json[r'name_en'] = this.nameEn;
      json[r'net_cents'] = this.netCents;
      json[r'quantity'] = this.quantity;
    return json;
  }

  /// Returns a new [AnalyticsProductDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AnalyticsProductDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name'), 'Required key "AnalyticsProductDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "AnalyticsProductDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "AnalyticsProductDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "AnalyticsProductDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'net_cents'), 'Required key "AnalyticsProductDTO[net_cents]" is missing from JSON.');
        assert(json[r'net_cents'] != null, 'Required key "AnalyticsProductDTO[net_cents]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "AnalyticsProductDTO[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "AnalyticsProductDTO[quantity]" has a null value in JSON.');
        return true;
      }());

      return AnalyticsProductDTO(
        name: mapValueOfType<String>(json, r'name')!,
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        netCents: mapValueOfType<int>(json, r'net_cents')!,
        quantity: mapValueOfType<int>(json, r'quantity')!,
      );
    }
    return null;
  }

  static List<AnalyticsProductDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AnalyticsProductDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AnalyticsProductDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AnalyticsProductDTO> mapFromJson(dynamic json) {
    final map = <String, AnalyticsProductDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AnalyticsProductDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AnalyticsProductDTO-objects as value to a dart map
  static Map<String, List<AnalyticsProductDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AnalyticsProductDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AnalyticsProductDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'name_en',
    'net_cents',
    'quantity',
  };
}

