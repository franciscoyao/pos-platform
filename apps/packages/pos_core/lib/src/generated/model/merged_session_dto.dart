//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class MergedSessionDTO {
  /// Returns a new [MergedSessionDTO] instance.
  MergedSessionDTO({
    required this.guestCount,
    required this.openedAt,
    required this.orderCount,
    required this.sessionId,
    required this.status,
    required this.tableId,
    required this.tableLabel,
  });

  int guestCount;

  DateTime openedAt;

  int orderCount;

  String sessionId;

  String status;

  String tableId;

  String tableLabel;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MergedSessionDTO &&
    other.guestCount == guestCount &&
    other.openedAt == openedAt &&
    other.orderCount == orderCount &&
    other.sessionId == sessionId &&
    other.status == status &&
    other.tableId == tableId &&
    other.tableLabel == tableLabel;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (guestCount.hashCode) +
    (openedAt.hashCode) +
    (orderCount.hashCode) +
    (sessionId.hashCode) +
    (status.hashCode) +
    (tableId.hashCode) +
    (tableLabel.hashCode);

  @override
  String toString() => 'MergedSessionDTO[guestCount=$guestCount, openedAt=$openedAt, orderCount=$orderCount, sessionId=$sessionId, status=$status, tableId=$tableId, tableLabel=$tableLabel]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'guest_count'] = this.guestCount;
      json[r'opened_at'] = this.openedAt.toUtc().toIso8601String();
      json[r'order_count'] = this.orderCount;
      json[r'session_id'] = this.sessionId;
      json[r'status'] = this.status;
      json[r'table_id'] = this.tableId;
      json[r'table_label'] = this.tableLabel;
    return json;
  }

  /// Returns a new [MergedSessionDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MergedSessionDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'guest_count'), 'Required key "MergedSessionDTO[guest_count]" is missing from JSON.');
        assert(json[r'guest_count'] != null, 'Required key "MergedSessionDTO[guest_count]" has a null value in JSON.');
        assert(json.containsKey(r'opened_at'), 'Required key "MergedSessionDTO[opened_at]" is missing from JSON.');
        assert(json[r'opened_at'] != null, 'Required key "MergedSessionDTO[opened_at]" has a null value in JSON.');
        assert(json.containsKey(r'order_count'), 'Required key "MergedSessionDTO[order_count]" is missing from JSON.');
        assert(json[r'order_count'] != null, 'Required key "MergedSessionDTO[order_count]" has a null value in JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "MergedSessionDTO[session_id]" is missing from JSON.');
        assert(json[r'session_id'] != null, 'Required key "MergedSessionDTO[session_id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "MergedSessionDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "MergedSessionDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'table_id'), 'Required key "MergedSessionDTO[table_id]" is missing from JSON.');
        assert(json[r'table_id'] != null, 'Required key "MergedSessionDTO[table_id]" has a null value in JSON.');
        assert(json.containsKey(r'table_label'), 'Required key "MergedSessionDTO[table_label]" is missing from JSON.');
        assert(json[r'table_label'] != null, 'Required key "MergedSessionDTO[table_label]" has a null value in JSON.');
        return true;
      }());

      return MergedSessionDTO(
        guestCount: mapValueOfType<int>(json, r'guest_count')!,
        openedAt: mapDateTime(json, r'opened_at', r'')!,
        orderCount: mapValueOfType<int>(json, r'order_count')!,
        sessionId: mapValueOfType<String>(json, r'session_id')!,
        status: mapValueOfType<String>(json, r'status')!,
        tableId: mapValueOfType<String>(json, r'table_id')!,
        tableLabel: mapValueOfType<String>(json, r'table_label')!,
      );
    }
    return null;
  }

  static List<MergedSessionDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MergedSessionDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MergedSessionDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MergedSessionDTO> mapFromJson(dynamic json) {
    final map = <String, MergedSessionDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MergedSessionDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MergedSessionDTO-objects as value to a dart map
  static Map<String, List<MergedSessionDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MergedSessionDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MergedSessionDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'guest_count',
    'opened_at',
    'order_count',
    'session_id',
    'status',
    'table_id',
    'table_label',
  };
}

