//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class EventDTO {
  /// Returns a new [EventDTO] instance.
  EventDTO({
    required this.createdAt,
    required this.id,
    required this.orderId,
    required this.payload,
    required this.sessionId,
    required this.type,
  });

  DateTime createdAt;

  int id;

  String? orderId;

  Object? payload;

  String? sessionId;

  String type;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EventDTO &&
    other.createdAt == createdAt &&
    other.id == id &&
    other.orderId == orderId &&
    other.payload == payload &&
    other.sessionId == sessionId &&
    other.type == type;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (id.hashCode) +
    (orderId == null ? 0 : orderId!.hashCode) +
    (payload == null ? 0 : payload!.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (type.hashCode);

  @override
  String toString() => 'EventDTO[createdAt=$createdAt, id=$id, orderId=$orderId, payload=$payload, sessionId=$sessionId, type=$type]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
    if (this.orderId != null) {
      json[r'order_id'] = this.orderId;
    } else {
      json[r'order_id'] = null;
    }
    if (this.payload != null) {
      json[r'payload'] = this.payload;
    } else {
      json[r'payload'] = null;
    }
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
      json[r'type'] = this.type;
    return json;
  }

  /// Returns a new [EventDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EventDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "EventDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "EventDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "EventDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "EventDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'order_id'), 'Required key "EventDTO[order_id]" is missing from JSON.');
        assert(json.containsKey(r'payload'), 'Required key "EventDTO[payload]" is missing from JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "EventDTO[session_id]" is missing from JSON.');
        assert(json.containsKey(r'type'), 'Required key "EventDTO[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "EventDTO[type]" has a null value in JSON.');
        return true;
      }());

      return EventDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<int>(json, r'id')!,
        orderId: mapValueOfType<String>(json, r'order_id'),
        payload: mapValueOfType<Object>(json, r'payload'),
        sessionId: mapValueOfType<String>(json, r'session_id'),
        type: mapValueOfType<String>(json, r'type')!,
      );
    }
    return null;
  }

  static List<EventDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EventDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EventDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EventDTO> mapFromJson(dynamic json) {
    final map = <String, EventDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EventDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EventDTO-objects as value to a dart map
  static Map<String, List<EventDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EventDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EventDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'id',
    'order_id',
    'payload',
    'session_id',
    'type',
  };
}

