//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CreateReservationBlockRequest {
  /// Returns a new [CreateReservationBlockRequest] instance.
  CreateReservationBlockRequest({
    required this.endsAt,
    this.reason,
    required this.startsAt,
    this.tableId,
  });

  String endsAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reason;

  String startsAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? tableId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateReservationBlockRequest &&
    other.endsAt == endsAt &&
    other.reason == reason &&
    other.startsAt == startsAt &&
    other.tableId == tableId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (endsAt.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (startsAt.hashCode) +
    (tableId == null ? 0 : tableId!.hashCode);

  @override
  String toString() => 'CreateReservationBlockRequest[endsAt=$endsAt, reason=$reason, startsAt=$startsAt, tableId=$tableId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ends_at'] = this.endsAt;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
      json[r'starts_at'] = this.startsAt;
    if (this.tableId != null) {
      json[r'table_id'] = this.tableId;
    } else {
      json[r'table_id'] = null;
    }
    return json;
  }

  /// Returns a new [CreateReservationBlockRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateReservationBlockRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'ends_at'), 'Required key "CreateReservationBlockRequest[ends_at]" is missing from JSON.');
        assert(json[r'ends_at'] != null, 'Required key "CreateReservationBlockRequest[ends_at]" has a null value in JSON.');
        assert(json.containsKey(r'starts_at'), 'Required key "CreateReservationBlockRequest[starts_at]" is missing from JSON.');
        assert(json[r'starts_at'] != null, 'Required key "CreateReservationBlockRequest[starts_at]" has a null value in JSON.');
        return true;
      }());

      return CreateReservationBlockRequest(
        endsAt: mapValueOfType<String>(json, r'ends_at')!,
        reason: mapValueOfType<String>(json, r'reason'),
        startsAt: mapValueOfType<String>(json, r'starts_at')!,
        tableId: mapValueOfType<String>(json, r'table_id'),
      );
    }
    return null;
  }

  static List<CreateReservationBlockRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateReservationBlockRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateReservationBlockRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateReservationBlockRequest> mapFromJson(dynamic json) {
    final map = <String, CreateReservationBlockRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateReservationBlockRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateReservationBlockRequest-objects as value to a dart map
  static Map<String, List<CreateReservationBlockRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateReservationBlockRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateReservationBlockRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ends_at',
    'starts_at',
  };
}

