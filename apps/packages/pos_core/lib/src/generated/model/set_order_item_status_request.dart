//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetOrderItemStatusRequest {
  /// Returns a new [SetOrderItemStatusRequest] instance.
  SetOrderItemStatusRequest({
    required this.status,
  });

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetOrderItemStatusRequest &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (status.hashCode);

  @override
  String toString() => 'SetOrderItemStatusRequest[status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [SetOrderItemStatusRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetOrderItemStatusRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'status'), 'Required key "SetOrderItemStatusRequest[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "SetOrderItemStatusRequest[status]" has a null value in JSON.');
        return true;
      }());

      return SetOrderItemStatusRequest(
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<SetOrderItemStatusRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetOrderItemStatusRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetOrderItemStatusRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetOrderItemStatusRequest> mapFromJson(dynamic json) {
    final map = <String, SetOrderItemStatusRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetOrderItemStatusRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetOrderItemStatusRequest-objects as value to a dart map
  static Map<String, List<SetOrderItemStatusRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetOrderItemStatusRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetOrderItemStatusRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'status',
  };
}

