//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReorderCategoriesRequest {
  /// Returns a new [ReorderCategoriesRequest] instance.
  ReorderCategoriesRequest({
    this.categoryIds = const [],
  });

  List<String>? categoryIds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReorderCategoriesRequest &&
    _deepEquality.equals(other.categoryIds, categoryIds);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (categoryIds == null ? 0 : categoryIds!.hashCode);

  @override
  String toString() => 'ReorderCategoriesRequest[categoryIds=$categoryIds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.categoryIds != null) {
      json[r'category_ids'] = this.categoryIds;
    } else {
      json[r'category_ids'] = null;
    }
    return json;
  }

  /// Returns a new [ReorderCategoriesRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReorderCategoriesRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'category_ids'), 'Required key "ReorderCategoriesRequest[category_ids]" is missing from JSON.');
        return true;
      }());

      return ReorderCategoriesRequest(
        categoryIds: json[r'category_ids'] is Iterable
            ? (json[r'category_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ReorderCategoriesRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReorderCategoriesRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReorderCategoriesRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReorderCategoriesRequest> mapFromJson(dynamic json) {
    final map = <String, ReorderCategoriesRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReorderCategoriesRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReorderCategoriesRequest-objects as value to a dart map
  static Map<String, List<ReorderCategoriesRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReorderCategoriesRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReorderCategoriesRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'category_ids',
  };
}

