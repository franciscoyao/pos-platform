//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetupStatusResponse {
  /// Returns a new [SetupStatusResponse] instance.
  SetupStatusResponse({
    required this.needsSetup,
    this.organizationName,
  });

  bool needsSetup;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? organizationName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetupStatusResponse &&
    other.needsSetup == needsSetup &&
    other.organizationName == organizationName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (needsSetup.hashCode) +
    (organizationName == null ? 0 : organizationName!.hashCode);

  @override
  String toString() => 'SetupStatusResponse[needsSetup=$needsSetup, organizationName=$organizationName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'needs_setup'] = this.needsSetup;
    if (this.organizationName != null) {
      json[r'organization_name'] = this.organizationName;
    } else {
      json[r'organization_name'] = null;
    }
    return json;
  }

  /// Returns a new [SetupStatusResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetupStatusResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'needs_setup'), 'Required key "SetupStatusResponse[needs_setup]" is missing from JSON.');
        assert(json[r'needs_setup'] != null, 'Required key "SetupStatusResponse[needs_setup]" has a null value in JSON.');
        return true;
      }());

      return SetupStatusResponse(
        needsSetup: mapValueOfType<bool>(json, r'needs_setup')!,
        organizationName: mapValueOfType<String>(json, r'organization_name'),
      );
    }
    return null;
  }

  static List<SetupStatusResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetupStatusResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetupStatusResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetupStatusResponse> mapFromJson(dynamic json) {
    final map = <String, SetupStatusResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetupStatusResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetupStatusResponse-objects as value to a dart map
  static Map<String, List<SetupStatusResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetupStatusResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetupStatusResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'needs_setup',
  };
}

