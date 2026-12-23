//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CloseShiftRequest {
  /// Returns a new [CloseShiftRequest] instance.
  CloseShiftRequest({
    required this.countedClosingCents,
    required this.notes,
  });

  int countedClosingCents;

  String notes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CloseShiftRequest &&
    other.countedClosingCents == countedClosingCents &&
    other.notes == notes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (countedClosingCents.hashCode) +
    (notes.hashCode);

  @override
  String toString() => 'CloseShiftRequest[countedClosingCents=$countedClosingCents, notes=$notes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'counted_closing_cents'] = this.countedClosingCents;
      json[r'notes'] = this.notes;
    return json;
  }

  /// Returns a new [CloseShiftRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CloseShiftRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'counted_closing_cents'), 'Required key "CloseShiftRequest[counted_closing_cents]" is missing from JSON.');
        assert(json[r'counted_closing_cents'] != null, 'Required key "CloseShiftRequest[counted_closing_cents]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "CloseShiftRequest[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "CloseShiftRequest[notes]" has a null value in JSON.');
        return true;
      }());

      return CloseShiftRequest(
        countedClosingCents: mapValueOfType<int>(json, r'counted_closing_cents')!,
        notes: mapValueOfType<String>(json, r'notes')!,
      );
    }
    return null;
  }

  static List<CloseShiftRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CloseShiftRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CloseShiftRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CloseShiftRequest> mapFromJson(dynamic json) {
    final map = <String, CloseShiftRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CloseShiftRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CloseShiftRequest-objects as value to a dart map
  static Map<String, List<CloseShiftRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CloseShiftRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CloseShiftRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'counted_closing_cents',
    'notes',
  };
}

