//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class UpdateSessionGuestsRequest {
  /// Returns a new [UpdateSessionGuestsRequest] instance.
  UpdateSessionGuestsRequest({
    required this.guestCount,
  });

  int guestCount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateSessionGuestsRequest &&
    other.guestCount == guestCount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (guestCount.hashCode);

  @override
  String toString() => 'UpdateSessionGuestsRequest[guestCount=$guestCount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'guest_count'] = this.guestCount;
    return json;
  }

  /// Returns a new [UpdateSessionGuestsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateSessionGuestsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'guest_count'), 'Required key "UpdateSessionGuestsRequest[guest_count]" is missing from JSON.');
        assert(json[r'guest_count'] != null, 'Required key "UpdateSessionGuestsRequest[guest_count]" has a null value in JSON.');
        return true;
      }());

      return UpdateSessionGuestsRequest(
        guestCount: mapValueOfType<int>(json, r'guest_count')!,
      );
    }
    return null;
  }

  static List<UpdateSessionGuestsRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateSessionGuestsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateSessionGuestsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateSessionGuestsRequest> mapFromJson(dynamic json) {
    final map = <String, UpdateSessionGuestsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateSessionGuestsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateSessionGuestsRequest-objects as value to a dart map
  static Map<String, List<UpdateSessionGuestsRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateSessionGuestsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateSessionGuestsRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'guest_count',
  };
}

