//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CloneProductRequest {
  /// Returns a new [CloneProductRequest] instance.
  CloneProductRequest({
    required this.categoryId,
    required this.targetMenuId,
  });

  String? categoryId;

  String targetMenuId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CloneProductRequest &&
    other.categoryId == categoryId &&
    other.targetMenuId == targetMenuId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (categoryId == null ? 0 : categoryId!.hashCode) +
    (targetMenuId.hashCode);

  @override
  String toString() => 'CloneProductRequest[categoryId=$categoryId, targetMenuId=$targetMenuId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.categoryId != null) {
      json[r'category_id'] = this.categoryId;
    } else {
      json[r'category_id'] = null;
    }
      json[r'target_menu_id'] = this.targetMenuId;
    return json;
  }

  /// Returns a new [CloneProductRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CloneProductRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'category_id'), 'Required key "CloneProductRequest[category_id]" is missing from JSON.');
        assert(json.containsKey(r'target_menu_id'), 'Required key "CloneProductRequest[target_menu_id]" is missing from JSON.');
        assert(json[r'target_menu_id'] != null, 'Required key "CloneProductRequest[target_menu_id]" has a null value in JSON.');
        return true;
      }());

      return CloneProductRequest(
        categoryId: mapValueOfType<String>(json, r'category_id'),
        targetMenuId: mapValueOfType<String>(json, r'target_menu_id')!,
      );
    }
    return null;
  }

  static List<CloneProductRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CloneProductRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CloneProductRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CloneProductRequest> mapFromJson(dynamic json) {
    final map = <String, CloneProductRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CloneProductRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CloneProductRequest-objects as value to a dart map
  static Map<String, List<CloneProductRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CloneProductRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CloneProductRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'category_id',
    'target_menu_id',
  };
}

