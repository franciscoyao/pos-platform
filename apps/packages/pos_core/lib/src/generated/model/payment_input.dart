//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PaymentInput {
  /// Returns a new [PaymentInput] instance.
  PaymentInput({
    this.allocations = const [],
    required this.amountCents,
    required this.idempotencyKey,
    required this.method,
    required this.reference,
    required this.tenderedCents,
  });

  List<Item3>? allocations;

  int amountCents;

  String idempotencyKey;

  String method;

  String reference;

  int? tenderedCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PaymentInput &&
    _deepEquality.equals(other.allocations, allocations) &&
    other.amountCents == amountCents &&
    other.idempotencyKey == idempotencyKey &&
    other.method == method &&
    other.reference == reference &&
    other.tenderedCents == tenderedCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allocations == null ? 0 : allocations!.hashCode) +
    (amountCents.hashCode) +
    (idempotencyKey.hashCode) +
    (method.hashCode) +
    (reference.hashCode) +
    (tenderedCents == null ? 0 : tenderedCents!.hashCode);

  @override
  String toString() => 'PaymentInput[allocations=$allocations, amountCents=$amountCents, idempotencyKey=$idempotencyKey, method=$method, reference=$reference, tenderedCents=$tenderedCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.allocations != null) {
      json[r'allocations'] = this.allocations;
    } else {
      json[r'allocations'] = null;
    }
      json[r'amount_cents'] = this.amountCents;
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'method'] = this.method;
      json[r'reference'] = this.reference;
    if (this.tenderedCents != null) {
      json[r'tendered_cents'] = this.tenderedCents;
    } else {
      json[r'tendered_cents'] = null;
    }
    return json;
  }

  /// Returns a new [PaymentInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PaymentInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'allocations'), 'Required key "PaymentInput[allocations]" is missing from JSON.');
        assert(json.containsKey(r'amount_cents'), 'Required key "PaymentInput[amount_cents]" is missing from JSON.');
        assert(json[r'amount_cents'] != null, 'Required key "PaymentInput[amount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'idempotency_key'), 'Required key "PaymentInput[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "PaymentInput[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'method'), 'Required key "PaymentInput[method]" is missing from JSON.');
        assert(json[r'method'] != null, 'Required key "PaymentInput[method]" has a null value in JSON.');
        assert(json.containsKey(r'reference'), 'Required key "PaymentInput[reference]" is missing from JSON.');
        assert(json[r'reference'] != null, 'Required key "PaymentInput[reference]" has a null value in JSON.');
        assert(json.containsKey(r'tendered_cents'), 'Required key "PaymentInput[tendered_cents]" is missing from JSON.');
        return true;
      }());

      return PaymentInput(
        allocations: Item3.listFromJson(json[r'allocations']),
        amountCents: mapValueOfType<int>(json, r'amount_cents')!,
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        method: mapValueOfType<String>(json, r'method')!,
        reference: mapValueOfType<String>(json, r'reference')!,
        tenderedCents: mapValueOfType<int>(json, r'tendered_cents'),
      );
    }
    return null;
  }

  static List<PaymentInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PaymentInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PaymentInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PaymentInput> mapFromJson(dynamic json) {
    final map = <String, PaymentInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PaymentInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PaymentInput-objects as value to a dart map
  static Map<String, List<PaymentInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PaymentInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PaymentInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'allocations',
    'amount_cents',
    'idempotency_key',
    'method',
    'reference',
    'tendered_cents',
  };
}

