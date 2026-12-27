//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CustomerOrderDTO {
  /// Returns a new [CustomerOrderDTO] instance.
  CustomerOrderDTO({
    required this.acceptedAt,
    required this.billId,
    required this.billPaidCents,
    required this.billTotalCents,
    required this.channel,
    required this.collectedAt,
    required this.createdAt,
    required this.customerEmail,
    required this.customerName,
    required this.customerNif,
    required this.customerPhone,
    required this.estimatedPickupAt,
    required this.id,
    this.items = const [],
    required this.noShow,
    required this.notes,
    required this.pickupAt,
    required this.pickupNumber,
    required this.reference,
    required this.rejectionReason,
    required this.restaurantId,
    required this.roundNumber,
    required this.sessionId,
    required this.status,
    required this.tableLabel,
    required this.totalCents,
    required this.updatedAt,
  });

  DateTime? acceptedAt;

  String? billId;

  int billPaidCents;

  int billTotalCents;

  String channel;

  DateTime? collectedAt;

  DateTime createdAt;

  String customerEmail;

  String customerName;

  String customerNif;

  String customerPhone;

  DateTime? estimatedPickupAt;

  String id;

  List<OrderItemDTO>? items;

  bool noShow;

  String notes;

  DateTime? pickupAt;

  int? pickupNumber;

  String reference;

  String rejectionReason;

  String restaurantId;

  int roundNumber;

  String? sessionId;

  String status;

  String tableLabel;

  int totalCents;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomerOrderDTO &&
    other.acceptedAt == acceptedAt &&
    other.billId == billId &&
    other.billPaidCents == billPaidCents &&
    other.billTotalCents == billTotalCents &&
    other.channel == channel &&
    other.collectedAt == collectedAt &&
    other.createdAt == createdAt &&
    other.customerEmail == customerEmail &&
    other.customerName == customerName &&
    other.customerNif == customerNif &&
    other.customerPhone == customerPhone &&
    other.estimatedPickupAt == estimatedPickupAt &&
    other.id == id &&
    _deepEquality.equals(other.items, items) &&
    other.noShow == noShow &&
    other.notes == notes &&
    other.pickupAt == pickupAt &&
    other.pickupNumber == pickupNumber &&
    other.reference == reference &&
    other.rejectionReason == rejectionReason &&
    other.restaurantId == restaurantId &&
    other.roundNumber == roundNumber &&
    other.sessionId == sessionId &&
    other.status == status &&
    other.tableLabel == tableLabel &&
    other.totalCents == totalCents &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (acceptedAt == null ? 0 : acceptedAt!.hashCode) +
    (billId == null ? 0 : billId!.hashCode) +
    (billPaidCents.hashCode) +
    (billTotalCents.hashCode) +
    (channel.hashCode) +
    (collectedAt == null ? 0 : collectedAt!.hashCode) +
    (createdAt.hashCode) +
    (customerEmail.hashCode) +
    (customerName.hashCode) +
    (customerNif.hashCode) +
    (customerPhone.hashCode) +
    (estimatedPickupAt == null ? 0 : estimatedPickupAt!.hashCode) +
    (id.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (noShow.hashCode) +
    (notes.hashCode) +
    (pickupAt == null ? 0 : pickupAt!.hashCode) +
    (pickupNumber == null ? 0 : pickupNumber!.hashCode) +
    (reference.hashCode) +
    (rejectionReason.hashCode) +
    (restaurantId.hashCode) +
    (roundNumber.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (status.hashCode) +
    (tableLabel.hashCode) +
    (totalCents.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'CustomerOrderDTO[acceptedAt=$acceptedAt, billId=$billId, billPaidCents=$billPaidCents, billTotalCents=$billTotalCents, channel=$channel, collectedAt=$collectedAt, createdAt=$createdAt, customerEmail=$customerEmail, customerName=$customerName, customerNif=$customerNif, customerPhone=$customerPhone, estimatedPickupAt=$estimatedPickupAt, id=$id, items=$items, noShow=$noShow, notes=$notes, pickupAt=$pickupAt, pickupNumber=$pickupNumber, reference=$reference, rejectionReason=$rejectionReason, restaurantId=$restaurantId, roundNumber=$roundNumber, sessionId=$sessionId, status=$status, tableLabel=$tableLabel, totalCents=$totalCents, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.acceptedAt != null) {
      json[r'accepted_at'] = this.acceptedAt!.toUtc().toIso8601String();
    } else {
      json[r'accepted_at'] = null;
    }
    if (this.billId != null) {
      json[r'bill_id'] = this.billId;
    } else {
      json[r'bill_id'] = null;
    }
      json[r'bill_paid_cents'] = this.billPaidCents;
      json[r'bill_total_cents'] = this.billTotalCents;
      json[r'channel'] = this.channel;
    if (this.collectedAt != null) {
      json[r'collected_at'] = this.collectedAt!.toUtc().toIso8601String();
    } else {
      json[r'collected_at'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'customer_email'] = this.customerEmail;
      json[r'customer_name'] = this.customerName;
      json[r'customer_nif'] = this.customerNif;
      json[r'customer_phone'] = this.customerPhone;
    if (this.estimatedPickupAt != null) {
      json[r'estimated_pickup_at'] = this.estimatedPickupAt!.toUtc().toIso8601String();
    } else {
      json[r'estimated_pickup_at'] = null;
    }
      json[r'id'] = this.id;
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'no_show'] = this.noShow;
      json[r'notes'] = this.notes;
    if (this.pickupAt != null) {
      json[r'pickup_at'] = this.pickupAt!.toUtc().toIso8601String();
    } else {
      json[r'pickup_at'] = null;
    }
    if (this.pickupNumber != null) {
      json[r'pickup_number'] = this.pickupNumber;
    } else {
      json[r'pickup_number'] = null;
    }
      json[r'reference'] = this.reference;
      json[r'rejection_reason'] = this.rejectionReason;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'round_number'] = this.roundNumber;
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
      json[r'status'] = this.status;
      json[r'table_label'] = this.tableLabel;
      json[r'total_cents'] = this.totalCents;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [CustomerOrderDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomerOrderDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'accepted_at'), 'Required key "CustomerOrderDTO[accepted_at]" is missing from JSON.');
        assert(json.containsKey(r'bill_id'), 'Required key "CustomerOrderDTO[bill_id]" is missing from JSON.');
        assert(json.containsKey(r'bill_paid_cents'), 'Required key "CustomerOrderDTO[bill_paid_cents]" is missing from JSON.');
        assert(json[r'bill_paid_cents'] != null, 'Required key "CustomerOrderDTO[bill_paid_cents]" has a null value in JSON.');
        assert(json.containsKey(r'bill_total_cents'), 'Required key "CustomerOrderDTO[bill_total_cents]" is missing from JSON.');
        assert(json[r'bill_total_cents'] != null, 'Required key "CustomerOrderDTO[bill_total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'channel'), 'Required key "CustomerOrderDTO[channel]" is missing from JSON.');
        assert(json[r'channel'] != null, 'Required key "CustomerOrderDTO[channel]" has a null value in JSON.');
        assert(json.containsKey(r'collected_at'), 'Required key "CustomerOrderDTO[collected_at]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "CustomerOrderDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "CustomerOrderDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'customer_email'), 'Required key "CustomerOrderDTO[customer_email]" is missing from JSON.');
        assert(json[r'customer_email'] != null, 'Required key "CustomerOrderDTO[customer_email]" has a null value in JSON.');
        assert(json.containsKey(r'customer_name'), 'Required key "CustomerOrderDTO[customer_name]" is missing from JSON.');
        assert(json[r'customer_name'] != null, 'Required key "CustomerOrderDTO[customer_name]" has a null value in JSON.');
        assert(json.containsKey(r'customer_nif'), 'Required key "CustomerOrderDTO[customer_nif]" is missing from JSON.');
        assert(json[r'customer_nif'] != null, 'Required key "CustomerOrderDTO[customer_nif]" has a null value in JSON.');
        assert(json.containsKey(r'customer_phone'), 'Required key "CustomerOrderDTO[customer_phone]" is missing from JSON.');
        assert(json[r'customer_phone'] != null, 'Required key "CustomerOrderDTO[customer_phone]" has a null value in JSON.');
        assert(json.containsKey(r'estimated_pickup_at'), 'Required key "CustomerOrderDTO[estimated_pickup_at]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "CustomerOrderDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "CustomerOrderDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "CustomerOrderDTO[items]" is missing from JSON.');
        assert(json.containsKey(r'no_show'), 'Required key "CustomerOrderDTO[no_show]" is missing from JSON.');
        assert(json[r'no_show'] != null, 'Required key "CustomerOrderDTO[no_show]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "CustomerOrderDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "CustomerOrderDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_at'), 'Required key "CustomerOrderDTO[pickup_at]" is missing from JSON.');
        assert(json.containsKey(r'pickup_number'), 'Required key "CustomerOrderDTO[pickup_number]" is missing from JSON.');
        assert(json.containsKey(r'reference'), 'Required key "CustomerOrderDTO[reference]" is missing from JSON.');
        assert(json[r'reference'] != null, 'Required key "CustomerOrderDTO[reference]" has a null value in JSON.');
        assert(json.containsKey(r'rejection_reason'), 'Required key "CustomerOrderDTO[rejection_reason]" is missing from JSON.');
        assert(json[r'rejection_reason'] != null, 'Required key "CustomerOrderDTO[rejection_reason]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "CustomerOrderDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "CustomerOrderDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'round_number'), 'Required key "CustomerOrderDTO[round_number]" is missing from JSON.');
        assert(json[r'round_number'] != null, 'Required key "CustomerOrderDTO[round_number]" has a null value in JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "CustomerOrderDTO[session_id]" is missing from JSON.');
        assert(json.containsKey(r'status'), 'Required key "CustomerOrderDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "CustomerOrderDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "CustomerOrderDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "CustomerOrderDTO[table_label]" has a null value in JSON.');
        assert(json.containsKey(r'total_cents'), 'Required key "CustomerOrderDTO[total_cents]" is missing from JSON.');
        assert(json[r'total_cents'] != null, 'Required key "CustomerOrderDTO[total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "CustomerOrderDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "CustomerOrderDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return CustomerOrderDTO(
        acceptedAt: mapDateTime(json, r'accepted_at', r''),
        billId: mapValueOfType<String>(json, r'bill_id'),
        billPaidCents: mapValueOfType<int>(json, r'bill_paid_cents')!,
        billTotalCents: mapValueOfType<int>(json, r'bill_total_cents')!,
        channel: mapValueOfType<String>(json, r'channel')!,
        collectedAt: mapDateTime(json, r'collected_at', r''),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        customerEmail: mapValueOfType<String>(json, r'customer_email')!,
        customerName: mapValueOfType<String>(json, r'customer_name')!,
        customerNif: mapValueOfType<String>(json, r'customer_nif')!,
        customerPhone: mapValueOfType<String>(json, r'customer_phone')!,
        estimatedPickupAt: mapDateTime(json, r'estimated_pickup_at', r''),
        id: mapValueOfType<String>(json, r'id')!,
        items: OrderItemDTO.listFromJson(json[r'items']),
        noShow: mapValueOfType<bool>(json, r'no_show')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        pickupAt: mapDateTime(json, r'pickup_at', r''),
        pickupNumber: mapValueOfType<int>(json, r'pickup_number'),
        reference: mapValueOfType<String>(json, r'reference')!,
        rejectionReason: mapValueOfType<String>(json, r'rejection_reason')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        roundNumber: mapValueOfType<int>(json, r'round_number')!,
        sessionId: mapValueOfType<String>(json, r'session_id'),
        status: mapValueOfType<String>(json, r'status')!,
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
        totalCents: mapValueOfType<int>(json, r'total_cents')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<CustomerOrderDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomerOrderDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomerOrderDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomerOrderDTO> mapFromJson(dynamic json) {
    final map = <String, CustomerOrderDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomerOrderDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomerOrderDTO-objects as value to a dart map
  static Map<String, List<CustomerOrderDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomerOrderDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomerOrderDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'accepted_at',
    'bill_id',
    'bill_paid_cents',
    'bill_total_cents',
    'channel',
    'collected_at',
    'created_at',
    'customer_email',
    'customer_name',
    'customer_nif',
    'customer_phone',
    'estimated_pickup_at',
    'id',
    'items',
    'no_show',
    'notes',
    'pickup_at',
    'pickup_number',
    'reference',
    'rejection_reason',
    'restaurant_id',
    'round_number',
    'session_id',
    'status',
    'table_label',
    'total_cents',
    'updated_at',
  };
}

