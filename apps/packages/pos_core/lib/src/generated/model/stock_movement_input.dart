//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StockMovementInput {
  /// Returns a new [StockMovementInput] instance.
  StockMovementInput({
    required this.idempotencyKey,
    required this.ingredientId,
    this.location,
    required this.movementType,
    this.occurredAt,
    required this.quantityDelta,
    this.reason,
    this.sourceRef,
    this.sourceType,
    this.unit,
    this.unitCostCents,
  });

  String idempotencyKey;

  String ingredientId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? location;

  String movementType;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? occurredAt;

  String quantityDelta;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reason;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sourceRef;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sourceType;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? unit;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? unitCostCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StockMovementInput &&
    other.idempotencyKey == idempotencyKey &&
    other.ingredientId == ingredientId &&
    other.location == location &&
    other.movementType == movementType &&
    other.occurredAt == occurredAt &&
    other.quantityDelta == quantityDelta &&
    other.reason == reason &&
    other.sourceRef == sourceRef &&
    other.sourceType == sourceType &&
    other.unit == unit &&
    other.unitCostCents == unitCostCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (idempotencyKey.hashCode) +
    (ingredientId.hashCode) +
    (location == null ? 0 : location!.hashCode) +
    (movementType.hashCode) +
    (occurredAt == null ? 0 : occurredAt!.hashCode) +
    (quantityDelta.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (sourceRef == null ? 0 : sourceRef!.hashCode) +
    (sourceType == null ? 0 : sourceType!.hashCode) +
    (unit == null ? 0 : unit!.hashCode) +
    (unitCostCents == null ? 0 : unitCostCents!.hashCode);

  @override
  String toString() => 'StockMovementInput[idempotencyKey=$idempotencyKey, ingredientId=$ingredientId, location=$location, movementType=$movementType, occurredAt=$occurredAt, quantityDelta=$quantityDelta, reason=$reason, sourceRef=$sourceRef, sourceType=$sourceType, unit=$unit, unitCostCents=$unitCostCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'ingredient_id'] = this.ingredientId;
    if (this.location != null) {
      json[r'location'] = this.location;
    } else {
      json[r'location'] = null;
    }
      json[r'movement_type'] = this.movementType;
    if (this.occurredAt != null) {
      json[r'occurred_at'] = this.occurredAt!.toUtc().toIso8601String();
    } else {
      json[r'occurred_at'] = null;
    }
      json[r'quantity_delta'] = this.quantityDelta;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
    if (this.sourceRef != null) {
      json[r'source_ref'] = this.sourceRef;
    } else {
      json[r'source_ref'] = null;
    }
    if (this.sourceType != null) {
      json[r'source_type'] = this.sourceType;
    } else {
      json[r'source_type'] = null;
    }
    if (this.unit != null) {
      json[r'unit'] = this.unit;
    } else {
      json[r'unit'] = null;
    }
    if (this.unitCostCents != null) {
      json[r'unit_cost_cents'] = this.unitCostCents;
    } else {
      json[r'unit_cost_cents'] = null;
    }
    return json;
  }

  /// Returns a new [StockMovementInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StockMovementInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'idempotency_key'), 'Required key "StockMovementInput[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "StockMovementInput[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'ingredient_id'), 'Required key "StockMovementInput[ingredient_id]" is missing from JSON.');
        assert(json[r'ingredient_id'] != null, 'Required key "StockMovementInput[ingredient_id]" has a null value in JSON.');
        assert(json.containsKey(r'movement_type'), 'Required key "StockMovementInput[movement_type]" is missing from JSON.');
        assert(json[r'movement_type'] != null, 'Required key "StockMovementInput[movement_type]" has a null value in JSON.');
        assert(json.containsKey(r'quantity_delta'), 'Required key "StockMovementInput[quantity_delta]" is missing from JSON.');
        assert(json[r'quantity_delta'] != null, 'Required key "StockMovementInput[quantity_delta]" has a null value in JSON.');
        return true;
      }());

      return StockMovementInput(
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        ingredientId: mapValueOfType<String>(json, r'ingredient_id')!,
        location: mapValueOfType<String>(json, r'location'),
        movementType: mapValueOfType<String>(json, r'movement_type')!,
        occurredAt: mapDateTime(json, r'occurred_at', r''),
        quantityDelta: mapValueOfType<String>(json, r'quantity_delta')!,
        reason: mapValueOfType<String>(json, r'reason'),
        sourceRef: mapValueOfType<String>(json, r'source_ref'),
        sourceType: mapValueOfType<String>(json, r'source_type'),
        unit: mapValueOfType<String>(json, r'unit'),
        unitCostCents: mapValueOfType<int>(json, r'unit_cost_cents'),
      );
    }
    return null;
  }

  static List<StockMovementInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StockMovementInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StockMovementInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StockMovementInput> mapFromJson(dynamic json) {
    final map = <String, StockMovementInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StockMovementInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StockMovementInput-objects as value to a dart map
  static Map<String, List<StockMovementInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StockMovementInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StockMovementInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'idempotency_key',
    'ingredient_id',
    'movement_type',
    'quantity_delta',
  };
}

