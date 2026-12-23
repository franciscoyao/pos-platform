//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReservationAvailabilityDTO {
  /// Returns a new [ReservationAvailabilityDTO] instance.
  ReservationAvailabilityDTO({
    required this.date,
    required this.durationMinutes,
    required this.partySize,
    this.slots = const [],
    required this.timezone,
  });

  String date;

  int durationMinutes;

  int partySize;

  List<ReservationAvailabilitySlotDTO>? slots;

  String timezone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReservationAvailabilityDTO &&
    other.date == date &&
    other.durationMinutes == durationMinutes &&
    other.partySize == partySize &&
    _deepEquality.equals(other.slots, slots) &&
    other.timezone == timezone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (date.hashCode) +
    (durationMinutes.hashCode) +
    (partySize.hashCode) +
    (slots == null ? 0 : slots!.hashCode) +
    (timezone.hashCode);

  @override
  String toString() => 'ReservationAvailabilityDTO[date=$date, durationMinutes=$durationMinutes, partySize=$partySize, slots=$slots, timezone=$timezone]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'date'] = this.date;
      json[r'duration_minutes'] = this.durationMinutes;
      json[r'party_size'] = this.partySize;
    if (this.slots != null) {
      json[r'slots'] = this.slots;
    } else {
      json[r'slots'] = null;
    }
      json[r'timezone'] = this.timezone;
    return json;
  }

  /// Returns a new [ReservationAvailabilityDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReservationAvailabilityDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'date'), 'Required key "ReservationAvailabilityDTO[date]" is missing from JSON.');
        assert(json[r'date'] != null, 'Required key "ReservationAvailabilityDTO[date]" has a null value in JSON.');
        assert(json.containsKey(r'duration_minutes'), 'Required key "ReservationAvailabilityDTO[duration_minutes]" is missing from JSON.');
        assert(json[r'duration_minutes'] != null, 'Required key "ReservationAvailabilityDTO[duration_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'party_size'), 'Required key "ReservationAvailabilityDTO[party_size]" is missing from JSON.');
        assert(json[r'party_size'] != null, 'Required key "ReservationAvailabilityDTO[party_size]" has a null value in JSON.');
        assert(json.containsKey(r'slots'), 'Required key "ReservationAvailabilityDTO[slots]" is missing from JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "ReservationAvailabilityDTO[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "ReservationAvailabilityDTO[timezone]" has a null value in JSON.');
        return true;
      }());

      return ReservationAvailabilityDTO(
        date: mapValueOfType<String>(json, r'date')!,
        durationMinutes: mapValueOfType<int>(json, r'duration_minutes')!,
        partySize: mapValueOfType<int>(json, r'party_size')!,
        slots: ReservationAvailabilitySlotDTO.listFromJson(json[r'slots']),
        timezone: mapValueOfType<String>(json, r'timezone')!,
      );
    }
    return null;
  }

  static List<ReservationAvailabilityDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReservationAvailabilityDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReservationAvailabilityDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReservationAvailabilityDTO> mapFromJson(dynamic json) {
    final map = <String, ReservationAvailabilityDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReservationAvailabilityDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReservationAvailabilityDTO-objects as value to a dart map
  static Map<String, List<ReservationAvailabilityDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReservationAvailabilityDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReservationAvailabilityDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'date',
    'duration_minutes',
    'party_size',
    'slots',
    'timezone',
  };
}

