//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicTakeawayBody {
  /// Returns a new [PublicTakeawayBody] instance.
  PublicTakeawayBody({
    this.customerEmail,
    required this.customerName,
    this.customerNif,
    required this.customerPhone,
    this.items = const [],
    required this.notes,
    required this.pickupAt,
    required this.submissionId,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? customerEmail;

  String customerName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? customerNif;

  String customerPhone;

  List<OrderItemInput>? items;

  String notes;

  String pickupAt;

  String submissionId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicTakeawayBody &&
    other.customerEmail == customerEmail &&
    other.customerName == customerName &&
    other.customerNif == customerNif &&
    other.customerPhone == customerPhone &&
    _deepEquality.equals(other.items, items) &&
    other.notes == notes &&
    other.pickupAt == pickupAt &&
    other.submissionId == submissionId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (customerEmail == null ? 0 : customerEmail!.hashCode) +
    (customerName.hashCode) +
    (customerNif == null ? 0 : customerNif!.hashCode) +
    (customerPhone.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (notes.hashCode) +
    (pickupAt.hashCode) +
    (submissionId.hashCode);

  @override
  String toString() => 'PublicTakeawayBody[customerEmail=$customerEmail, customerName=$customerName, customerNif=$customerNif, customerPhone=$customerPhone, items=$items, notes=$notes, pickupAt=$pickupAt, submissionId=$submissionId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.customerEmail != null) {
      json[r'customer_email'] = this.customerEmail;
    } else {
      json[r'customer_email'] = null;
    }
      json[r'customer_name'] = this.customerName;
    if (this.customerNif != null) {
      json[r'customer_nif'] = this.customerNif;
    } else {
      json[r'customer_nif'] = null;
    }
      json[r'customer_phone'] = this.customerPhone;
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'notes'] = this.notes;
      json[r'pickup_at'] = this.pickupAt;
      json[r'submission_id'] = this.submissionId;
    return json;
  }

  /// Returns a new [PublicTakeawayBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicTakeawayBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'customer_name'), 'Required key "PublicTakeawayBody[customer_name]" is missing from JSON.');
        assert(json[r'customer_name'] != null, 'Required key "PublicTakeawayBody[customer_name]" has a null value in JSON.');
        assert(json.containsKey(r'customer_phone'), 'Required key "PublicTakeawayBody[customer_phone]" is missing from JSON.');
        assert(json[r'customer_phone'] != null, 'Required key "PublicTakeawayBody[customer_phone]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "PublicTakeawayBody[items]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "PublicTakeawayBody[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "PublicTakeawayBody[notes]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_at'), 'Required key "PublicTakeawayBody[pickup_at]" is missing from JSON.');
        assert(json[r'pickup_at'] != null, 'Required key "PublicTakeawayBody[pickup_at]" has a null value in JSON.');
        assert(json.containsKey(r'submission_id'), 'Required key "PublicTakeawayBody[submission_id]" is missing from JSON.');
        assert(json[r'submission_id'] != null, 'Required key "PublicTakeawayBody[submission_id]" has a null value in JSON.');
        return true;
      }());

      return PublicTakeawayBody(
        customerEmail: mapValueOfType<String>(json, r'customer_email'),
        customerName: mapValueOfType<String>(json, r'customer_name')!,
        customerNif: mapValueOfType<String>(json, r'customer_nif'),
        customerPhone: mapValueOfType<String>(json, r'customer_phone')!,
        items: OrderItemInput.listFromJson(json[r'items']),
        notes: mapValueOfType<String>(json, r'notes')!,
        pickupAt: mapValueOfType<String>(json, r'pickup_at')!,
        submissionId: mapValueOfType<String>(json, r'submission_id')!,
      );
    }
    return null;
  }

  static List<PublicTakeawayBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicTakeawayBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicTakeawayBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicTakeawayBody> mapFromJson(dynamic json) {
    final map = <String, PublicTakeawayBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicTakeawayBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicTakeawayBody-objects as value to a dart map
  static Map<String, List<PublicTakeawayBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicTakeawayBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicTakeawayBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'customer_name',
    'customer_phone',
    'items',
    'notes',
    'pickup_at',
    'submission_id',
  };
}

