//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AiSyncOperationDTO {
  /// Returns a new [AiSyncOperationDTO] instance.
  AiSyncOperationDTO({
    required this.createdAt,
    required this.errorDetail,
    required this.id,
    required this.idempotencyKey,
    required this.operationType,
    required this.restaurantId,
    required this.resultRef,
    required this.status,
  });

  DateTime createdAt;

  String errorDetail;

  String id;

  String idempotencyKey;

  String operationType;

  String restaurantId;

  String resultRef;

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AiSyncOperationDTO &&
    other.createdAt == createdAt &&
    other.errorDetail == errorDetail &&
    other.id == id &&
    other.idempotencyKey == idempotencyKey &&
    other.operationType == operationType &&
    other.restaurantId == restaurantId &&
    other.resultRef == resultRef &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (errorDetail.hashCode) +
    (id.hashCode) +
    (idempotencyKey.hashCode) +
    (operationType.hashCode) +
    (restaurantId.hashCode) +
    (resultRef.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'AiSyncOperationDTO[createdAt=$createdAt, errorDetail=$errorDetail, id=$id, idempotencyKey=$idempotencyKey, operationType=$operationType, restaurantId=$restaurantId, resultRef=$resultRef, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'error_detail'] = this.errorDetail;
      json[r'id'] = this.id;
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'operation_type'] = this.operationType;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'result_ref'] = this.resultRef;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [AiSyncOperationDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AiSyncOperationDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "AiSyncOperationDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "AiSyncOperationDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'error_detail'), 'Required key "AiSyncOperationDTO[error_detail]" is missing from JSON.');
        assert(json[r'error_detail'] != null, 'Required key "AiSyncOperationDTO[error_detail]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "AiSyncOperationDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "AiSyncOperationDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'idempotency_key'), 'Required key "AiSyncOperationDTO[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "AiSyncOperationDTO[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'operation_type'), 'Required key "AiSyncOperationDTO[operation_type]" is missing from JSON.');
        assert(json[r'operation_type'] != null, 'Required key "AiSyncOperationDTO[operation_type]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "AiSyncOperationDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "AiSyncOperationDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'result_ref'), 'Required key "AiSyncOperationDTO[result_ref]" is missing from JSON.');
        assert(json[r'result_ref'] != null, 'Required key "AiSyncOperationDTO[result_ref]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "AiSyncOperationDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "AiSyncOperationDTO[status]" has a null value in JSON.');
        return true;
      }());

      return AiSyncOperationDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        errorDetail: mapValueOfType<String>(json, r'error_detail')!,
        id: mapValueOfType<String>(json, r'id')!,
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        operationType: mapValueOfType<String>(json, r'operation_type')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        resultRef: mapValueOfType<String>(json, r'result_ref')!,
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<AiSyncOperationDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AiSyncOperationDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AiSyncOperationDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AiSyncOperationDTO> mapFromJson(dynamic json) {
    final map = <String, AiSyncOperationDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AiSyncOperationDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AiSyncOperationDTO-objects as value to a dart map
  static Map<String, List<AiSyncOperationDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AiSyncOperationDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AiSyncOperationDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'error_detail',
    'id',
    'idempotency_key',
    'operation_type',
    'restaurant_id',
    'result_ref',
    'status',
  };
}

