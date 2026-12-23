//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class GetCurrentShiftResponse {
  /// Returns a new [GetCurrentShiftResponse] instance.
  GetCurrentShiftResponse({
    required this.shift,
  });

  ShiftDetailDTO shift;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GetCurrentShiftResponse &&
    other.shift == shift;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (shift.hashCode);

  @override
  String toString() => 'GetCurrentShiftResponse[shift=$shift]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'shift'] = this.shift;
    return json;
  }

  /// Returns a new [GetCurrentShiftResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GetCurrentShiftResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'shift'), 'Required key "GetCurrentShiftResponse[shift]" is missing from JSON.');
        assert(json[r'shift'] != null, 'Required key "GetCurrentShiftResponse[shift]" has a null value in JSON.');
        return true;
      }());

      return GetCurrentShiftResponse(
        shift: ShiftDetailDTO.fromJson(json[r'shift'])!,
      );
    }
    return null;
  }

  static List<GetCurrentShiftResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GetCurrentShiftResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GetCurrentShiftResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GetCurrentShiftResponse> mapFromJson(dynamic json) {
    final map = <String, GetCurrentShiftResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GetCurrentShiftResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GetCurrentShiftResponse-objects as value to a dart map
  static Map<String, List<GetCurrentShiftResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GetCurrentShiftResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GetCurrentShiftResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'shift',
  };
}

