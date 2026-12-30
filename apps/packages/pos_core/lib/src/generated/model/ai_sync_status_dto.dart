//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AiSyncStatusDTO {
  /// Returns a new [AiSyncStatusDTO] instance.
  AiSyncStatusDTO({
    this.cursors = const [],
    this.operations = const [],
    required this.restaurantId,
  });

  List<AiSyncCursorDTO>? cursors;

  List<AiSyncOperationDTO>? operations;

  String restaurantId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiSyncStatusDTO &&
    _deepEquality.equals(other.cursors, cursors) &&
    _deepEquality.equals(other.operations, operations) &&
    other.restaurantId == restaurantId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (cursors == null ? 0 : cursors!.hashCode) +
    (operations == null ? 0 : operations!.hashCode) +
    (restaurantId.hashCode);

  @override
  String toString() => 'AiSyncStatusDTO[cursors=$cursors, operations=$operations, restaurantId=$restaurantId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.cursors != null) {
      json[r'cursors'] = this.cursors;
    } else {
      json[r'cursors'] = null;
    }
    if (this.operations != null) {
      json[r'operations'] = this.operations;
    } else {
      json[r'operations'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
    return json;
  }

  /// Returns a new [AiSyncStatusDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiSyncStatusDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'cursors'), 'Required key "AiSyncStatusDTO[cursors]" is missing from JSON.');
        assert(json.containsKey(r'operations'), 'Required key "AiSyncStatusDTO[operations]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "AiSyncStatusDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "AiSyncStatusDTO[restaurant_id]" has a null value in JSON.');
        return true;
      }());

      return AiSyncStatusDTO(
        cursors: AiSyncCursorDTO.listFromJson(json[r'cursors']),
        operations: AiSyncOperationDTO.listFromJson(json[r'operations']),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
      );
    }
    return null;
  }

  static List<AiSyncStatusDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiSyncStatusDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiSyncStatusDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiSyncStatusDTO> mapFromJson(dynamic json) {
    final map = <String, AiSyncStatusDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiSyncStatusDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiSyncStatusDTO-objects as value to a dart map
  static Map<String, List<AiSyncStatusDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiSyncStatusDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiSyncStatusDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'cursors',
    'operations',
    'restaurant_id',
  };
}

