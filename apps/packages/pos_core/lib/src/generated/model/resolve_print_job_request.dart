//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ResolvePrintJobRequest {
  /// Returns a new [ResolvePrintJobRequest] instance.
  ResolvePrintJobRequest({
    required this.note,
    required this.status,
  });

  String note;

  String status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ResolvePrintJobRequest &&
    other.note == note &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (note.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'ResolvePrintJobRequest[note=$note, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'note'] = this.note;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [ResolvePrintJobRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ResolvePrintJobRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'note'), 'Required key "ResolvePrintJobRequest[note]" is missing from JSON.');
        assert(json[r'note'] != null, 'Required key "ResolvePrintJobRequest[note]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "ResolvePrintJobRequest[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "ResolvePrintJobRequest[status]" has a null value in JSON.');
        return true;
      }());

      return ResolvePrintJobRequest(
        note: mapValueOfType<String>(json, r'note')!,
        status: mapValueOfType<String>(json, r'status')!,
      );
    }
    return null;
  }

  static List<ResolvePrintJobRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResolvePrintJobRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResolvePrintJobRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ResolvePrintJobRequest> mapFromJson(dynamic json) {
    final map = <String, ResolvePrintJobRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ResolvePrintJobRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ResolvePrintJobRequest-objects as value to a dart map
  static Map<String, List<ResolvePrintJobRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ResolvePrintJobRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ResolvePrintJobRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'note',
    'status',
  };
}

