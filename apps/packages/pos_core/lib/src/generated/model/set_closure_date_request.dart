//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetClosureDateRequest {
  /// Returns a new [SetClosureDateRequest] instance.
  SetClosureDateRequest({
    required this.closureDate,
    required this.reason,
  });

  String closureDate;

  String reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetClosureDateRequest &&
    other.closureDate == closureDate &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (closureDate.hashCode) +
    (reason.hashCode);

  @override
  String toString() => 'SetClosureDateRequest[closureDate=$closureDate, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'closure_date'] = this.closureDate;
      json[r'reason'] = this.reason;
    return json;
  }

  /// Returns a new [SetClosureDateRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetClosureDateRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'closure_date'), 'Required key "SetClosureDateRequest[closure_date]" is missing from JSON.');
        assert(json[r'closure_date'] != null, 'Required key "SetClosureDateRequest[closure_date]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "SetClosureDateRequest[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "SetClosureDateRequest[reason]" has a null value in JSON.');
        return true;
      }());

      return SetClosureDateRequest(
        closureDate: mapValueOfType<String>(json, r'closure_date')!,
        reason: mapValueOfType<String>(json, r'reason')!,
      );
    }
    return null;
  }

  static List<SetClosureDateRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetClosureDateRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetClosureDateRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetClosureDateRequest> mapFromJson(dynamic json) {
    final map = <String, SetClosureDateRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetClosureDateRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetClosureDateRequest-objects as value to a dart map
  static Map<String, List<SetClosureDateRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetClosureDateRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetClosureDateRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'closure_date',
    'reason',
  };
}

