//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SupplierDTO {
  /// Returns a new [SupplierDTO] instance.
  SupplierDTO({
    required this.active,
    required this.createdAt,
    this.deliveryDays = const [],
    required this.deliveryFeeCents,
    required this.email,
    required this.freeDeliveryThresholdCents,
    required this.id,
    required this.leadTimeDays,
    required this.minOrderCents,
    required this.name,
    required this.paymentTerms,
    required this.phone,
    required this.restaurantId,
    required this.taxId,
    required this.updatedAt,
  });

  bool active;

  DateTime createdAt;

  List<int>? deliveryDays;

  int deliveryFeeCents;

  String email;

  int? freeDeliveryThresholdCents;

  String id;

  int leadTimeDays;

  int minOrderCents;

  String name;

  String paymentTerms;

  String phone;

  String restaurantId;

  String taxId;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SupplierDTO &&
    other.active == active &&
    other.createdAt == createdAt &&
    _deepEquality.equals(other.deliveryDays, deliveryDays) &&
    other.deliveryFeeCents == deliveryFeeCents &&
    other.email == email &&
    other.freeDeliveryThresholdCents == freeDeliveryThresholdCents &&
    other.id == id &&
    other.leadTimeDays == leadTimeDays &&
    other.minOrderCents == minOrderCents &&
    other.name == name &&
    other.paymentTerms == paymentTerms &&
    other.phone == phone &&
    other.restaurantId == restaurantId &&
    other.taxId == taxId &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (createdAt.hashCode) +
    (deliveryDays == null ? 0 : deliveryDays!.hashCode) +
    (deliveryFeeCents.hashCode) +
    (email.hashCode) +
    (freeDeliveryThresholdCents == null ? 0 : freeDeliveryThresholdCents!.hashCode) +
    (id.hashCode) +
    (leadTimeDays.hashCode) +
    (minOrderCents.hashCode) +
    (name.hashCode) +
    (paymentTerms.hashCode) +
    (phone.hashCode) +
    (restaurantId.hashCode) +
    (taxId.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'SupplierDTO[active=$active, createdAt=$createdAt, deliveryDays=$deliveryDays, deliveryFeeCents=$deliveryFeeCents, email=$email, freeDeliveryThresholdCents=$freeDeliveryThresholdCents, id=$id, leadTimeDays=$leadTimeDays, minOrderCents=$minOrderCents, name=$name, paymentTerms=$paymentTerms, phone=$phone, restaurantId=$restaurantId, taxId=$taxId, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.deliveryDays != null) {
      json[r'delivery_days'] = this.deliveryDays;
    } else {
      json[r'delivery_days'] = null;
    }
      json[r'delivery_fee_cents'] = this.deliveryFeeCents;
      json[r'email'] = this.email;
    if (this.freeDeliveryThresholdCents != null) {
      json[r'free_delivery_threshold_cents'] = this.freeDeliveryThresholdCents;
    } else {
      json[r'free_delivery_threshold_cents'] = null;
    }
      json[r'id'] = this.id;
      json[r'lead_time_days'] = this.leadTimeDays;
      json[r'min_order_cents'] = this.minOrderCents;
      json[r'name'] = this.name;
      json[r'payment_terms'] = this.paymentTerms;
      json[r'phone'] = this.phone;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'tax_id'] = this.taxId;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [SupplierDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SupplierDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "SupplierDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "SupplierDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "SupplierDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "SupplierDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'delivery_days'), 'Required key "SupplierDTO[delivery_days]" is missing from JSON.');
        assert(json.containsKey(r'delivery_fee_cents'), 'Required key "SupplierDTO[delivery_fee_cents]" is missing from JSON.');
        assert(json[r'delivery_fee_cents'] != null, 'Required key "SupplierDTO[delivery_fee_cents]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "SupplierDTO[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "SupplierDTO[email]" has a null value in JSON.');
        assert(json.containsKey(r'free_delivery_threshold_cents'), 'Required key "SupplierDTO[free_delivery_threshold_cents]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "SupplierDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "SupplierDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'lead_time_days'), 'Required key "SupplierDTO[lead_time_days]" is missing from JSON.');
        assert(json[r'lead_time_days'] != null, 'Required key "SupplierDTO[lead_time_days]" has a null value in JSON.');
        assert(json.containsKey(r'min_order_cents'), 'Required key "SupplierDTO[min_order_cents]" is missing from JSON.');
        assert(json[r'min_order_cents'] != null, 'Required key "SupplierDTO[min_order_cents]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "SupplierDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "SupplierDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'payment_terms'), 'Required key "SupplierDTO[payment_terms]" is missing from JSON.');
        assert(json[r'payment_terms'] != null, 'Required key "SupplierDTO[payment_terms]" has a null value in JSON.');
        assert(json.containsKey(r'phone'), 'Required key "SupplierDTO[phone]" is missing from JSON.');
        assert(json[r'phone'] != null, 'Required key "SupplierDTO[phone]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "SupplierDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "SupplierDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'tax_id'), 'Required key "SupplierDTO[tax_id]" is missing from JSON.');
        assert(json[r'tax_id'] != null, 'Required key "SupplierDTO[tax_id]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "SupplierDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "SupplierDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return SupplierDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        deliveryDays: json[r'delivery_days'] is Iterable
            ? (json[r'delivery_days'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        deliveryFeeCents: mapValueOfType<int>(json, r'delivery_fee_cents')!,
        email: mapValueOfType<String>(json, r'email')!,
        freeDeliveryThresholdCents: mapValueOfType<int>(json, r'free_delivery_threshold_cents'),
        id: mapValueOfType<String>(json, r'id')!,
        leadTimeDays: mapValueOfType<int>(json, r'lead_time_days')!,
        minOrderCents: mapValueOfType<int>(json, r'min_order_cents')!,
        name: mapValueOfType<String>(json, r'name')!,
        paymentTerms: mapValueOfType<String>(json, r'payment_terms')!,
        phone: mapValueOfType<String>(json, r'phone')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        taxId: mapValueOfType<String>(json, r'tax_id')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<SupplierDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SupplierDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SupplierDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SupplierDTO> mapFromJson(dynamic json) {
    final map = <String, SupplierDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SupplierDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SupplierDTO-objects as value to a dart map
  static Map<String, List<SupplierDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SupplierDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SupplierDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'created_at',
    'delivery_days',
    'delivery_fee_cents',
    'email',
    'free_delivery_threshold_cents',
    'id',
    'lead_time_days',
    'min_order_cents',
    'name',
    'payment_terms',
    'phone',
    'restaurant_id',
    'tax_id',
    'updated_at',
  };
}

