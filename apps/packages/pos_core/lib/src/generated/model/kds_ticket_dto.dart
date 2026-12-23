//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class KdsTicketDTO {
  /// Returns a new [KdsTicketDTO] instance.
  KdsTicketDTO({
    required this.acknowledgedAt,
    required this.completedAt,
    required this.createdAt,
    required this.guestCount,
    required this.held,
    required this.heldAt,
    required this.id,
    this.items = const [],
    required this.orderCreatedAt,
    required this.orderId,
    required this.orderNotes,
    required this.orderType,
    required this.pickupNumber,
    required this.readyAt,
    required this.restaurantId,
    required this.roundNumber,
    required this.sessionId,
    required this.startedAt,
    required this.station,
    required this.status,
    required this.tableId,
    required this.tableLabel,
    required this.updatedAt,
  });

  DateTime? acknowledgedAt;

  DateTime? completedAt;

  DateTime createdAt;

  int guestCount;

  bool held;

  DateTime? heldAt;

  String id;

  List<OrderItemDTO>? items;

  DateTime orderCreatedAt;

  String orderId;

  String orderNotes;

  String orderType;

  int? pickupNumber;

  DateTime? readyAt;

  String restaurantId;

  int roundNumber;

  String? sessionId;

  DateTime? startedAt;

  String station;

  String status;

  String? tableId;

  String tableLabel;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is KdsTicketDTO &&
    other.acknowledgedAt == acknowledgedAt &&
    other.completedAt == completedAt &&
    other.createdAt == createdAt &&
    other.guestCount == guestCount &&
    other.held == held &&
    other.heldAt == heldAt &&
    other.id == id &&
    _deepEquality.equals(other.items, items) &&
    other.orderCreatedAt == orderCreatedAt &&
    other.orderId == orderId &&
    other.orderNotes == orderNotes &&
    other.orderType == orderType &&
    other.pickupNumber == pickupNumber &&
    other.readyAt == readyAt &&
    other.restaurantId == restaurantId &&
    other.roundNumber == roundNumber &&
    other.sessionId == sessionId &&
    other.startedAt == startedAt &&
    other.station == station &&
    other.status == status &&
    other.tableId == tableId &&
    other.tableLabel == tableLabel &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (acknowledgedAt == null ? 0 : acknowledgedAt!.hashCode) +
    (completedAt == null ? 0 : completedAt!.hashCode) +
    (createdAt.hashCode) +
    (guestCount.hashCode) +
    (held.hashCode) +
    (heldAt == null ? 0 : heldAt!.hashCode) +
    (id.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (orderCreatedAt.hashCode) +
    (orderId.hashCode) +
    (orderNotes.hashCode) +
    (orderType.hashCode) +
    (pickupNumber == null ? 0 : pickupNumber!.hashCode) +
    (readyAt == null ? 0 : readyAt!.hashCode) +
    (restaurantId.hashCode) +
    (roundNumber.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (startedAt == null ? 0 : startedAt!.hashCode) +
    (station.hashCode) +
    (status.hashCode) +
    (tableId == null ? 0 : tableId!.hashCode) +
    (tableLabel.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'KdsTicketDTO[acknowledgedAt=$acknowledgedAt, completedAt=$completedAt, createdAt=$createdAt, guestCount=$guestCount, held=$held, heldAt=$heldAt, id=$id, items=$items, orderCreatedAt=$orderCreatedAt, orderId=$orderId, orderNotes=$orderNotes, orderType=$orderType, pickupNumber=$pickupNumber, readyAt=$readyAt, restaurantId=$restaurantId, roundNumber=$roundNumber, sessionId=$sessionId, startedAt=$startedAt, station=$station, status=$status, tableId=$tableId, tableLabel=$tableLabel, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.acknowledgedAt != null) {
      json[r'acknowledged_at'] = this.acknowledgedAt!.toUtc().toIso8601String();
    } else {
      json[r'acknowledged_at'] = null;
    }
    if (this.completedAt != null) {
      json[r'completed_at'] = this.completedAt!.toUtc().toIso8601String();
    } else {
      json[r'completed_at'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'guest_count'] = this.guestCount;
      json[r'held'] = this.held;
    if (this.heldAt != null) {
      json[r'held_at'] = this.heldAt!.toUtc().toIso8601String();
    } else {
      json[r'held_at'] = null;
    }
      json[r'id'] = this.id;
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'order_created_at'] = this.orderCreatedAt.toUtc().toIso8601String();
      json[r'order_id'] = this.orderId;
      json[r'order_notes'] = this.orderNotes;
      json[r'order_type'] = this.orderType;
    if (this.pickupNumber != null) {
      json[r'pickup_number'] = this.pickupNumber;
    } else {
      json[r'pickup_number'] = null;
    }
    if (this.readyAt != null) {
      json[r'ready_at'] = this.readyAt!.toUtc().toIso8601String();
    } else {
      json[r'ready_at'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'round_number'] = this.roundNumber;
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
    if (this.startedAt != null) {
      json[r'started_at'] = this.startedAt!.toUtc().toIso8601String();
    } else {
      json[r'started_at'] = null;
    }
      json[r'station'] = this.station;
      json[r'status'] = this.status;
    if (this.tableId != null) {
      json[r'table_id'] = this.tableId;
    } else {
      json[r'table_id'] = null;
    }
      json[r'table_label'] = this.tableLabel;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [KdsTicketDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static KdsTicketDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'acknowledged_at'), 'Required key "KdsTicketDTO[acknowledged_at]" is missing from JSON.');
        assert(json.containsKey(r'completed_at'), 'Required key "KdsTicketDTO[completed_at]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "KdsTicketDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "KdsTicketDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'guest_count'), 'Required key "KdsTicketDTO[guest_count]" is missing from JSON.');
        assert(json[r'guest_count'] != null, 'Required key "KdsTicketDTO[guest_count]" has a null value in JSON.');
        assert(json.containsKey(r'held'), 'Required key "KdsTicketDTO[held]" is missing from JSON.');
        assert(json[r'held'] != null, 'Required key "KdsTicketDTO[held]" has a null value in JSON.');
        assert(json.containsKey(r'held_at'), 'Required key "KdsTicketDTO[held_at]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "KdsTicketDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "KdsTicketDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "KdsTicketDTO[items]" is missing from JSON.');
        assert(json.containsKey(r'order_created_at'), 'Required key "KdsTicketDTO[order_created_at]" is missing from JSON.');
        assert(json[r'order_created_at'] != null, 'Required key "KdsTicketDTO[order_created_at]" has a null value in JSON.');
        assert(json.containsKey(r'order_id'), 'Required key "KdsTicketDTO[order_id]" is missing from JSON.');
        assert(json[r'order_id'] != null, 'Required key "KdsTicketDTO[order_id]" has a null value in JSON.');
        assert(json.containsKey(r'order_notes'), 'Required key "KdsTicketDTO[order_notes]" is missing from JSON.');
        assert(json[r'order_notes'] != null, 'Required key "KdsTicketDTO[order_notes]" has a null value in JSON.');
        assert(json.containsKey(r'order_type'), 'Required key "KdsTicketDTO[order_type]" is missing from JSON.');
        assert(json[r'order_type'] != null, 'Required key "KdsTicketDTO[order_type]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_number'), 'Required key "KdsTicketDTO[pickup_number]" is missing from JSON.');
        assert(json.containsKey(r'ready_at'), 'Required key "KdsTicketDTO[ready_at]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "KdsTicketDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "KdsTicketDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'round_number'), 'Required key "KdsTicketDTO[round_number]" is missing from JSON.');
        assert(json[r'round_number'] != null, 'Required key "KdsTicketDTO[round_number]" has a null value in JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "KdsTicketDTO[session_id]" is missing from JSON.');
        assert(json.containsKey(r'started_at'), 'Required key "KdsTicketDTO[started_at]" is missing from JSON.');
        assert(json.containsKey(r'station'), 'Required key "KdsTicketDTO[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "KdsTicketDTO[station]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "KdsTicketDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "KdsTicketDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'table_id'), 'Required key "KdsTicketDTO[table_id]" is missing from JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "KdsTicketDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "KdsTicketDTO[table_label]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "KdsTicketDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "KdsTicketDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return KdsTicketDTO(
        acknowledgedAt: mapDateTime(json, r'acknowledged_at', r''),
        completedAt: mapDateTime(json, r'completed_at', r''),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        guestCount: mapValueOfType<int>(json, r'guest_count')!,
        held: mapValueOfType<bool>(json, r'held')!,
        heldAt: mapDateTime(json, r'held_at', r''),
        id: mapValueOfType<String>(json, r'id')!,
        items: OrderItemDTO.listFromJson(json[r'items']),
        orderCreatedAt: mapDateTime(json, r'order_created_at', r'')!,
        orderId: mapValueOfType<String>(json, r'order_id')!,
        orderNotes: mapValueOfType<String>(json, r'order_notes')!,
        orderType: mapValueOfType<String>(json, r'order_type')!,
        pickupNumber: mapValueOfType<int>(json, r'pickup_number'),
        readyAt: mapDateTime(json, r'ready_at', r''),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        roundNumber: mapValueOfType<int>(json, r'round_number')!,
        sessionId: mapValueOfType<String>(json, r'session_id'),
        startedAt: mapDateTime(json, r'started_at', r''),
        station: mapValueOfType<String>(json, r'station')!,
        status: mapValueOfType<String>(json, r'status')!,
        tableId: mapValueOfType<String>(json, r'table_id'),
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<KdsTicketDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <KdsTicketDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = KdsTicketDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, KdsTicketDTO> mapFromJson(dynamic json) {
    final map = <String, KdsTicketDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = KdsTicketDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of KdsTicketDTO-objects as value to a dart map
  static Map<String, List<KdsTicketDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<KdsTicketDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = KdsTicketDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'acknowledged_at',
    'completed_at',
    'created_at',
    'guest_count',
    'held',
    'held_at',
    'id',
    'items',
    'order_created_at',
    'order_id',
    'order_notes',
    'order_type',
    'pickup_number',
    'ready_at',
    'restaurant_id',
    'round_number',
    'session_id',
    'started_at',
    'station',
    'status',
    'table_id',
    'table_label',
    'updated_at',
  };
}

