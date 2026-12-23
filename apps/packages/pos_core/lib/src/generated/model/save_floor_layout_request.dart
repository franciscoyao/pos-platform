//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SaveFloorLayoutRequest {
  /// Returns a new [SaveFloorLayoutRequest] instance.
  SaveFloorLayoutRequest({
    this.positions = const [],
  });

  List<Item2>? positions;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SaveFloorLayoutRequest &&
    _deepEquality.equals(other.positions, positions);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (positions == null ? 0 : positions!.hashCode);

  @override
  String toString() => 'SaveFloorLayoutRequest[positions=$positions]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.positions != null) {
      json[r'positions'] = this.positions;
    } else {
      json[r'positions'] = null;
    }
    return json;
  }

  /// Returns a new [SaveFloorLayoutRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SaveFloorLayoutRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'positions'), 'Required key "SaveFloorLayoutRequest[positions]" is missing from JSON.');
        return true;
      }());

      return SaveFloorLayoutRequest(
        positions: Item2.listFromJson(json[r'positions']),
      );
    }
    return null;
  }

  static List<SaveFloorLayoutRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SaveFloorLayoutRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SaveFloorLayoutRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SaveFloorLayoutRequest> mapFromJson(dynamic json) {
    final map = <String, SaveFloorLayoutRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SaveFloorLayoutRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SaveFloorLayoutRequest-objects as value to a dart map
  static Map<String, List<SaveFloorLayoutRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SaveFloorLayoutRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SaveFloorLayoutRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'positions',
  };
}

