//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class UpdateTableRequest {
  /// Returns a new [UpdateTableRequest] instance.
  UpdateTableRequest({
    required this.capacity,
    required this.height,
    required this.label,
    required this.width,
    required this.zoneId,
  });

  int capacity;

  int height;

  String label;

  int width;

  String zoneId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateTableRequest &&
    other.capacity == capacity &&
    other.height == height &&
    other.label == label &&
    other.width == width &&
    other.zoneId == zoneId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (capacity.hashCode) +
    (height.hashCode) +
    (label.hashCode) +
    (width.hashCode) +
    (zoneId.hashCode);

  @override
  String toString() => 'UpdateTableRequest[capacity=$capacity, height=$height, label=$label, width=$width, zoneId=$zoneId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'capacity'] = this.capacity;
      json[r'height'] = this.height;
      json[r'label'] = this.label;
      json[r'width'] = this.width;
      json[r'zone_id'] = this.zoneId;
    return json;
  }

  /// Returns a new [UpdateTableRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateTableRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'capacity'), 'Required key "UpdateTableRequest[capacity]" is missing from JSON.');
        assert(json[r'capacity'] != null, 'Required key "UpdateTableRequest[capacity]" has a null value in JSON.');
        assert(json.containsKey(r'height'), 'Required key "UpdateTableRequest[height]" is missing from JSON.');
        assert(json[r'height'] != null, 'Required key "UpdateTableRequest[height]" has a null value in JSON.');
        assert(json.containsKey(r'label'), 'Required key "UpdateTableRequest[label]" is missing from JSON.');
        assert(json[r'label'] != null, 'Required key "UpdateTableRequest[label]" has a null value in JSON.');
        assert(json.containsKey(r'width'), 'Required key "UpdateTableRequest[width]" is missing from JSON.');
        assert(json[r'width'] != null, 'Required key "UpdateTableRequest[width]" has a null value in JSON.');
        assert(json.containsKey(r'zone_id'), 'Required key "UpdateTableRequest[zone_id]" is missing from JSON.');
        assert(json[r'zone_id'] != null, 'Required key "UpdateTableRequest[zone_id]" has a null value in JSON.');
        return true;
      }());

      return UpdateTableRequest(
        capacity: mapValueOfType<int>(json, r'capacity')!,
        height: mapValueOfType<int>(json, r'height')!,
        label: mapValueOfType<String>(json, r'label')!,
        width: mapValueOfType<int>(json, r'width')!,
        zoneId: mapValueOfType<String>(json, r'zone_id')!,
      );
    }
    return null;
  }

  static List<UpdateTableRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateTableRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateTableRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateTableRequest> mapFromJson(dynamic json) {
    final map = <String, UpdateTableRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateTableRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateTableRequest-objects as value to a dart map
  static Map<String, List<UpdateTableRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateTableRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateTableRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'capacity',
    'height',
    'label',
    'width',
    'zone_id',
  };
}

