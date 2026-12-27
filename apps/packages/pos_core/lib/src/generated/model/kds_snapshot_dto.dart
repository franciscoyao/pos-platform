//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class KdsSnapshotDTO {
  /// Returns a new [KdsSnapshotDTO] instance.
  KdsSnapshotDTO({
    required this.autoAccept,
    required this.autoPrint,
    required this.autoReceive,
    required this.criticalMinutes,
    required this.latestEventId,
    required this.notificationSound,
    this.pendingOrders = const [],
    required this.restaurantId,
    required this.serverTime,
    required this.station,
    this.tickets = const [],
    required this.warningMinutes,
  });

  bool autoAccept;

  bool autoPrint;

  bool autoReceive;

  int criticalMinutes;

  int latestEventId;

  String notificationSound;

  List<CustomerOrderDTO>? pendingOrders;

  String restaurantId;

  DateTime serverTime;

  String station;

  List<KdsTicketDTO>? tickets;

  int warningMinutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is KdsSnapshotDTO &&
    other.autoAccept == autoAccept &&
    other.autoPrint == autoPrint &&
    other.autoReceive == autoReceive &&
    other.criticalMinutes == criticalMinutes &&
    other.latestEventId == latestEventId &&
    other.notificationSound == notificationSound &&
    _deepEquality.equals(other.pendingOrders, pendingOrders) &&
    other.restaurantId == restaurantId &&
    other.serverTime == serverTime &&
    other.station == station &&
    _deepEquality.equals(other.tickets, tickets) &&
    other.warningMinutes == warningMinutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (autoAccept.hashCode) +
    (autoPrint.hashCode) +
    (autoReceive.hashCode) +
    (criticalMinutes.hashCode) +
    (latestEventId.hashCode) +
    (notificationSound.hashCode) +
    (pendingOrders == null ? 0 : pendingOrders!.hashCode) +
    (restaurantId.hashCode) +
    (serverTime.hashCode) +
    (station.hashCode) +
    (tickets == null ? 0 : tickets!.hashCode) +
    (warningMinutes.hashCode);

  @override
  String toString() => 'KdsSnapshotDTO[autoAccept=$autoAccept, autoPrint=$autoPrint, autoReceive=$autoReceive, criticalMinutes=$criticalMinutes, latestEventId=$latestEventId, notificationSound=$notificationSound, pendingOrders=$pendingOrders, restaurantId=$restaurantId, serverTime=$serverTime, station=$station, tickets=$tickets, warningMinutes=$warningMinutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'auto_accept'] = this.autoAccept;
      json[r'auto_print'] = this.autoPrint;
      json[r'auto_receive'] = this.autoReceive;
      json[r'critical_minutes'] = this.criticalMinutes;
      json[r'latest_event_id'] = this.latestEventId;
      json[r'notification_sound'] = this.notificationSound;
    if (this.pendingOrders != null) {
      json[r'pending_orders'] = this.pendingOrders;
    } else {
      json[r'pending_orders'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'server_time'] = this.serverTime.toUtc().toIso8601String();
      json[r'station'] = this.station;
    if (this.tickets != null) {
      json[r'tickets'] = this.tickets;
    } else {
      json[r'tickets'] = null;
    }
      json[r'warning_minutes'] = this.warningMinutes;
    return json;
  }

  /// Returns a new [KdsSnapshotDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static KdsSnapshotDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'auto_accept'), 'Required key "KdsSnapshotDTO[auto_accept]" is missing from JSON.');
        assert(json[r'auto_accept'] != null, 'Required key "KdsSnapshotDTO[auto_accept]" has a null value in JSON.');
        assert(json.containsKey(r'auto_print'), 'Required key "KdsSnapshotDTO[auto_print]" is missing from JSON.');
        assert(json[r'auto_print'] != null, 'Required key "KdsSnapshotDTO[auto_print]" has a null value in JSON.');
        assert(json.containsKey(r'auto_receive'), 'Required key "KdsSnapshotDTO[auto_receive]" is missing from JSON.');
        assert(json[r'auto_receive'] != null, 'Required key "KdsSnapshotDTO[auto_receive]" has a null value in JSON.');
        assert(json.containsKey(r'critical_minutes'), 'Required key "KdsSnapshotDTO[critical_minutes]" is missing from JSON.');
        assert(json[r'critical_minutes'] != null, 'Required key "KdsSnapshotDTO[critical_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'latest_event_id'), 'Required key "KdsSnapshotDTO[latest_event_id]" is missing from JSON.');
        assert(json[r'latest_event_id'] != null, 'Required key "KdsSnapshotDTO[latest_event_id]" has a null value in JSON.');
        assert(json.containsKey(r'notification_sound'), 'Required key "KdsSnapshotDTO[notification_sound]" is missing from JSON.');
        assert(json[r'notification_sound'] != null, 'Required key "KdsSnapshotDTO[notification_sound]" has a null value in JSON.');
        assert(json.containsKey(r'pending_orders'), 'Required key "KdsSnapshotDTO[pending_orders]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "KdsSnapshotDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "KdsSnapshotDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'server_time'), 'Required key "KdsSnapshotDTO[server_time]" is missing from JSON.');
        assert(json[r'server_time'] != null, 'Required key "KdsSnapshotDTO[server_time]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "KdsSnapshotDTO[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "KdsSnapshotDTO[station]" has a null value in JSON.');
        assert(json.containsKey(r'tickets'), 'Required key "KdsSnapshotDTO[tickets]" is missing from JSON.');
        assert(json.containsKey(r'warning_minutes'), 'Required key "KdsSnapshotDTO[warning_minutes]" is missing from JSON.');
        assert(json[r'warning_minutes'] != null, 'Required key "KdsSnapshotDTO[warning_minutes]" has a null value in JSON.');
        return true;
      }());

      return KdsSnapshotDTO(
        autoAccept: mapValueOfType<bool>(json, r'auto_accept')!,
        autoPrint: mapValueOfType<bool>(json, r'auto_print')!,
        autoReceive: mapValueOfType<bool>(json, r'auto_receive')!,
        criticalMinutes: mapValueOfType<int>(json, r'critical_minutes')!,
        latestEventId: mapValueOfType<int>(json, r'latest_event_id')!,
        notificationSound: mapValueOfType<String>(json, r'notification_sound')!,
        pendingOrders: CustomerOrderDTO.listFromJson(json[r'pending_orders']),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        serverTime: mapDateTime(json, r'server_time', r'')!,
        station: mapValueOfType<String>(json, r'station')!,
        tickets: KdsTicketDTO.listFromJson(json[r'tickets']),
        warningMinutes: mapValueOfType<int>(json, r'warning_minutes')!,
      );
    }
    return null;
  }

  static List<KdsSnapshotDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <KdsSnapshotDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = KdsSnapshotDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, KdsSnapshotDTO> mapFromJson(dynamic json) {
    final map = <String, KdsSnapshotDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = KdsSnapshotDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of KdsSnapshotDTO-objects as value to a dart map
  static Map<String, List<KdsSnapshotDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<KdsSnapshotDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = KdsSnapshotDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'auto_accept',
    'auto_print',
    'auto_receive',
    'critical_minutes',
    'latest_event_id',
    'notification_sound',
    'pending_orders',
    'restaurant_id',
    'server_time',
    'station',
    'tickets',
    'warning_minutes',
  };
}

