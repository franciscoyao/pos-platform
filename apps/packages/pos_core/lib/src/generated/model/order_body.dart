//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class OrderBody {
  /// Returns a new [OrderBody] instance.
  OrderBody({
    this.items = const [],
    required this.notes,
    required this.sessionId,
    required this.submissionId,
    required this.type,
  });

  List<OrderItemInput>? items;

  String notes;

  String sessionId;

  String submissionId;

  String type;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OrderBody &&
    _deepEquality.equals(other.items, items) &&
    other.notes == notes &&
    other.sessionId == sessionId &&
    other.submissionId == submissionId &&
    other.type == type;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items == null ? 0 : items!.hashCode) +
    (notes.hashCode) +
    (sessionId.hashCode) +
    (submissionId.hashCode) +
    (type.hashCode);

  @override
  String toString() => 'OrderBody[items=$items, notes=$notes, sessionId=$sessionId, submissionId=$submissionId, type=$type]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'notes'] = this.notes;
      json[r'session_id'] = this.sessionId;
      json[r'submission_id'] = this.submissionId;
      json[r'type'] = this.type;
    return json;
  }

  /// Returns a new [OrderBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OrderBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'items'), 'Required key "OrderBody[items]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "OrderBody[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "OrderBody[notes]" has a null value in JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "OrderBody[session_id]" is missing from JSON.');
        assert(json[r'session_id'] != null, 'Required key "OrderBody[session_id]" has a null value in JSON.');
        assert(json.containsKey(r'submission_id'), 'Required key "OrderBody[submission_id]" is missing from JSON.');
        assert(json[r'submission_id'] != null, 'Required key "OrderBody[submission_id]" has a null value in JSON.');
        assert(json.containsKey(r'type'), 'Required key "OrderBody[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "OrderBody[type]" has a null value in JSON.');
        return true;
      }());

      return OrderBody(
        items: OrderItemInput.listFromJson(json[r'items']),
        notes: mapValueOfType<String>(json, r'notes')!,
        sessionId: mapValueOfType<String>(json, r'session_id')!,
        submissionId: mapValueOfType<String>(json, r'submission_id')!,
        type: mapValueOfType<String>(json, r'type')!,
      );
    }
    return null;
  }

  static List<OrderBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OrderBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OrderBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OrderBody> mapFromJson(dynamic json) {
    final map = <String, OrderBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OrderBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OrderBody-objects as value to a dart map
  static Map<String, List<OrderBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OrderBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OrderBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'notes',
    'session_id',
    'submission_id',
    'type',
  };
}

