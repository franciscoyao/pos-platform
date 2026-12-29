//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SeparateSessionRequest {
  /// Returns a new [SeparateSessionRequest] instance.
  SeparateSessionRequest({
    this.billItemIds = const [],
    required this.sourceSessionId,
  });

  List<String> billItemIds;

  String sourceSessionId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SeparateSessionRequest &&
    _deepEquality.equals(other.billItemIds, billItemIds) &&
    other.sourceSessionId == sourceSessionId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (billItemIds.hashCode) +
    (sourceSessionId.hashCode);

  @override
  String toString() => 'SeparateSessionRequest[billItemIds=$billItemIds, sourceSessionId=$sourceSessionId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'bill_item_ids'] = this.billItemIds;
      json[r'source_session_id'] = this.sourceSessionId;
    return json;
  }

  /// Returns a new [SeparateSessionRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SeparateSessionRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'source_session_id'), 'Required key "SeparateSessionRequest[source_session_id]" is missing from JSON.');
        assert(json[r'source_session_id'] != null, 'Required key "SeparateSessionRequest[source_session_id]" has a null value in JSON.');
        return true;
      }());

      return SeparateSessionRequest(
        billItemIds: json[r'bill_item_ids'] is Iterable
            ? (json[r'bill_item_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        sourceSessionId: mapValueOfType<String>(json, r'source_session_id')!,
      );
    }
    return null;
  }

  static List<SeparateSessionRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SeparateSessionRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SeparateSessionRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SeparateSessionRequest> mapFromJson(dynamic json) {
    final map = <String, SeparateSessionRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SeparateSessionRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SeparateSessionRequest-objects as value to a dart map
  static Map<String, List<SeparateSessionRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SeparateSessionRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SeparateSessionRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'source_session_id',
  };
}

