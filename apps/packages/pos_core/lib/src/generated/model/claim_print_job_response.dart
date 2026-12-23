//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ClaimPrintJobResponse {
  /// Returns a new [ClaimPrintJobResponse] instance.
  ClaimPrintJobResponse({
    required this.job,
  });

  ClaimedPrintJobDTO job;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ClaimPrintJobResponse &&
    other.job == job;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (job.hashCode);

  @override
  String toString() => 'ClaimPrintJobResponse[job=$job]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'job'] = this.job;
    return json;
  }

  /// Returns a new [ClaimPrintJobResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ClaimPrintJobResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'job'), 'Required key "ClaimPrintJobResponse[job]" is missing from JSON.');
        assert(json[r'job'] != null, 'Required key "ClaimPrintJobResponse[job]" has a null value in JSON.');
        return true;
      }());

      return ClaimPrintJobResponse(
        job: ClaimedPrintJobDTO.fromJson(json[r'job'])!,
      );
    }
    return null;
  }

  static List<ClaimPrintJobResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ClaimPrintJobResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimPrintJobResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ClaimPrintJobResponse> mapFromJson(dynamic json) {
    final map = <String, ClaimPrintJobResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ClaimPrintJobResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ClaimPrintJobResponse-objects as value to a dart map
  static Map<String, List<ClaimPrintJobResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ClaimPrintJobResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ClaimPrintJobResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'job',
  };
}

