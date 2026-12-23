//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReservationAvailabilitySlotDTO {
  /// Returns a new [ReservationAvailabilitySlotDTO] instance.
  ReservationAvailabilitySlotDTO({
    required this.available,
    required this.label,
    required this.startsAt,
  });

  bool available;

  String label;

  DateTime startsAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReservationAvailabilitySlotDTO &&
    other.available == available &&
    other.label == label &&
    other.startsAt == startsAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (available.hashCode) +
    (label.hashCode) +
    (startsAt.hashCode);

  @override
  String toString() => 'ReservationAvailabilitySlotDTO[available=$available, label=$label, startsAt=$startsAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'available'] = this.available;
      json[r'label'] = this.label;
      json[r'starts_at'] = this.startsAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ReservationAvailabilitySlotDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReservationAvailabilitySlotDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'available'), 'Required key "ReservationAvailabilitySlotDTO[available]" is missing from JSON.');
        assert(json[r'available'] != null, 'Required key "ReservationAvailabilitySlotDTO[available]" has a null value in JSON.');
        assert(json.containsKey(r'label'), 'Required key "ReservationAvailabilitySlotDTO[label]" is missing from JSON.');
        assert(json[r'label'] != null, 'Required key "ReservationAvailabilitySlotDTO[label]" has a null value in JSON.');
        assert(json.containsKey(r'starts_at'), 'Required key "ReservationAvailabilitySlotDTO[starts_at]" is missing from JSON.');
        assert(json[r'starts_at'] != null, 'Required key "ReservationAvailabilitySlotDTO[starts_at]" has a null value in JSON.');
        return true;
      }());

      return ReservationAvailabilitySlotDTO(
        available: mapValueOfType<bool>(json, r'available')!,
        label: mapValueOfType<String>(json, r'label')!,
        startsAt: mapDateTime(json, r'starts_at', r'')!,
      );
    }
    return null;
  }

  static List<ReservationAvailabilitySlotDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReservationAvailabilitySlotDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReservationAvailabilitySlotDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReservationAvailabilitySlotDTO> mapFromJson(dynamic json) {
    final map = <String, ReservationAvailabilitySlotDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReservationAvailabilitySlotDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReservationAvailabilitySlotDTO-objects as value to a dart map
  static Map<String, List<ReservationAvailabilitySlotDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReservationAvailabilitySlotDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReservationAvailabilitySlotDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'available',
    'label',
    'starts_at',
  };
}

