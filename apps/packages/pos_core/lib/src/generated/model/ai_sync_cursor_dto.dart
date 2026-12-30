//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AiSyncCursorDTO {
  /// Returns a new [AiSyncCursorDTO] instance.
  AiSyncCursorDTO({
    required this.cursorValue,
    required this.lastSyncedAt,
    required this.restaurantId,
    required this.streamName,
  });

  String cursorValue;

  DateTime lastSyncedAt;

  String restaurantId;

  String streamName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiSyncCursorDTO &&
    other.cursorValue == cursorValue &&
    other.lastSyncedAt == lastSyncedAt &&
    other.restaurantId == restaurantId &&
    other.streamName == streamName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (cursorValue.hashCode) +
    (lastSyncedAt.hashCode) +
    (restaurantId.hashCode) +
    (streamName.hashCode);

  @override
  String toString() => 'AiSyncCursorDTO[cursorValue=$cursorValue, lastSyncedAt=$lastSyncedAt, restaurantId=$restaurantId, streamName=$streamName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'cursor_value'] = this.cursorValue;
      json[r'last_synced_at'] = this.lastSyncedAt.toUtc().toIso8601String();
      json[r'restaurant_id'] = this.restaurantId;
      json[r'stream_name'] = this.streamName;
    return json;
  }

  /// Returns a new [AiSyncCursorDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiSyncCursorDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'cursor_value'), 'Required key "AiSyncCursorDTO[cursor_value]" is missing from JSON.');
        assert(json[r'cursor_value'] != null, 'Required key "AiSyncCursorDTO[cursor_value]" has a null value in JSON.');
        assert(json.containsKey(r'last_synced_at'), 'Required key "AiSyncCursorDTO[last_synced_at]" is missing from JSON.');
        assert(json[r'last_synced_at'] != null, 'Required key "AiSyncCursorDTO[last_synced_at]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "AiSyncCursorDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "AiSyncCursorDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'stream_name'), 'Required key "AiSyncCursorDTO[stream_name]" is missing from JSON.');
        assert(json[r'stream_name'] != null, 'Required key "AiSyncCursorDTO[stream_name]" has a null value in JSON.');
        return true;
      }());

      return AiSyncCursorDTO(
        cursorValue: mapValueOfType<String>(json, r'cursor_value')!,
        lastSyncedAt: mapDateTime(json, r'last_synced_at', r'')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        streamName: mapValueOfType<String>(json, r'stream_name')!,
      );
    }
    return null;
  }

  static List<AiSyncCursorDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiSyncCursorDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiSyncCursorDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiSyncCursorDTO> mapFromJson(dynamic json) {
    final map = <String, AiSyncCursorDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiSyncCursorDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiSyncCursorDTO-objects as value to a dart map
  static Map<String, List<AiSyncCursorDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiSyncCursorDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiSyncCursorDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'cursor_value',
    'last_synced_at',
    'restaurant_id',
    'stream_name',
  };
}

