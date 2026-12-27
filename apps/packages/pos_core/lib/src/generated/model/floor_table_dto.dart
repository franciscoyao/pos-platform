//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class FloorTableDTO {
  /// Returns a new [FloorTableDTO] instance.
  FloorTableDTO({
    required this.billId,
    required this.billPaidCents,
    required this.billTotalCents,
    required this.guestCount,
    required this.mergedIntoSessionId,
    required this.mergedIntoTableLabel,
    required this.openedAt,
    required this.sessionId,
    required this.status,
  });

  String? billId;

  int billPaidCents;

  int billTotalCents;

  int guestCount;

  String? mergedIntoSessionId;

  String mergedIntoTableLabel;

  DateTime? openedAt;

  String? sessionId;

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FloorTableDTO &&
    other.billId == billId &&
    other.billPaidCents == billPaidCents &&
    other.billTotalCents == billTotalCents &&
    other.guestCount == guestCount &&
    other.mergedIntoSessionId == mergedIntoSessionId &&
    other.mergedIntoTableLabel == mergedIntoTableLabel &&
    other.openedAt == openedAt &&
    other.sessionId == sessionId &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (billId == null ? 0 : billId!.hashCode) +
    (billPaidCents.hashCode) +
    (billTotalCents.hashCode) +
    (guestCount.hashCode) +
    (mergedIntoSessionId == null ? 0 : mergedIntoSessionId!.hashCode) +
    (mergedIntoTableLabel.hashCode) +
    (openedAt == null ? 0 : openedAt!.hashCode) +
    (sessionId == null ? 0 : sessionId!.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'FloorTableDTO[billId=$billId, billPaidCents=$billPaidCents, billTotalCents=$billTotalCents, guestCount=$guestCount, mergedIntoSessionId=$mergedIntoSessionId, mergedIntoTableLabel=$mergedIntoTableLabel, openedAt=$openedAt, sessionId=$sessionId, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.billId != null) {
      json[r'bill_id'] = this.billId;
    } else {
      json[r'bill_id'] = null;
    }
      json[r'bill_paid_cents'] = this.billPaidCents;
      json[r'bill_total_cents'] = this.billTotalCents;
      json[r'guest_count'] = this.guestCount;
    if (this.mergedIntoSessionId != null) {
      json[r'merged_into_session_id'] = this.mergedIntoSessionId;
    } else {
      json[r'merged_into_session_id'] = null;
    }
      json[r'merged_into_table_label'] = this.mergedIntoTableLabel;
    if (this.openedAt != null) {
      json[r'opened_at'] = this.openedAt!.toUtc().toIso8601String();
    } else {
      json[r'opened_at'] = null;
    }
    if (this.sessionId != null) {
      json[r'session_id'] = this.sessionId;
    } else {
      json[r'session_id'] = null;
    }
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [FloorTableDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FloorTableDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'bill_id'), 'Required key "FloorTableDTO[bill_id]" is missing from JSON.');
        assert(json.containsKey(r'bill_paid_cents'), 'Required key "FloorTableDTO[bill_paid_cents]" is missing from JSON.');
        assert(json[r'bill_paid_cents'] != null, 'Required key "FloorTableDTO[bill_paid_cents]" has a null value in JSON.');
        assert(json.containsKey(r'bill_total_cents'), 'Required key "FloorTableDTO[bill_total_cents]" is missing from JSON.');
        assert(json[r'bill_total_cents'] != null, 'Required key "FloorTableDTO[bill_total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'guest_count'), 'Required key "FloorTableDTO[guest_count]" is missing from JSON.');
        assert(json[r'guest_count'] != null, 'Required key "FloorTableDTO[guest_count]" has a null value in JSON.');
        assert(json.containsKey(r'merged_into_session_id'), 'Required key "FloorTableDTO[merged_into_session_id]" is missing from JSON.');
        assert(json.containsKey(r'merged_into_table_label'), 'Required key "FloorTableDTO[merged_into_table_label]" is missing from JSON.');
        assert(json[r'merged_into_table_label'] != null, 'Required key "FloorTableDTO[merged_into_table_label]" has a null value in JSON.');
        assert(json.containsKey(r'opened_at'), 'Required key "FloorTableDTO[opened_at]" is missing from JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "FloorTableDTO[session_id]" is missing from JSON.');
        assert(json.containsKey(r'status'), 'Required key "FloorTableDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "FloorTableDTO[status]" has a null value in JSON.');
        return true;
      }());

      return FloorTableDTO(
        billId: mapValueOfType<String>(json, r'bill_id'),
        billPaidCents: mapValueOfType<int>(json, r'bill_paid_cents')!,
        billTotalCents: mapValueOfType<int>(json, r'bill_total_cents')!,
        guestCount: mapValueOfType<int>(json, r'guest_count')!,
        mergedIntoSessionId: mapValueOfType<String>(json, r'merged_into_session_id'),
        mergedIntoTableLabel: mapValueOfType<String>(json, r'merged_into_table_label')!,
        openedAt: mapDateTime(json, r'opened_at', r''),
        sessionId: mapValueOfType<String>(json, r'session_id'),
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<FloorTableDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FloorTableDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FloorTableDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FloorTableDTO> mapFromJson(dynamic json) {
    final map = <String, FloorTableDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FloorTableDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FloorTableDTO-objects as value to a dart map
  static Map<String, List<FloorTableDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FloorTableDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FloorTableDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'bill_id',
    'bill_paid_cents',
    'bill_total_cents',
    'guest_count',
    'merged_into_session_id',
    'merged_into_table_label',
    'opened_at',
    'session_id',
    'status',
  };
}

