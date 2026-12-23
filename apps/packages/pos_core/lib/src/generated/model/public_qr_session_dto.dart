//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicQRSessionDTO {
  /// Returns a new [PublicQRSessionDTO] instance.
  PublicQRSessionDTO({
    required this.approvalRequired,
    required this.bill,
    required this.closedAt,
    required this.currency,
    required this.guestCount,
    required this.id,
    required this.openedAt,
    this.orders = const [],
    required this.qrOrderingEnabled,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantTimezone,
    required this.status,
    required this.tableId,
    required this.tableLabel,
    required this.updatedAt,
    required this.zoneName,
  });

  bool approvalRequired;

  PublicQRBillDTO bill;

  DateTime? closedAt;

  String currency;

  int guestCount;

  String id;

  DateTime openedAt;

  List<PublicOrderDTO>? orders;

  bool qrOrderingEnabled;

  String restaurantId;

  String restaurantName;

  String restaurantTimezone;

  String status;

  String tableId;

  String tableLabel;

  DateTime updatedAt;

  String zoneName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicQRSessionDTO &&
    other.approvalRequired == approvalRequired &&
    other.bill == bill &&
    other.closedAt == closedAt &&
    other.currency == currency &&
    other.guestCount == guestCount &&
    other.id == id &&
    other.openedAt == openedAt &&
    _deepEquality.equals(other.orders, orders) &&
    other.qrOrderingEnabled == qrOrderingEnabled &&
    other.restaurantId == restaurantId &&
    other.restaurantName == restaurantName &&
    other.restaurantTimezone == restaurantTimezone &&
    other.status == status &&
    other.tableId == tableId &&
    other.tableLabel == tableLabel &&
    other.updatedAt == updatedAt &&
    other.zoneName == zoneName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (approvalRequired.hashCode) +
    (bill.hashCode) +
    (closedAt == null ? 0 : closedAt!.hashCode) +
    (currency.hashCode) +
    (guestCount.hashCode) +
    (id.hashCode) +
    (openedAt.hashCode) +
    (orders == null ? 0 : orders!.hashCode) +
    (qrOrderingEnabled.hashCode) +
    (restaurantId.hashCode) +
    (restaurantName.hashCode) +
    (restaurantTimezone.hashCode) +
    (status.hashCode) +
    (tableId.hashCode) +
    (tableLabel.hashCode) +
    (updatedAt.hashCode) +
    (zoneName.hashCode);

  @override
  String toString() => 'PublicQRSessionDTO[approvalRequired=$approvalRequired, bill=$bill, closedAt=$closedAt, currency=$currency, guestCount=$guestCount, id=$id, openedAt=$openedAt, orders=$orders, qrOrderingEnabled=$qrOrderingEnabled, restaurantId=$restaurantId, restaurantName=$restaurantName, restaurantTimezone=$restaurantTimezone, status=$status, tableId=$tableId, tableLabel=$tableLabel, updatedAt=$updatedAt, zoneName=$zoneName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'approval_required'] = this.approvalRequired;
      json[r'bill'] = this.bill;
    if (this.closedAt != null) {
      json[r'closed_at'] = this.closedAt!.toUtc().toIso8601String();
    } else {
      json[r'closed_at'] = null;
    }
      json[r'currency'] = this.currency;
      json[r'guest_count'] = this.guestCount;
      json[r'id'] = this.id;
      json[r'opened_at'] = this.openedAt.toUtc().toIso8601String();
    if (this.orders != null) {
      json[r'orders'] = this.orders;
    } else {
      json[r'orders'] = null;
    }
      json[r'qr_ordering_enabled'] = this.qrOrderingEnabled;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'restaurant_name'] = this.restaurantName;
      json[r'restaurant_timezone'] = this.restaurantTimezone;
      json[r'status'] = this.status;
      json[r'table_id'] = this.tableId;
      json[r'table_label'] = this.tableLabel;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'zone_name'] = this.zoneName;
    return json;
  }

  /// Returns a new [PublicQRSessionDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicQRSessionDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'approval_required'), 'Required key "PublicQRSessionDTO[approval_required]" is missing from JSON.');
        assert(json[r'approval_required'] != null, 'Required key "PublicQRSessionDTO[approval_required]" has a null value in JSON.');
        assert(json.containsKey(r'bill'), 'Required key "PublicQRSessionDTO[bill]" is missing from JSON.');
        assert(json[r'bill'] != null, 'Required key "PublicQRSessionDTO[bill]" has a null value in JSON.');
        assert(json.containsKey(r'closed_at'), 'Required key "PublicQRSessionDTO[closed_at]" is missing from JSON.');
        assert(json.containsKey(r'currency'), 'Required key "PublicQRSessionDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "PublicQRSessionDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'guest_count'), 'Required key "PublicQRSessionDTO[guest_count]" is missing from JSON.');
        assert(json[r'guest_count'] != null, 'Required key "PublicQRSessionDTO[guest_count]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PublicQRSessionDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PublicQRSessionDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'opened_at'), 'Required key "PublicQRSessionDTO[opened_at]" is missing from JSON.');
        assert(json[r'opened_at'] != null, 'Required key "PublicQRSessionDTO[opened_at]" has a null value in JSON.');
        assert(json.containsKey(r'orders'), 'Required key "PublicQRSessionDTO[orders]" is missing from JSON.');
        assert(json.containsKey(r'qr_ordering_enabled'), 'Required key "PublicQRSessionDTO[qr_ordering_enabled]" is missing from JSON.');
        assert(json[r'qr_ordering_enabled'] != null, 'Required key "PublicQRSessionDTO[qr_ordering_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "PublicQRSessionDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "PublicQRSessionDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "PublicQRSessionDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "PublicQRSessionDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_timezone'), 'Required key "PublicQRSessionDTO[restaurant_timezone]" is missing from JSON.');
        assert(json[r'restaurant_timezone'] != null, 'Required key "PublicQRSessionDTO[restaurant_timezone]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "PublicQRSessionDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "PublicQRSessionDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'table_id'), 'Required key "PublicQRSessionDTO[table_id]" is missing from JSON.');
        assert(json[r'table_id'] != null, 'Required key "PublicQRSessionDTO[table_id]" has a null value in JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "PublicQRSessionDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "PublicQRSessionDTO[table_label]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "PublicQRSessionDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "PublicQRSessionDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'zone_name'), 'Required key "PublicQRSessionDTO[zone_name]" is missing from JSON.');
        assert(json[r'zone_name'] != null, 'Required key "PublicQRSessionDTO[zone_name]" has a null value in JSON.');
        return true;
      }());

      return PublicQRSessionDTO(
        approvalRequired: mapValueOfType<bool>(json, r'approval_required')!,
        bill: PublicQRBillDTO.fromJson(json[r'bill'])!,
        closedAt: mapDateTime(json, r'closed_at', r''),
        currency: mapValueOfType<String>(json, r'currency')!,
        guestCount: mapValueOfType<int>(json, r'guest_count')!,
        id: mapValueOfType<String>(json, r'id')!,
        openedAt: mapDateTime(json, r'opened_at', r'')!,
        orders: PublicOrderDTO.listFromJson(json[r'orders']),
        qrOrderingEnabled: mapValueOfType<bool>(json, r'qr_ordering_enabled')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        restaurantTimezone: mapValueOfType<String>(json, r'restaurant_timezone')!,
        status: mapValueOfType<String>(json, r'status')!,
        tableId: mapValueOfType<String>(json, r'table_id')!,
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        zoneName: mapValueOfType<String>(json, r'zone_name')!,
      );
    }
    return null;
  }

  static List<PublicQRSessionDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicQRSessionDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicQRSessionDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicQRSessionDTO> mapFromJson(dynamic json) {
    final map = <String, PublicQRSessionDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicQRSessionDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicQRSessionDTO-objects as value to a dart map
  static Map<String, List<PublicQRSessionDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicQRSessionDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicQRSessionDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'approval_required',
    'bill',
    'closed_at',
    'currency',
    'guest_count',
    'id',
    'opened_at',
    'orders',
    'qr_ordering_enabled',
    'restaurant_id',
    'restaurant_name',
    'restaurant_timezone',
    'status',
    'table_id',
    'table_label',
    'updated_at',
    'zone_name',
  };
}

