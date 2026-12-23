//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ShareProductRequest {
  /// Returns a new [ShareProductRequest] instance.
  ShareProductRequest({
    this.copyPhoto,
    this.targetMenuIds = const [],
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? copyPhoto;

  List<String>? targetMenuIds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShareProductRequest &&
    other.copyPhoto == copyPhoto &&
    _deepEquality.equals(other.targetMenuIds, targetMenuIds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (copyPhoto == null ? 0 : copyPhoto!.hashCode) +
    (targetMenuIds == null ? 0 : targetMenuIds!.hashCode);

  @override
  String toString() => 'ShareProductRequest[copyPhoto=$copyPhoto, targetMenuIds=$targetMenuIds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.copyPhoto != null) {
      json[r'copy_photo'] = this.copyPhoto;
    } else {
      json[r'copy_photo'] = null;
    }
    if (this.targetMenuIds != null) {
      json[r'target_menu_ids'] = this.targetMenuIds;
    } else {
      json[r'target_menu_ids'] = null;
    }
    return json;
  }

  /// Returns a new [ShareProductRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShareProductRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'target_menu_ids'), 'Required key "ShareProductRequest[target_menu_ids]" is missing from JSON.');
        return true;
      }());

      return ShareProductRequest(
        copyPhoto: mapValueOfType<bool>(json, r'copy_photo'),
        targetMenuIds: json[r'target_menu_ids'] is Iterable
            ? (json[r'target_menu_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ShareProductRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShareProductRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShareProductRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShareProductRequest> mapFromJson(dynamic json) {
    final map = <String, ShareProductRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShareProductRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShareProductRequest-objects as value to a dart map
  static Map<String, List<ShareProductRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShareProductRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShareProductRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'target_menu_ids',
  };
}

