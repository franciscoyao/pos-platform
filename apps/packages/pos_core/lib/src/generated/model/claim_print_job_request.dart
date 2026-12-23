//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ClaimPrintJobRequest {
  /// Returns a new [ClaimPrintJobRequest] instance.
  ClaimPrintJobRequest({
    required this.printerId,
    required this.station,
  });

  String printerId;

  String station;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ClaimPrintJobRequest &&
    other.printerId == printerId &&
    other.station == station;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (printerId.hashCode) +
    (station.hashCode);

  @override
  String toString() => 'ClaimPrintJobRequest[printerId=$printerId, station=$station]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'printer_id'] = this.printerId;
      json[r'station'] = this.station;
    return json;
  }

  /// Returns a new [ClaimPrintJobRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ClaimPrintJobRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'printer_id'), 'Required key "ClaimPrintJobRequest[printer_id]" is missing from JSON.');
        assert(json[r'printer_id'] != null, 'Required key "ClaimPrintJobRequest[printer_id]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "ClaimPrintJobRequest[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "ClaimPrintJobRequest[station]" has a null value in JSON.');
        return true;
      }());

      return ClaimPrintJobRequest(
        printerId: mapValueOfType<String>(json, r'printer_id')!,
        station: mapValueOfType<String>(json, r'station')!,
      );
    }
    return null;
  }

  static List<ClaimPrintJobRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ClaimPrintJobRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimPrintJobRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ClaimPrintJobRequest> mapFromJson(dynamic json) {
    final map = <String, ClaimPrintJobRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ClaimPrintJobRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ClaimPrintJobRequest-objects as value to a dart map
  static Map<String, List<ClaimPrintJobRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ClaimPrintJobRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ClaimPrintJobRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'printer_id',
    'station',
  };
}

