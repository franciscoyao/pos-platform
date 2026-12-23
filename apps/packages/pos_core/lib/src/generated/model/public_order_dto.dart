//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicOrderDTO {
  /// Returns a new [PublicOrderDTO] instance.
  PublicOrderDTO({
    required this.acceptedAt,
    required this.channel,
    required this.collectedAt,
    required this.createdAt,
    required this.currency,
    required this.customerName,
    required this.estimatedPickupAt,
    this.items = const [],
    required this.noShow,
    required this.notes,
    this.orderId,
    required this.pickupAt,
    required this.pickupNumber,
    required this.reference,
    required this.rejectionReason,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantTimezone,
    required this.roundNumber,
    required this.sessionId,
    required this.status,
    required this.subtotalCents,
    required this.tableLabel,
    required this.totalCents,
    required this.type,
  });

  DateTime? acceptedAt;

  String channel;

  DateTime? collectedAt;

  DateTime createdAt;

  String currency;

  String customerName;

  DateTime? estimatedPickupAt;

  List<PublicOrderItemDTO>? items;

  bool noShow;

  String notes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? orderId;

  DateTime? pickupAt;

  int? pickupNumber;

  String reference;

  String rejectionReason;

  String restaurantId;

  String restaurantName;

  String restaurantTimezone;

  int roundNumber;

  String? sessionId;

  String status;

  int subtotalCents;

  String tableLabel;

  int totalCents;

  String type;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicOrderDTO &&
    other.acceptedAt == acceptedAt &&
    other.channel == channel &&
    other.collectedAt == collectedAt &&
    other.createdAt == createdAt &&
    other.currency == currency &&
    other.customerName == customerName &&
    other.estimatedPickupAt == estimatedPickupAt &&
    _deepEquality.equals(other.items, items) &&
    other.noShow == noShow &&
    other.notes == notes &&
    other.orderId == orderId &&
    other.pickupAt == pickupAt &&
    other.pickupNumber == pickupNumber &&
    other.reference == reference &&
    other.rejectionReason == rejectionReason &&
    other.restaurantId == restaurantId &&
    other.restaurantName == restaurantName &&
    other.restaurantTimezone == restaurantTimezone &&
    other.roundNumber == roundNumber &&
    other.sessionId == sessionId &&
    other.status == status &&
    other.subtotalCents == subtotalCents &&
    other.tableLabel == tableLabel &&
    other.totalCents == totalCents &&
    other.type == type;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (acceptedAt == null ? 0 : acceptedAt!.hashCode) +
    (channel.hashCode) +
    (collectedAt == null ? 0 : collectedAt!.hashCode) +
    (createdAt.hashCode) +
    (currency.hashCode) +
    (customerName.hashCode) +
    (estimatedPickupAt == null ? 0 : estimatedPickupAt!.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (noShow.hashCode) +
    (notes.hashCode) +
    (orderId == null ? 0 : orderId!.hashCode) +
    (pickupAt == null ? 0 : pickupAt!.hashCode) +
    (pickupNumber == null ? 0 : pickupNumber!.hashCode) +
    (reference.hashCode) +
    (rejectionReason.hashCode) +
    (restaurantId.hashCode) +
    (restaurantName.hashCode) +
    (restaurantTimezone.hashCode) +
    (roundNumber.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (status.hashCode) +
    (subtotalCents.hashCode) +
    (tableLabel.hashCode) +
    (totalCents.hashCode) +
    (type.hashCode);

  @override
  String toString() => 'PublicOrderDTO[acceptedAt=$acceptedAt, channel=$channel, collectedAt=$collectedAt, createdAt=$createdAt, currency=$currency, customerName=$customerName, estimatedPickupAt=$estimatedPickupAt, items=$items, noShow=$noShow, notes=$notes, orderId=$orderId, pickupAt=$pickupAt, pickupNumber=$pickupNumber, reference=$reference, rejectionReason=$rejectionReason, restaurantId=$restaurantId, restaurantName=$restaurantName, restaurantTimezone=$restaurantTimezone, roundNumber=$roundNumber, sessionId=$sessionId, status=$status, subtotalCents=$subtotalCents, tableLabel=$tableLabel, totalCents=$totalCents, type=$type]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.acceptedAt != null) {
      json[r'accepted_at'] = this.acceptedAt!.toUtc().toIso8601String();
    } else {
      json[r'accepted_at'] = null;
    }
      json[r'channel'] = this.channel;
    if (this.collectedAt != null) {
      json[r'collected_at'] = this.collectedAt!.toUtc().toIso8601String();
    } else {
      json[r'collected_at'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'currency'] = this.currency;
      json[r'customer_name'] = this.customerName;
    if (this.estimatedPickupAt != null) {
      json[r'estimated_pickup_at'] = this.estimatedPickupAt!.toUtc().toIso8601String();
    } else {
      json[r'estimated_pickup_at'] = null;
    }
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'no_show'] = this.noShow;
      json[r'notes'] = this.notes;
    if (this.orderId != null) {
      json[r'order_id'] = this.orderId;
    } else {
      json[r'order_id'] = null;
    }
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
      json[r'restaurant_name'] = this.restaurantName;
      json[r'restaurant_timezone'] = this.restaurantTimezone;
      json[r'round_number'] = this.roundNumber;
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
      json[r'status'] = this.status;
      json[r'subtotal_cents'] = this.subtotalCents;
      json[r'table_label'] = this.tableLabel;
      json[r'total_cents'] = this.totalCents;
      json[r'type'] = this.type;
    return json;
  }

  /// Returns a new [PublicOrderDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicOrderDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'accepted_at'), 'Required key "PublicOrderDTO[accepted_at]" is missing from JSON.');
        assert(json.containsKey(r'channel'), 'Required key "PublicOrderDTO[channel]" is missing from JSON.');
        assert(json[r'channel'] != null, 'Required key "PublicOrderDTO[channel]" has a null value in JSON.');
        assert(json.containsKey(r'collected_at'), 'Required key "PublicOrderDTO[collected_at]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "PublicOrderDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "PublicOrderDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "PublicOrderDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "PublicOrderDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'customer_name'), 'Required key "PublicOrderDTO[customer_name]" is missing from JSON.');
        assert(json[r'customer_name'] != null, 'Required key "PublicOrderDTO[customer_name]" has a null value in JSON.');
        assert(json.containsKey(r'estimated_pickup_at'), 'Required key "PublicOrderDTO[estimated_pickup_at]" is missing from JSON.');
        assert(json.containsKey(r'items'), 'Required key "PublicOrderDTO[items]" is missing from JSON.');
        assert(json.containsKey(r'no_show'), 'Required key "PublicOrderDTO[no_show]" is missing from JSON.');
        assert(json[r'no_show'] != null, 'Required key "PublicOrderDTO[no_show]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "PublicOrderDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "PublicOrderDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_at'), 'Required key "PublicOrderDTO[pickup_at]" is missing from JSON.');
        assert(json.containsKey(r'pickup_number'), 'Required key "PublicOrderDTO[pickup_number]" is missing from JSON.');
        assert(json.containsKey(r'reference'), 'Required key "PublicOrderDTO[reference]" is missing from JSON.');
        assert(json[r'reference'] != null, 'Required key "PublicOrderDTO[reference]" has a null value in JSON.');
        assert(json.containsKey(r'rejection_reason'), 'Required key "PublicOrderDTO[rejection_reason]" is missing from JSON.');
        assert(json[r'rejection_reason'] != null, 'Required key "PublicOrderDTO[rejection_reason]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "PublicOrderDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "PublicOrderDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "PublicOrderDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "PublicOrderDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_timezone'), 'Required key "PublicOrderDTO[restaurant_timezone]" is missing from JSON.');
        assert(json[r'restaurant_timezone'] != null, 'Required key "PublicOrderDTO[restaurant_timezone]" has a null value in JSON.');
        assert(json.containsKey(r'round_number'), 'Required key "PublicOrderDTO[round_number]" is missing from JSON.');
        assert(json[r'round_number'] != null, 'Required key "PublicOrderDTO[round_number]" has a null value in JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "PublicOrderDTO[session_id]" is missing from JSON.');
        assert(json.containsKey(r'status'), 'Required key "PublicOrderDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "PublicOrderDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'subtotal_cents'), 'Required key "PublicOrderDTO[subtotal_cents]" is missing from JSON.');
        assert(json[r'subtotal_cents'] != null, 'Required key "PublicOrderDTO[subtotal_cents]" has a null value in JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "PublicOrderDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "PublicOrderDTO[table_label]" has a null value in JSON.');
        assert(json.containsKey(r'total_cents'), 'Required key "PublicOrderDTO[total_cents]" is missing from JSON.');
        assert(json[r'total_cents'] != null, 'Required key "PublicOrderDTO[total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'type'), 'Required key "PublicOrderDTO[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "PublicOrderDTO[type]" has a null value in JSON.');
        return true;
      }());

      return PublicOrderDTO(
        acceptedAt: mapDateTime(json, r'accepted_at', r''),
        channel: mapValueOfType<String>(json, r'channel')!,
        collectedAt: mapDateTime(json, r'collected_at', r''),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        customerName: mapValueOfType<String>(json, r'customer_name')!,
        estimatedPickupAt: mapDateTime(json, r'estimated_pickup_at', r''),
        items: PublicOrderItemDTO.listFromJson(json[r'items']),
        noShow: mapValueOfType<bool>(json, r'no_show')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        orderId: mapValueOfType<String>(json, r'order_id'),
        pickupAt: mapDateTime(json, r'pickup_at', r''),
        pickupNumber: mapValueOfType<int>(json, r'pickup_number'),
        reference: mapValueOfType<String>(json, r'reference')!,
        rejectionReason: mapValueOfType<String>(json, r'rejection_reason')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        restaurantTimezone: mapValueOfType<String>(json, r'restaurant_timezone')!,
        roundNumber: mapValueOfType<int>(json, r'round_number')!,
        sessionId: mapValueOfType<String>(json, r'session_id'),
        status: mapValueOfType<String>(json, r'status')!,
        subtotalCents: mapValueOfType<int>(json, r'subtotal_cents')!,
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
        totalCents: mapValueOfType<int>(json, r'total_cents')!,
        type: mapValueOfType<String>(json, r'type')!,
      );
    }
    return null;
  }

  static List<PublicOrderDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicOrderDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicOrderDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicOrderDTO> mapFromJson(dynamic json) {
    final map = <String, PublicOrderDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicOrderDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicOrderDTO-objects as value to a dart map
  static Map<String, List<PublicOrderDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicOrderDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicOrderDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'accepted_at',
    'channel',
    'collected_at',
    'created_at',
    'currency',
    'customer_name',
    'estimated_pickup_at',
    'items',
    'no_show',
    'notes',
    'pickup_at',
    'pickup_number',
    'reference',
    'rejection_reason',
    'restaurant_id',
    'restaurant_name',
    'restaurant_timezone',
    'round_number',
    'session_id',
    'status',
    'subtotal_cents',
    'table_label',
    'total_cents',
    'type',
  };
}

