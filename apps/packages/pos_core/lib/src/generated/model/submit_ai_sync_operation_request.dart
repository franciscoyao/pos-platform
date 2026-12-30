//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SubmitAISyncOperationRequest {
  /// Returns a new [SubmitAISyncOperationRequest] instance.
  SubmitAISyncOperationRequest({
    required this.idempotencyKey,
    required this.operationType,
    required this.payload,
    required this.restaurantId,
  });

  String idempotencyKey;

  String operationType;

  Object? payload;

  String restaurantId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SubmitAISyncOperationRequest &&
    other.idempotencyKey == idempotencyKey &&
    other.operationType == operationType &&
    other.payload == payload &&
    other.restaurantId == restaurantId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (idempotencyKey.hashCode) +
    (operationType.hashCode) +
    (payload == null ? 0 : payload!.hashCode) +
    (restaurantId.hashCode);

  @override
  String toString() => 'SubmitAISyncOperationRequest[idempotencyKey=$idempotencyKey, operationType=$operationType, payload=$payload, restaurantId=$restaurantId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'operation_type'] = this.operationType;
    if (this.payload != null) {
      json[r'payload'] = this.payload;
    } else {
      json[r'payload'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
    return json;
  }

  /// Returns a new [SubmitAISyncOperationRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SubmitAISyncOperationRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'idempotency_key'), 'Required key "SubmitAISyncOperationRequest[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "SubmitAISyncOperationRequest[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'operation_type'), 'Required key "SubmitAISyncOperationRequest[operation_type]" is missing from JSON.');
        assert(json[r'operation_type'] != null, 'Required key "SubmitAISyncOperationRequest[operation_type]" has a null value in JSON.');
        assert(json.containsKey(r'payload'), 'Required key "SubmitAISyncOperationRequest[payload]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "SubmitAISyncOperationRequest[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "SubmitAISyncOperationRequest[restaurant_id]" has a null value in JSON.');
        return true;
      }());

      return SubmitAISyncOperationRequest(
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        operationType: mapValueOfType<String>(json, r'operation_type')!,
        payload: mapValueOfType<Object>(json, r'payload'),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
      );
    }
    return null;
  }

  static List<SubmitAISyncOperationRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SubmitAISyncOperationRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SubmitAISyncOperationRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SubmitAISyncOperationRequest> mapFromJson(dynamic json) {
    final map = <String, SubmitAISyncOperationRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SubmitAISyncOperationRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SubmitAISyncOperationRequest-objects as value to a dart map
  static Map<String, List<SubmitAISyncOperationRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SubmitAISyncOperationRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SubmitAISyncOperationRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'idempotency_key',
    'operation_type',
    'payload',
    'restaurant_id',
  };
}

