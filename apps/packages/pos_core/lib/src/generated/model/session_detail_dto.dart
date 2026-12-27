//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SessionDetailDTO {
  /// Returns a new [SessionDetailDTO] instance.
  SessionDetailDTO({
    required this.bill,
    required this.closedAt,
    required this.guestCount,
    required this.id,
    this.mergedSessions = const [],
    required this.openedAt,
    required this.openedBy,
    this.orders = const [],
    required this.restaurantId,
    required this.status,
    required this.tableId,
    required this.tableLabel,
    required this.zoneId,
    required this.zoneName,
  });

  BillDetailDTO bill;

  DateTime? closedAt;

  int guestCount;

  String id;

  List<MergedSessionDTO>? mergedSessions;

  DateTime openedAt;

  String? openedBy;

  List<OrderDTO>? orders;

  String restaurantId;

  String status;

  String tableId;

  String tableLabel;

  String zoneId;

  String zoneName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SessionDetailDTO &&
    other.bill == bill &&
    other.closedAt == closedAt &&
    other.guestCount == guestCount &&
    other.id == id &&
    _deepEquality.equals(other.mergedSessions, mergedSessions) &&
    other.openedAt == openedAt &&
    other.openedBy == openedBy &&
    _deepEquality.equals(other.orders, orders) &&
    other.restaurantId == restaurantId &&
    other.status == status &&
    other.tableId == tableId &&
    other.tableLabel == tableLabel &&
    other.zoneId == zoneId &&
    other.zoneName == zoneName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (bill.hashCode) +
    (closedAt == null ? 0 : closedAt!.hashCode) +
    (guestCount.hashCode) +
    (id.hashCode) +
    (mergedSessions == null ? 0 : mergedSessions!.hashCode) +
    (openedAt.hashCode) +
    (openedBy == null ? 0 : openedBy!.hashCode) +
    (orders == null ? 0 : orders!.hashCode) +
    (restaurantId.hashCode) +
    (status.hashCode) +
    (tableId.hashCode) +
    (tableLabel.hashCode) +
    (zoneId.hashCode) +
    (zoneName.hashCode);

  @override
  String toString() => 'SessionDetailDTO[bill=$bill, closedAt=$closedAt, guestCount=$guestCount, id=$id, mergedSessions=$mergedSessions, openedAt=$openedAt, openedBy=$openedBy, orders=$orders, restaurantId=$restaurantId, status=$status, tableId=$tableId, tableLabel=$tableLabel, zoneId=$zoneId, zoneName=$zoneName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'bill'] = this.bill;
    if (this.closedAt != null) {
      json[r'closed_at'] = this.closedAt!.toUtc().toIso8601String();
    } else {
      json[r'closed_at'] = null;
    }
      json[r'guest_count'] = this.guestCount;
      json[r'id'] = this.id;
    if (this.mergedSessions != null) {
      json[r'merged_sessions'] = this.mergedSessions;
    } else {
      json[r'merged_sessions'] = null;
    }
      json[r'opened_at'] = this.openedAt.toUtc().toIso8601String();
    if (this.openedBy != null) {
      json[r'opened_by'] = this.openedBy;
    } else {
      json[r'opened_by'] = null;
    }
    if (this.orders != null) {
      json[r'orders'] = this.orders;
    } else {
      json[r'orders'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'status'] = this.status;
      json[r'table_id'] = this.tableId;
      json[r'table_label'] = this.tableLabel;
      json[r'zone_id'] = this.zoneId;
      json[r'zone_name'] = this.zoneName;
    return json;
  }

  /// Returns a new [SessionDetailDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SessionDetailDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'bill'), 'Required key "SessionDetailDTO[bill]" is missing from JSON.');
        assert(json[r'bill'] != null, 'Required key "SessionDetailDTO[bill]" has a null value in JSON.');
        assert(json.containsKey(r'closed_at'), 'Required key "SessionDetailDTO[closed_at]" is missing from JSON.');
        assert(json.containsKey(r'guest_count'), 'Required key "SessionDetailDTO[guest_count]" is missing from JSON.');
        assert(json[r'guest_count'] != null, 'Required key "SessionDetailDTO[guest_count]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "SessionDetailDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "SessionDetailDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'merged_sessions'), 'Required key "SessionDetailDTO[merged_sessions]" is missing from JSON.');
        assert(json.containsKey(r'opened_at'), 'Required key "SessionDetailDTO[opened_at]" is missing from JSON.');
        assert(json[r'opened_at'] != null, 'Required key "SessionDetailDTO[opened_at]" has a null value in JSON.');
        assert(json.containsKey(r'opened_by'), 'Required key "SessionDetailDTO[opened_by]" is missing from JSON.');
        assert(json.containsKey(r'orders'), 'Required key "SessionDetailDTO[orders]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "SessionDetailDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "SessionDetailDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "SessionDetailDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "SessionDetailDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'table_id'), 'Required key "SessionDetailDTO[table_id]" is missing from JSON.');
        assert(json[r'table_id'] != null, 'Required key "SessionDetailDTO[table_id]" has a null value in JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "SessionDetailDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "SessionDetailDTO[table_label]" has a null value in JSON.');
        assert(json.containsKey(r'zone_id'), 'Required key "SessionDetailDTO[zone_id]" is missing from JSON.');
        assert(json[r'zone_id'] != null, 'Required key "SessionDetailDTO[zone_id]" has a null value in JSON.');
        assert(json.containsKey(r'zone_name'), 'Required key "SessionDetailDTO[zone_name]" is missing from JSON.');
        assert(json[r'zone_name'] != null, 'Required key "SessionDetailDTO[zone_name]" has a null value in JSON.');
        return true;
      }());

      return SessionDetailDTO(
        bill: BillDetailDTO.fromJson(json[r'bill'])!,
        closedAt: mapDateTime(json, r'closed_at', r''),
        guestCount: mapValueOfType<int>(json, r'guest_count')!,
        id: mapValueOfType<String>(json, r'id')!,
        mergedSessions: MergedSessionDTO.listFromJson(json[r'merged_sessions']),
        openedAt: mapDateTime(json, r'opened_at', r'')!,
        openedBy: mapValueOfType<String>(json, r'opened_by'),
        orders: OrderDTO.listFromJson(json[r'orders']),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        status: mapValueOfType<String>(json, r'status')!,
        tableId: mapValueOfType<String>(json, r'table_id')!,
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
        zoneId: mapValueOfType<String>(json, r'zone_id')!,
        zoneName: mapValueOfType<String>(json, r'zone_name')!,
      );
    }
    return null;
  }

  static List<SessionDetailDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SessionDetailDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SessionDetailDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SessionDetailDTO> mapFromJson(dynamic json) {
    final map = <String, SessionDetailDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SessionDetailDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SessionDetailDTO-objects as value to a dart map
  static Map<String, List<SessionDetailDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SessionDetailDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SessionDetailDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'bill',
    'closed_at',
    'guest_count',
    'id',
    'merged_sessions',
    'opened_at',
    'opened_by',
    'orders',
    'restaurant_id',
    'status',
    'table_id',
    'table_label',
    'zone_id',
    'zone_name',
  };
}

