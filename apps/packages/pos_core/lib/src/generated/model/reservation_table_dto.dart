//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReservationTableDTO {
  /// Returns a new [ReservationTableDTO] instance.
  ReservationTableDTO({
    required this.capacity,
    required this.id,
    required this.label,
    required this.zoneId,
    required this.zoneName,
  });

  int capacity;

  String id;

  String label;

  String zoneId;

  String zoneName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReservationTableDTO &&
    other.capacity == capacity &&
    other.id == id &&
    other.label == label &&
    other.zoneId == zoneId &&
    other.zoneName == zoneName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (capacity.hashCode) +
    (id.hashCode) +
    (label.hashCode) +
    (zoneId.hashCode) +
    (zoneName.hashCode);

  @override
  String toString() => 'ReservationTableDTO[capacity=$capacity, id=$id, label=$label, zoneId=$zoneId, zoneName=$zoneName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'capacity'] = this.capacity;
      json[r'id'] = this.id;
      json[r'label'] = this.label;
      json[r'zone_id'] = this.zoneId;
      json[r'zone_name'] = this.zoneName;
    return json;
  }

  /// Returns a new [ReservationTableDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReservationTableDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'capacity'), 'Required key "ReservationTableDTO[capacity]" is missing from JSON.');
        assert(json[r'capacity'] != null, 'Required key "ReservationTableDTO[capacity]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ReservationTableDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ReservationTableDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'label'), 'Required key "ReservationTableDTO[label]" is missing from JSON.');
        assert(json[r'label'] != null, 'Required key "ReservationTableDTO[label]" has a null value in JSON.');
        assert(json.containsKey(r'zone_id'), 'Required key "ReservationTableDTO[zone_id]" is missing from JSON.');
        assert(json[r'zone_id'] != null, 'Required key "ReservationTableDTO[zone_id]" has a null value in JSON.');
        assert(json.containsKey(r'zone_name'), 'Required key "ReservationTableDTO[zone_name]" is missing from JSON.');
        assert(json[r'zone_name'] != null, 'Required key "ReservationTableDTO[zone_name]" has a null value in JSON.');
        return true;
      }());

      return ReservationTableDTO(
        capacity: mapValueOfType<int>(json, r'capacity')!,
        id: mapValueOfType<String>(json, r'id')!,
        label: mapValueOfType<String>(json, r'label')!,
        zoneId: mapValueOfType<String>(json, r'zone_id')!,
        zoneName: mapValueOfType<String>(json, r'zone_name')!,
      );
    }
    return null;
  }

  static List<ReservationTableDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReservationTableDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReservationTableDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReservationTableDTO> mapFromJson(dynamic json) {
    final map = <String, ReservationTableDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReservationTableDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReservationTableDTO-objects as value to a dart map
  static Map<String, List<ReservationTableDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReservationTableDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReservationTableDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'capacity',
    'id',
    'label',
    'zone_id',
    'zone_name',
  };
}

