//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReservationDTO {
  /// Returns a new [ReservationDTO] instance.
  ReservationDTO({
    required this.bufferMinutes,
    this.cancelToken,
    required this.cancellationReason,
    required this.cancelledAt,
    required this.createdAt,
    required this.customerName,
    required this.durationMinutes,
    required this.email,
    required this.endsAt,
    required this.id,
    required this.localDate,
    required this.localTime,
    required this.notes,
    required this.partySize,
    required this.phone,
    required this.reference,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantTimezone,
    required this.seatedAt,
    required this.sessionId,
    required this.startsAt,
    required this.status,
    required this.tableId,
    this.tableIds = const [],
    required this.tableLabel,
    this.tables = const [],
    required this.updatedAt,
  });

  int bufferMinutes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? cancelToken;

  String cancellationReason;

  DateTime? cancelledAt;

  DateTime createdAt;

  String customerName;

  int durationMinutes;

  String email;

  DateTime endsAt;

  String id;

  String localDate;

  String localTime;

  String notes;

  int partySize;

  String phone;

  String reference;

  String restaurantId;

  String restaurantName;

  String restaurantTimezone;

  DateTime? seatedAt;

  String? sessionId;

  DateTime startsAt;

  String status;

  String? tableId;

  List<String>? tableIds;

  String tableLabel;

  List<ReservationTableDTO>? tables;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReservationDTO &&
    other.bufferMinutes == bufferMinutes &&
    other.cancelToken == cancelToken &&
    other.cancellationReason == cancellationReason &&
    other.cancelledAt == cancelledAt &&
    other.createdAt == createdAt &&
    other.customerName == customerName &&
    other.durationMinutes == durationMinutes &&
    other.email == email &&
    other.endsAt == endsAt &&
    other.id == id &&
    other.localDate == localDate &&
    other.localTime == localTime &&
    other.notes == notes &&
    other.partySize == partySize &&
    other.phone == phone &&
    other.reference == reference &&
    other.restaurantId == restaurantId &&
    other.restaurantName == restaurantName &&
    other.restaurantTimezone == restaurantTimezone &&
    other.seatedAt == seatedAt &&
    other.sessionId == sessionId &&
    other.startsAt == startsAt &&
    other.status == status &&
    other.tableId == tableId &&
    _deepEquality.equals(other.tableIds, tableIds) &&
    other.tableLabel == tableLabel &&
    _deepEquality.equals(other.tables, tables) &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (bufferMinutes.hashCode) +
    (cancelToken == null ? 0 : cancelToken!.hashCode) +
    (cancellationReason.hashCode) +
    (cancelledAt == null ? 0 : cancelledAt!.hashCode) +
    (createdAt.hashCode) +
    (customerName.hashCode) +
    (durationMinutes.hashCode) +
    (email.hashCode) +
    (endsAt.hashCode) +
    (id.hashCode) +
    (localDate.hashCode) +
    (localTime.hashCode) +
    (notes.hashCode) +
    (partySize.hashCode) +
    (phone.hashCode) +
    (reference.hashCode) +
    (restaurantId.hashCode) +
    (restaurantName.hashCode) +
    (restaurantTimezone.hashCode) +
    (seatedAt == null ? 0 : seatedAt!.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (startsAt.hashCode) +
    (status.hashCode) +
    (tableId == null ? 0 : tableId!.hashCode) +
    (tableIds == null ? 0 : tableIds!.hashCode) +
    (tableLabel.hashCode) +
    (tables == null ? 0 : tables!.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'ReservationDTO[bufferMinutes=$bufferMinutes, cancelToken=$cancelToken, cancellationReason=$cancellationReason, cancelledAt=$cancelledAt, createdAt=$createdAt, customerName=$customerName, durationMinutes=$durationMinutes, email=$email, endsAt=$endsAt, id=$id, localDate=$localDate, localTime=$localTime, notes=$notes, partySize=$partySize, phone=$phone, reference=$reference, restaurantId=$restaurantId, restaurantName=$restaurantName, restaurantTimezone=$restaurantTimezone, seatedAt=$seatedAt, sessionId=$sessionId, startsAt=$startsAt, status=$status, tableId=$tableId, tableIds=$tableIds, tableLabel=$tableLabel, tables=$tables, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'buffer_minutes'] = this.bufferMinutes;
    if (this.cancelToken != null) {
      json[r'cancel_token'] = this.cancelToken;
    } else {
      json[r'cancel_token'] = null;
    }
      json[r'cancellation_reason'] = this.cancellationReason;
    if (this.cancelledAt != null) {
      json[r'cancelled_at'] = this.cancelledAt!.toUtc().toIso8601String();
    } else {
      json[r'cancelled_at'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'customer_name'] = this.customerName;
      json[r'duration_minutes'] = this.durationMinutes;
      json[r'email'] = this.email;
      json[r'ends_at'] = this.endsAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'local_date'] = this.localDate;
      json[r'local_time'] = this.localTime;
      json[r'notes'] = this.notes;
      json[r'party_size'] = this.partySize;
      json[r'phone'] = this.phone;
      json[r'reference'] = this.reference;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'restaurant_name'] = this.restaurantName;
      json[r'restaurant_timezone'] = this.restaurantTimezone;
    if (this.seatedAt != null) {
      json[r'seated_at'] = this.seatedAt!.toUtc().toIso8601String();
    } else {
      json[r'seated_at'] = null;
    }
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
      json[r'starts_at'] = this.startsAt.toUtc().toIso8601String();
      json[r'status'] = this.status;
    if (this.tableId != null) {
      json[r'table_id'] = this.tableId;
    } else {
      json[r'table_id'] = null;
    }
    if (this.tableIds != null) {
      json[r'table_ids'] = this.tableIds;
    } else {
      json[r'table_ids'] = null;
    }
      json[r'table_label'] = this.tableLabel;
    if (this.tables != null) {
      json[r'tables'] = this.tables;
    } else {
      json[r'tables'] = null;
    }
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ReservationDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReservationDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'buffer_minutes'), 'Required key "ReservationDTO[buffer_minutes]" is missing from JSON.');
        assert(json[r'buffer_minutes'] != null, 'Required key "ReservationDTO[buffer_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'cancellation_reason'), 'Required key "ReservationDTO[cancellation_reason]" is missing from JSON.');
        assert(json[r'cancellation_reason'] != null, 'Required key "ReservationDTO[cancellation_reason]" has a null value in JSON.');
        assert(json.containsKey(r'cancelled_at'), 'Required key "ReservationDTO[cancelled_at]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "ReservationDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "ReservationDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'customer_name'), 'Required key "ReservationDTO[customer_name]" is missing from JSON.');
        assert(json[r'customer_name'] != null, 'Required key "ReservationDTO[customer_name]" has a null value in JSON.');
        assert(json.containsKey(r'duration_minutes'), 'Required key "ReservationDTO[duration_minutes]" is missing from JSON.');
        assert(json[r'duration_minutes'] != null, 'Required key "ReservationDTO[duration_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "ReservationDTO[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "ReservationDTO[email]" has a null value in JSON.');
        assert(json.containsKey(r'ends_at'), 'Required key "ReservationDTO[ends_at]" is missing from JSON.');
        assert(json[r'ends_at'] != null, 'Required key "ReservationDTO[ends_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ReservationDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ReservationDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'local_date'), 'Required key "ReservationDTO[local_date]" is missing from JSON.');
        assert(json[r'local_date'] != null, 'Required key "ReservationDTO[local_date]" has a null value in JSON.');
        assert(json.containsKey(r'local_time'), 'Required key "ReservationDTO[local_time]" is missing from JSON.');
        assert(json[r'local_time'] != null, 'Required key "ReservationDTO[local_time]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "ReservationDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "ReservationDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'party_size'), 'Required key "ReservationDTO[party_size]" is missing from JSON.');
        assert(json[r'party_size'] != null, 'Required key "ReservationDTO[party_size]" has a null value in JSON.');
        assert(json.containsKey(r'phone'), 'Required key "ReservationDTO[phone]" is missing from JSON.');
        assert(json[r'phone'] != null, 'Required key "ReservationDTO[phone]" has a null value in JSON.');
        assert(json.containsKey(r'reference'), 'Required key "ReservationDTO[reference]" is missing from JSON.');
        assert(json[r'reference'] != null, 'Required key "ReservationDTO[reference]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "ReservationDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "ReservationDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_name'), 'Required key "ReservationDTO[restaurant_name]" is missing from JSON.');
        assert(json[r'restaurant_name'] != null, 'Required key "ReservationDTO[restaurant_name]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_timezone'), 'Required key "ReservationDTO[restaurant_timezone]" is missing from JSON.');
        assert(json[r'restaurant_timezone'] != null, 'Required key "ReservationDTO[restaurant_timezone]" has a null value in JSON.');
        assert(json.containsKey(r'seated_at'), 'Required key "ReservationDTO[seated_at]" is missing from JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "ReservationDTO[session_id]" is missing from JSON.');
        assert(json.containsKey(r'starts_at'), 'Required key "ReservationDTO[starts_at]" is missing from JSON.');
        assert(json[r'starts_at'] != null, 'Required key "ReservationDTO[starts_at]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "ReservationDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "ReservationDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'table_id'), 'Required key "ReservationDTO[table_id]" is missing from JSON.');
        assert(json.containsKey(r'table_ids'), 'Required key "ReservationDTO[table_ids]" is missing from JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "ReservationDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "ReservationDTO[table_label]" has a null value in JSON.');
        assert(json.containsKey(r'tables'), 'Required key "ReservationDTO[tables]" is missing from JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "ReservationDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "ReservationDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return ReservationDTO(
        bufferMinutes: mapValueOfType<int>(json, r'buffer_minutes')!,
        cancelToken: mapValueOfType<String>(json, r'cancel_token'),
        cancellationReason: mapValueOfType<String>(json, r'cancellation_reason')!,
        cancelledAt: mapDateTime(json, r'cancelled_at', r''),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        customerName: mapValueOfType<String>(json, r'customer_name')!,
        durationMinutes: mapValueOfType<int>(json, r'duration_minutes')!,
        email: mapValueOfType<String>(json, r'email')!,
        endsAt: mapDateTime(json, r'ends_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        localDate: mapValueOfType<String>(json, r'local_date')!,
        localTime: mapValueOfType<String>(json, r'local_time')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        partySize: mapValueOfType<int>(json, r'party_size')!,
        phone: mapValueOfType<String>(json, r'phone')!,
        reference: mapValueOfType<String>(json, r'reference')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        restaurantName: mapValueOfType<String>(json, r'restaurant_name')!,
        restaurantTimezone: mapValueOfType<String>(json, r'restaurant_timezone')!,
        seatedAt: mapDateTime(json, r'seated_at', r''),
        sessionId: mapValueOfType<String>(json, r'session_id'),
        startsAt: mapDateTime(json, r'starts_at', r'')!,
        status: mapValueOfType<String>(json, r'status')!,
        tableId: mapValueOfType<String>(json, r'table_id'),
        tableIds: json[r'table_ids'] is Iterable
            ? (json[r'table_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
        tables: ReservationTableDTO.listFromJson(json[r'tables']),
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<ReservationDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReservationDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReservationDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReservationDTO> mapFromJson(dynamic json) {
    final map = <String, ReservationDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReservationDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReservationDTO-objects as value to a dart map
  static Map<String, List<ReservationDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReservationDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReservationDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'buffer_minutes',
    'cancellation_reason',
    'cancelled_at',
    'created_at',
    'customer_name',
    'duration_minutes',
    'email',
    'ends_at',
    'id',
    'local_date',
    'local_time',
    'notes',
    'party_size',
    'phone',
    'reference',
    'restaurant_id',
    'restaurant_name',
    'restaurant_timezone',
    'seated_at',
    'session_id',
    'starts_at',
    'status',
    'table_id',
    'table_ids',
    'table_label',
    'tables',
    'updated_at',
  };
}

