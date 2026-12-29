//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AnalyticsHourDTO {
  /// Returns a new [AnalyticsHourDTO] instance.
  AnalyticsHourDTO({
    required this.bills,
    required this.hour,
    required this.netCents,
  });

  int bills;

  int hour;

  int netCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AnalyticsHourDTO &&
    other.bills == bills &&
    other.hour == hour &&
    other.netCents == netCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (bills.hashCode) +
    (hour.hashCode) +
    (netCents.hashCode);

  @override
  String toString() => 'AnalyticsHourDTO[bills=$bills, hour=$hour, netCents=$netCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'bills'] = this.bills;
      json[r'hour'] = this.hour;
      json[r'net_cents'] = this.netCents;
    return json;
  }

  /// Returns a new [AnalyticsHourDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AnalyticsHourDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'bills'), 'Required key "AnalyticsHourDTO[bills]" is missing from JSON.');
        assert(json[r'bills'] != null, 'Required key "AnalyticsHourDTO[bills]" has a null value in JSON.');
        assert(json.containsKey(r'hour'), 'Required key "AnalyticsHourDTO[hour]" is missing from JSON.');
        assert(json[r'hour'] != null, 'Required key "AnalyticsHourDTO[hour]" has a null value in JSON.');
        assert(json.containsKey(r'net_cents'), 'Required key "AnalyticsHourDTO[net_cents]" is missing from JSON.');
        assert(json[r'net_cents'] != null, 'Required key "AnalyticsHourDTO[net_cents]" has a null value in JSON.');
        return true;
      }());

      return AnalyticsHourDTO(
        bills: mapValueOfType<int>(json, r'bills')!,
        hour: mapValueOfType<int>(json, r'hour')!,
        netCents: mapValueOfType<int>(json, r'net_cents')!,
      );
    }
    return null;
  }

  static List<AnalyticsHourDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AnalyticsHourDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AnalyticsHourDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AnalyticsHourDTO> mapFromJson(dynamic json) {
    final map = <String, AnalyticsHourDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AnalyticsHourDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AnalyticsHourDTO-objects as value to a dart map
  static Map<String, List<AnalyticsHourDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AnalyticsHourDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AnalyticsHourDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'bills',
    'hour',
    'net_cents',
  };
}

