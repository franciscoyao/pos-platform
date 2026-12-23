//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class OpeningPeriodDTO {
  /// Returns a new [OpeningPeriodDTO] instance.
  OpeningPeriodDTO({
    required this.closesAt,
    required this.dayOfWeek,
    required this.id,
    required this.opensAt,
    required this.service,
    required this.sortOrder,
  });

  String closesAt;

  int dayOfWeek;

  String id;

  String opensAt;

  String service;

  int sortOrder;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OpeningPeriodDTO &&
    other.closesAt == closesAt &&
    other.dayOfWeek == dayOfWeek &&
    other.id == id &&
    other.opensAt == opensAt &&
    other.service == service &&
    other.sortOrder == sortOrder;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closesAt.hashCode) +
    (dayOfWeek.hashCode) +
    (id.hashCode) +
    (opensAt.hashCode) +
    (service.hashCode) +
    (sortOrder.hashCode);

  @override
  String toString() => 'OpeningPeriodDTO[closesAt=$closesAt, dayOfWeek=$dayOfWeek, id=$id, opensAt=$opensAt, service=$service, sortOrder=$sortOrder]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'closes_at'] = this.closesAt;
      json[r'day_of_week'] = this.dayOfWeek;
      json[r'id'] = this.id;
      json[r'opens_at'] = this.opensAt;
      json[r'service'] = this.service;
      json[r'sort_order'] = this.sortOrder;
    return json;
  }

  /// Returns a new [OpeningPeriodDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OpeningPeriodDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closes_at'), 'Required key "OpeningPeriodDTO[closes_at]" is missing from JSON.');
        assert(json[r'closes_at'] != null, 'Required key "OpeningPeriodDTO[closes_at]" has a null value in JSON.');
        assert(json.containsKey(r'day_of_week'), 'Required key "OpeningPeriodDTO[day_of_week]" is missing from JSON.');
        assert(json[r'day_of_week'] != null, 'Required key "OpeningPeriodDTO[day_of_week]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "OpeningPeriodDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "OpeningPeriodDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'opens_at'), 'Required key "OpeningPeriodDTO[opens_at]" is missing from JSON.');
        assert(json[r'opens_at'] != null, 'Required key "OpeningPeriodDTO[opens_at]" has a null value in JSON.');
        assert(json.containsKey(r'service'), 'Required key "OpeningPeriodDTO[service]" is missing from JSON.');
        assert(json[r'service'] != null, 'Required key "OpeningPeriodDTO[service]" has a null value in JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "OpeningPeriodDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "OpeningPeriodDTO[sort_order]" has a null value in JSON.');
        return true;
      }());

      return OpeningPeriodDTO(
        closesAt: mapValueOfType<String>(json, r'closes_at')!,
        dayOfWeek: mapValueOfType<int>(json, r'day_of_week')!,
        id: mapValueOfType<String>(json, r'id')!,
        opensAt: mapValueOfType<String>(json, r'opens_at')!,
        service: mapValueOfType<String>(json, r'service')!,
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
      );
    }
    return null;
  }

  static List<OpeningPeriodDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OpeningPeriodDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OpeningPeriodDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OpeningPeriodDTO> mapFromJson(dynamic json) {
    final map = <String, OpeningPeriodDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OpeningPeriodDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OpeningPeriodDTO-objects as value to a dart map
  static Map<String, List<OpeningPeriodDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OpeningPeriodDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OpeningPeriodDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closes_at',
    'day_of_week',
    'id',
    'opens_at',
    'service',
    'sort_order',
  };
}

