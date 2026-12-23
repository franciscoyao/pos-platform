//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class TransferSessionRequest {
  /// Returns a new [TransferSessionRequest] instance.
  TransferSessionRequest({
    required this.tableId,
  });

  String tableId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TransferSessionRequest &&
    other.tableId == tableId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (tableId.hashCode);

  @override
  String toString() => 'TransferSessionRequest[tableId=$tableId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'table_id'] = this.tableId;
    return json;
  }

  /// Returns a new [TransferSessionRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TransferSessionRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'table_id'), 'Required key "TransferSessionRequest[table_id]" is missing from JSON.');
        assert(json[r'table_id'] != null, 'Required key "TransferSessionRequest[table_id]" has a null value in JSON.');
        return true;
      }());

      return TransferSessionRequest(
        tableId: mapValueOfType<String>(json, r'table_id')!,
      );
    }
    return null;
  }

  static List<TransferSessionRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TransferSessionRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TransferSessionRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TransferSessionRequest> mapFromJson(dynamic json) {
    final map = <String, TransferSessionRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TransferSessionRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TransferSessionRequest-objects as value to a dart map
  static Map<String, List<TransferSessionRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TransferSessionRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TransferSessionRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'table_id',
  };
}

