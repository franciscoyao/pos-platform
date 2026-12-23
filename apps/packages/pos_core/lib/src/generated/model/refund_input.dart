//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RefundInput {
  /// Returns a new [RefundInput] instance.
  RefundInput({
    required this.amountCents,
    required this.authorizedBy,
    required this.idempotencyKey,
    required this.paymentId,
    required this.reason,
  });

  int amountCents;

  String authorizedBy;

  String idempotencyKey;

  String paymentId;

  String reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RefundInput &&
    other.amountCents == amountCents &&
    other.authorizedBy == authorizedBy &&
    other.idempotencyKey == idempotencyKey &&
    other.paymentId == paymentId &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amountCents.hashCode) +
    (authorizedBy.hashCode) +
    (idempotencyKey.hashCode) +
    (paymentId.hashCode) +
    (reason.hashCode);

  @override
  String toString() => 'RefundInput[amountCents=$amountCents, authorizedBy=$authorizedBy, idempotencyKey=$idempotencyKey, paymentId=$paymentId, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount_cents'] = this.amountCents;
      json[r'authorized_by'] = this.authorizedBy;
      json[r'idempotency_key'] = this.idempotencyKey;
      json[r'payment_id'] = this.paymentId;
      json[r'reason'] = this.reason;
    return json;
  }

  /// Returns a new [RefundInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RefundInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount_cents'), 'Required key "RefundInput[amount_cents]" is missing from JSON.');
        assert(json[r'amount_cents'] != null, 'Required key "RefundInput[amount_cents]" has a null value in JSON.');
        assert(json.containsKey(r'authorized_by'), 'Required key "RefundInput[authorized_by]" is missing from JSON.');
        assert(json[r'authorized_by'] != null, 'Required key "RefundInput[authorized_by]" has a null value in JSON.');
        assert(json.containsKey(r'idempotency_key'), 'Required key "RefundInput[idempotency_key]" is missing from JSON.');
        assert(json[r'idempotency_key'] != null, 'Required key "RefundInput[idempotency_key]" has a null value in JSON.');
        assert(json.containsKey(r'payment_id'), 'Required key "RefundInput[payment_id]" is missing from JSON.');
        assert(json[r'payment_id'] != null, 'Required key "RefundInput[payment_id]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "RefundInput[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "RefundInput[reason]" has a null value in JSON.');
        return true;
      }());

      return RefundInput(
        amountCents: mapValueOfType<int>(json, r'amount_cents')!,
        authorizedBy: mapValueOfType<String>(json, r'authorized_by')!,
        idempotencyKey: mapValueOfType<String>(json, r'idempotency_key')!,
        paymentId: mapValueOfType<String>(json, r'payment_id')!,
        reason: mapValueOfType<String>(json, r'reason')!,
      );
    }
    return null;
  }

  static List<RefundInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RefundInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RefundInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RefundInput> mapFromJson(dynamic json) {
    final map = <String, RefundInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RefundInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RefundInput-objects as value to a dart map
  static Map<String, List<RefundInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RefundInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RefundInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount_cents',
    'authorized_by',
    'idempotency_key',
    'payment_id',
    'reason',
  };
}

