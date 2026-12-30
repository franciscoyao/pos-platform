//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SupplierInputBody {
  /// Returns a new [SupplierInputBody] instance.
  SupplierInputBody({
    this.active,
    this.deliveryDays = const [],
    this.deliveryFeeCents,
    this.email,
    this.freeDeliveryThresholdCents,
    this.leadTimeDays,
    this.minOrderCents,
    required this.name,
    this.paymentTerms,
    this.phone,
    this.taxId,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? active;

  List<int>? deliveryDays;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? deliveryFeeCents;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? email;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? freeDeliveryThresholdCents;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? leadTimeDays;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? minOrderCents;

  String name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? paymentTerms;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? phone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? taxId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SupplierInputBody &&
    other.active == active &&
    _deepEquality.equals(other.deliveryDays, deliveryDays) &&
    other.deliveryFeeCents == deliveryFeeCents &&
    other.email == email &&
    other.freeDeliveryThresholdCents == freeDeliveryThresholdCents &&
    other.leadTimeDays == leadTimeDays &&
    other.minOrderCents == minOrderCents &&
    other.name == name &&
    other.paymentTerms == paymentTerms &&
    other.phone == phone &&
    other.taxId == taxId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active == null ? 0 : active!.hashCode) +
    (deliveryDays == null ? 0 : deliveryDays!.hashCode) +
    (deliveryFeeCents == null ? 0 : deliveryFeeCents!.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (freeDeliveryThresholdCents == null ? 0 : freeDeliveryThresholdCents!.hashCode) +
    (leadTimeDays == null ? 0 : leadTimeDays!.hashCode) +
    (minOrderCents == null ? 0 : minOrderCents!.hashCode) +
    (name.hashCode) +
    (paymentTerms == null ? 0 : paymentTerms!.hashCode) +
    (phone == null ? 0 : phone!.hashCode) +
    (taxId == null ? 0 : taxId!.hashCode);

  @override
  String toString() => 'SupplierInputBody[active=$active, deliveryDays=$deliveryDays, deliveryFeeCents=$deliveryFeeCents, email=$email, freeDeliveryThresholdCents=$freeDeliveryThresholdCents, leadTimeDays=$leadTimeDays, minOrderCents=$minOrderCents, name=$name, paymentTerms=$paymentTerms, phone=$phone, taxId=$taxId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.active != null) {
      json[r'active'] = this.active;
    } else {
      json[r'active'] = null;
    }
    if (this.deliveryDays != null) {
      json[r'delivery_days'] = this.deliveryDays;
    } else {
      json[r'delivery_days'] = null;
    }
    if (this.deliveryFeeCents != null) {
      json[r'delivery_fee_cents'] = this.deliveryFeeCents;
    } else {
      json[r'delivery_fee_cents'] = null;
    }
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
    if (this.freeDeliveryThresholdCents != null) {
      json[r'free_delivery_threshold_cents'] = this.freeDeliveryThresholdCents;
    } else {
      json[r'free_delivery_threshold_cents'] = null;
    }
    if (this.leadTimeDays != null) {
      json[r'lead_time_days'] = this.leadTimeDays;
    } else {
      json[r'lead_time_days'] = null;
    }
    if (this.minOrderCents != null) {
      json[r'min_order_cents'] = this.minOrderCents;
    } else {
      json[r'min_order_cents'] = null;
    }
      json[r'name'] = this.name;
    if (this.paymentTerms != null) {
      json[r'payment_terms'] = this.paymentTerms;
    } else {
      json[r'payment_terms'] = null;
    }
    if (this.phone != null) {
      json[r'phone'] = this.phone;
    } else {
      json[r'phone'] = null;
    }
    if (this.taxId != null) {
      json[r'tax_id'] = this.taxId;
    } else {
      json[r'tax_id'] = null;
    }
    return json;
  }

  /// Returns a new [SupplierInputBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SupplierInputBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name'), 'Required key "SupplierInputBody[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "SupplierInputBody[name]" has a null value in JSON.');
        return true;
      }());

      return SupplierInputBody(
        active: mapValueOfType<bool>(json, r'active'),
        deliveryDays: json[r'delivery_days'] is Iterable
            ? (json[r'delivery_days'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        deliveryFeeCents: mapValueOfType<int>(json, r'delivery_fee_cents'),
        email: mapValueOfType<String>(json, r'email'),
        freeDeliveryThresholdCents: mapValueOfType<int>(json, r'free_delivery_threshold_cents'),
        leadTimeDays: mapValueOfType<int>(json, r'lead_time_days'),
        minOrderCents: mapValueOfType<int>(json, r'min_order_cents'),
        name: mapValueOfType<String>(json, r'name')!,
        paymentTerms: mapValueOfType<String>(json, r'payment_terms'),
        phone: mapValueOfType<String>(json, r'phone'),
        taxId: mapValueOfType<String>(json, r'tax_id'),
      );
    }
    return null;
  }

  static List<SupplierInputBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SupplierInputBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SupplierInputBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SupplierInputBody> mapFromJson(dynamic json) {
    final map = <String, SupplierInputBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SupplierInputBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SupplierInputBody-objects as value to a dart map
  static Map<String, List<SupplierInputBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SupplierInputBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SupplierInputBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
  };
}

