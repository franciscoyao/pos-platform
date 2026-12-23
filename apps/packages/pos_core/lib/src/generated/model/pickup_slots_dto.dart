//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PickupSlotsDTO {
  /// Returns a new [PickupSlotsDTO] instance.
  PickupSlotsDTO({
    required this.date,
    this.slots = const [],
    required this.timezone,
  });

  String date;

  List<PickupSlotDTO>? slots;

  String timezone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PickupSlotsDTO &&
    other.date == date &&
    _deepEquality.equals(other.slots, slots) &&
    other.timezone == timezone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (date.hashCode) +
    (slots == null ? 0 : slots!.hashCode) +
    (timezone.hashCode);

  @override
  String toString() => 'PickupSlotsDTO[date=$date, slots=$slots, timezone=$timezone]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'date'] = this.date;
    if (this.slots != null) {
      json[r'slots'] = this.slots;
    } else {
      json[r'slots'] = null;
    }
      json[r'timezone'] = this.timezone;
    return json;
  }

  /// Returns a new [PickupSlotsDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PickupSlotsDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'date'), 'Required key "PickupSlotsDTO[date]" is missing from JSON.');
        assert(json[r'date'] != null, 'Required key "PickupSlotsDTO[date]" has a null value in JSON.');
        assert(json.containsKey(r'slots'), 'Required key "PickupSlotsDTO[slots]" is missing from JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "PickupSlotsDTO[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "PickupSlotsDTO[timezone]" has a null value in JSON.');
        return true;
      }());

      return PickupSlotsDTO(
        date: mapValueOfType<String>(json, r'date')!,
        slots: PickupSlotDTO.listFromJson(json[r'slots']),
        timezone: mapValueOfType<String>(json, r'timezone')!,
      );
    }
    return null;
  }

  static List<PickupSlotsDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PickupSlotsDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PickupSlotsDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PickupSlotsDTO> mapFromJson(dynamic json) {
    final map = <String, PickupSlotsDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PickupSlotsDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PickupSlotsDTO-objects as value to a dart map
  static Map<String, List<PickupSlotsDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PickupSlotsDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PickupSlotsDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'date',
    'slots',
    'timezone',
  };
}

