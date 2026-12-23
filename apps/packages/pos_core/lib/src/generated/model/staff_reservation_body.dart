//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class StaffReservationBody {
  /// Returns a new [StaffReservationBody] instance.
  StaffReservationBody({
    required this.customerName,
    this.email,
    this.notes,
    required this.partySize,
    required this.phone,
    required this.startsAt,
    this.status,
    this.tableIds = const [],
  });

  String customerName;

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
  String? notes;

  int partySize;

  String phone;

  String startsAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? status;

  List<String>? tableIds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffReservationBody &&
    other.customerName == customerName &&
    other.email == email &&
    other.notes == notes &&
    other.partySize == partySize &&
    other.phone == phone &&
    other.startsAt == startsAt &&
    other.status == status &&
    _deepEquality.equals(other.tableIds, tableIds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (customerName.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (partySize.hashCode) +
    (phone.hashCode) +
    (startsAt.hashCode) +
    (status == null ? 0 : status!.hashCode) +
    (tableIds == null ? 0 : tableIds!.hashCode);

  @override
  String toString() => 'StaffReservationBody[customerName=$customerName, email=$email, notes=$notes, partySize=$partySize, phone=$phone, startsAt=$startsAt, status=$status, tableIds=$tableIds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'customer_name'] = this.customerName;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
      json[r'party_size'] = this.partySize;
      json[r'phone'] = this.phone;
      json[r'starts_at'] = this.startsAt;
    if (this.status != null) {
      json[r'status'] = this.status;
    } else {
      json[r'status'] = null;
    }
    if (this.tableIds != null) {
      json[r'table_ids'] = this.tableIds;
    } else {
      json[r'table_ids'] = null;
    }
    return json;
  }

  /// Returns a new [StaffReservationBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffReservationBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'customer_name'), 'Required key "StaffReservationBody[customer_name]" is missing from JSON.');
        assert(json[r'customer_name'] != null, 'Required key "StaffReservationBody[customer_name]" has a null value in JSON.');
        assert(json.containsKey(r'party_size'), 'Required key "StaffReservationBody[party_size]" is missing from JSON.');
        assert(json[r'party_size'] != null, 'Required key "StaffReservationBody[party_size]" has a null value in JSON.');
        assert(json.containsKey(r'phone'), 'Required key "StaffReservationBody[phone]" is missing from JSON.');
        assert(json[r'phone'] != null, 'Required key "StaffReservationBody[phone]" has a null value in JSON.');
        assert(json.containsKey(r'starts_at'), 'Required key "StaffReservationBody[starts_at]" is missing from JSON.');
        assert(json[r'starts_at'] != null, 'Required key "StaffReservationBody[starts_at]" has a null value in JSON.');
        return true;
      }());

      return StaffReservationBody(
        customerName: mapValueOfType<String>(json, r'customer_name')!,
        email: mapValueOfType<String>(json, r'email'),
        notes: mapValueOfType<String>(json, r'notes'),
        partySize: mapValueOfType<int>(json, r'party_size')!,
        phone: mapValueOfType<String>(json, r'phone')!,
        startsAt: mapValueOfType<String>(json, r'starts_at')!,
        status: mapValueOfType<String>(json, r'status'),
        tableIds: json[r'table_ids'] is Iterable
            ? (json[r'table_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<StaffReservationBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffReservationBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffReservationBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffReservationBody> mapFromJson(dynamic json) {
    final map = <String, StaffReservationBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffReservationBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffReservationBody-objects as value to a dart map
  static Map<String, List<StaffReservationBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffReservationBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffReservationBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'customer_name',
    'party_size',
    'phone',
    'starts_at',
  };
}

