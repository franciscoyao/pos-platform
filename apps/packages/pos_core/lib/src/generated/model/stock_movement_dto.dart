//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StockMovementDTO {
  /// Returns a new [StockMovementDTO] instance.
  StockMovementDTO({
    required this.createdAt,
    required this.createdBy,
    required this.id,
    required this.idempotencyKey,
    required this.ingredientId,
    required this.ingredientName,
    required this.location,
    required this.movementType,
    required this.occurredAt,
    required this.quantityDelta,
    required this.reason,
    required this.restaurantId,
    required this.sourceRef,
    required this.sourceType,
    required this.unit,
    required this.unitCostCents,
  });

  DateTime createdAt;

  String? createdBy;

  String id;

  String idempotencyKey;

  String ingredientId;

  String ingredientName;

  String location;

  String movementType;

  DateTime occurredAt;

  String quantityDelta;

  String reason;

  String restaurantId;

  String sourceRef;

  String sourceType;

  String unit;

  int? unitCostCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StockMovementDTO &&
    other.createdAt == createdAt &&
    other.createdBy == createdBy &&
    other.id == id &&
    other.idempotencyKey == idempotencyKey &&
    other.ingredientId == ingredientId &&
    other.ingredientName == ingredientName &&
    other.location == location &&
    other.movementType == movementType &&
    other.occurredAt == occurredAt &&
    other.quantityDelta == quantityDelta &&
    other.reason == reason &&
    other.restaurantId == restaurantId &&
    other.sourceRef == sourceRef &&
    other.sourceType == sourceType &&
    other.unit == unit &&
    other.unitCostCents == unitCostCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (createdAt.hashCode) +
    (createdBy == null ? 0 : createdBy!.hashCode) +
    (id.hashCode) +
    (idempotencyKey.hashCode) +
    (ingredientId.hashCode) +
    (ingredientName.hashCode) +
    (location.hashCode) +
    (movementType.hashCode) +
    (occurredAt.hashCode) +
    (quantityDelta.hashCode) +
    (reason.hashCode) +
    (restaurantId.hashCode) +
    (sourceRef.hashCode) +
    (sourceType.hashCode) +
    (unit.hashCode) +
    (unitCostCents == null ? 0 : unitCostCents!.hashCode);

  @override
  String toString() => 'StockMovementDTO[createdAt=$createdAt, createdBy=$createdBy, id=$id, idempotencyKey=$idempotencyKey, ingredientId=$ingredientId, ingredientName=$ingredientName, location=$location, movementType=$movementType, occurredAt=$occurredAt, quantityDelta=$quantityDelta, reason=$reason, restaurantId=$restaurantId, sourceRef=$sourceRef, sourceType=$sourceType, unit=$unit, unitCostCents=$unitCostCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.createdBy != null) {
      json[r'created_by'] = this.createdBy;
    } else {
      json[r'created_by'] = null;
    }
      json[r'id'] = this.id;
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'ingredient_id'] = this.ingredientId;
      json[r'ingredient_name'] = this.ingredientName;
      json[r'location'] = this.location;
      json[r'movement_type'] = this.movementType;
      json[r'occurred_at'] = this.occurredAt.toUtc().toIso8601String();
      json[r'quantity_delta'] = this.quantityDelta;
      json[r'reason'] = this.reason;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'source_ref'] = this.sourceRef;
      json[r'source_type'] = this.sourceType;
      json[r'unit'] = this.unit;
    if (this.unitCostCents != null) {
      json[r'unit_cost_cents'] = this.unitCostCents;
    } else {
      json[r'unit_cost_cents'] = null;
    }
    return json;
  }

  /// Returns a new [StockMovementDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StockMovementDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'created_at'), 'Required key "StockMovementDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "StockMovementDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'created_by'), 'Required key "StockMovementDTO[created_by]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "StockMovementDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "StockMovementDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'idempotency_key'), 'Required key "StockMovementDTO[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "StockMovementDTO[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "StockMovementDTO[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "StockMovementDTO[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_name'), 'Required key "StockMovementDTO[ingredient_name]" is missing from JSON.');
        assert(json[r'ingredient_name'] != null, 'Required key "StockMovementDTO[ingredient_name]" has a null value in JSON.');
        assert(json.containsKey(r'location'), 'Required key "StockMovementDTO[location]" is missing from JSON.');
        assert(json[r'location'] != null, 'Required key "StockMovementDTO[location]" has a null value in JSON.');
        assert(json.containsKey(r'movement_type'), 'Required key "StockMovementDTO[movement_type]" is missing from JSON.');
        assert(json[r'movement_type'] != null, 'Required key "StockMovementDTO[movement_type]" has a null value in JSON.');
        assert(json.containsKey(r'occurred_at'), 'Required key "StockMovementDTO[occurred_at]" is missing from JSON.');
        assert(json[r'occurred_at'] != null, 'Required key "StockMovementDTO[occurred_at]" has a null value in JSON.');
        assert(json.containsKey(r'quantity_delta'), 'Required key "StockMovementDTO[quantity_delta]" is missing from JSON.');
        assert(json[r'quantity_delta'] != null, 'Required key "StockMovementDTO[quantity_delta]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "StockMovementDTO[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "StockMovementDTO[reason]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "StockMovementDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "StockMovementDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'source_ref'), 'Required key "StockMovementDTO[source_ref]" is missing from JSON.');
        assert(json[r'source_ref'] != null, 'Required key "StockMovementDTO[source_ref]" has a null value in JSON.');
        assert(json.containsKey(r'source_type'), 'Required key "StockMovementDTO[source_type]" is missing from JSON.');
        assert(json[r'source_type'] != null, 'Required key "StockMovementDTO[source_type]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "StockMovementDTO[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "StockMovementDTO[unit]" has a null value in JSON.');
        assert(json.containsKey(r'unit_cost_cents'), 'Required key "StockMovementDTO[unit_cost_cents]" is missing from JSON.');
        return true;
      }());

      return StockMovementDTO(
        createdAt: mapDateTime(json, r'created_at', r'')!,
        createdBy: mapValueOfType<String>(json, r'created_by'),
        id: mapValueOfType<String>(json, r'id')!,
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        ingredientName: mapValueOfType<String>(json, r'ingredient_name')!,
        location: mapValueOfType<String>(json, r'location')!,
        movementType: mapValueOfType<String>(json, r'movement_type')!,
        occurredAt: mapDateTime(json, r'occurred_at', r'')!,
        quantityDelta: mapValueOfType<String>(json, r'quantity_delta')!,
        reason: mapValueOfType<String>(json, r'reason')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        sourceRef: mapValueOfType<String>(json, r'source_ref')!,
        sourceType: mapValueOfType<String>(json, r'source_type')!,
        unit: mapValueOfType<String>(json, r'unit')!,
        unitCostCents: mapValueOfType<int>(json, r'unit_cost_cents'),
      );
    }
    return null;
  }

  static List<StockMovementDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StockMovementDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StockMovementDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StockMovementDTO> mapFromJson(dynamic json) {
    final map = <String, StockMovementDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StockMovementDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StockMovementDTO-objects as value to a dart map
  static Map<String, List<StockMovementDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StockMovementDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StockMovementDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'created_at',
    'created_by',
    'id',
    'idempotency_key',
    'ingredient_id',
    'ingredient_name',
    'location',
    'movement_type',
    'occurred_at',
    'quantity_delta',
    'reason',
    'restaurant_id',
    'source_ref',
    'source_type',
    'unit',
    'unit_cost_cents',
  };
}

