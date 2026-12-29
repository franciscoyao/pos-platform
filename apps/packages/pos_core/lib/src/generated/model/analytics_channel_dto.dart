//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AnalyticsChannelDTO {
  /// Returns a new [AnalyticsChannelDTO] instance.
  AnalyticsChannelDTO({
    required this.averageTicketCents,
    required this.bills,
    required this.netCents,
    required this.type,
  });

  int averageTicketCents;

  int bills;

  int netCents;

  String type;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AnalyticsChannelDTO &&
    other.averageTicketCents == averageTicketCents &&
    other.bills == bills &&
    other.netCents == netCents &&
    other.type == type;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (averageTicketCents.hashCode) +
    (bills.hashCode) +
    (netCents.hashCode) +
    (type.hashCode);

  @override
  String toString() => 'AnalyticsChannelDTO[averageTicketCents=$averageTicketCents, bills=$bills, netCents=$netCents, type=$type]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'average_ticket_cents'] = this.averageTicketCents;
      json[r'bills'] = this.bills;
      json[r'net_cents'] = this.netCents;
      json[r'type'] = this.type;
    return json;
  }

  /// Returns a new [AnalyticsChannelDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AnalyticsChannelDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'average_ticket_cents'), 'Required key "AnalyticsChannelDTO[average_ticket_cents]" is missing from JSON.');
        assert(json[r'average_ticket_cents'] != null, 'Required key "AnalyticsChannelDTO[average_ticket_cents]" has a null value in JSON.');
        assert(json.containsKey(r'bills'), 'Required key "AnalyticsChannelDTO[bills]" is missing from JSON.');
        assert(json[r'bills'] != null, 'Required key "AnalyticsChannelDTO[bills]" has a null value in JSON.');
        assert(json.containsKey(r'net_cents'), 'Required key "AnalyticsChannelDTO[net_cents]" is missing from JSON.');
        assert(json[r'net_cents'] != null, 'Required key "AnalyticsChannelDTO[net_cents]" has a null value in JSON.');
        assert(json.containsKey(r'type'), 'Required key "AnalyticsChannelDTO[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "AnalyticsChannelDTO[type]" has a null value in JSON.');
        return true;
      }());

      return AnalyticsChannelDTO(
        averageTicketCents: mapValueOfType<int>(json, r'average_ticket_cents')!,
        bills: mapValueOfType<int>(json, r'bills')!,
        netCents: mapValueOfType<int>(json, r'net_cents')!,
        type: mapValueOfType<String>(json, r'type')!,
      );
    }
    return null;
  }

  static List<AnalyticsChannelDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AnalyticsChannelDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AnalyticsChannelDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AnalyticsChannelDTO> mapFromJson(dynamic json) {
    final map = <String, AnalyticsChannelDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AnalyticsChannelDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AnalyticsChannelDTO-objects as value to a dart map
  static Map<String, List<AnalyticsChannelDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AnalyticsChannelDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AnalyticsChannelDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'average_ticket_cents',
    'bills',
    'net_cents',
    'type',
  };
}

