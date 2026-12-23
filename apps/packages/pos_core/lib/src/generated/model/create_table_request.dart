//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CreateTableRequest {
  /// Returns a new [CreateTableRequest] instance.
  CreateTableRequest({
    required this.capacity,
    required this.height,
    required this.label,
    required this.positionX,
    required this.positionY,
    required this.width,
  });

  int capacity;

  int height;

  String label;

  int positionX;

  int positionY;

  int width;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateTableRequest &&
    other.capacity == capacity &&
    other.height == height &&
    other.label == label &&
    other.positionX == positionX &&
    other.positionY == positionY &&
    other.width == width;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (capacity.hashCode) +
    (height.hashCode) +
    (label.hashCode) +
    (positionX.hashCode) +
    (positionY.hashCode) +
    (width.hashCode);

  @override
  String toString() => 'CreateTableRequest[capacity=$capacity, height=$height, label=$label, positionX=$positionX, positionY=$positionY, width=$width]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'capacity'] = this.capacity;
      json[r'height'] = this.height;
      json[r'label'] = this.label;
      json[r'position_x'] = this.positionX;
      json[r'position_y'] = this.positionY;
      json[r'width'] = this.width;
    return json;
  }

  /// Returns a new [CreateTableRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateTableRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'capacity'), 'Required key "CreateTableRequest[capacity]" is missing from JSON.');
        assert(json[r'capacity'] != null, 'Required key "CreateTableRequest[capacity]" has a null value in JSON.');
        assert(json.containsKey(r'height'), 'Required key "CreateTableRequest[height]" is missing from JSON.');
        assert(json[r'height'] != null, 'Required key "CreateTableRequest[height]" has a null value in JSON.');
        assert(json.containsKey(r'label'), 'Required key "CreateTableRequest[label]" is missing from JSON.');
        assert(json[r'label'] != null, 'Required key "CreateTableRequest[label]" has a null value in JSON.');
        assert(json.containsKey(r'position_x'), 'Required key "CreateTableRequest[position_x]" is missing from JSON.');
        assert(json[r'position_x'] != null, 'Required key "CreateTableRequest[position_x]" has a null value in JSON.');
        assert(json.containsKey(r'position_y'), 'Required key "CreateTableRequest[position_y]" is missing from JSON.');
        assert(json[r'position_y'] != null, 'Required key "CreateTableRequest[position_y]" has a null value in JSON.');
        assert(json.containsKey(r'width'), 'Required key "CreateTableRequest[width]" is missing from JSON.');
        assert(json[r'width'] != null, 'Required key "CreateTableRequest[width]" has a null value in JSON.');
        return true;
      }());

      return CreateTableRequest(
        capacity: mapValueOfType<int>(json, r'capacity')!,
        height: mapValueOfType<int>(json, r'height')!,
        label: mapValueOfType<String>(json, r'label')!,
        positionX: mapValueOfType<int>(json, r'position_x')!,
        positionY: mapValueOfType<int>(json, r'position_y')!,
        width: mapValueOfType<int>(json, r'width')!,
      );
    }
    return null;
  }

  static List<CreateTableRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateTableRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateTableRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateTableRequest> mapFromJson(dynamic json) {
    final map = <String, CreateTableRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateTableRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateTableRequest-objects as value to a dart map
  static Map<String, List<CreateTableRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateTableRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateTableRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'capacity',
    'height',
    'label',
    'position_x',
    'position_y',
    'width',
  };
}

