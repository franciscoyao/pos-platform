//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ProductGroupAssignment {
  /// Returns a new [ProductGroupAssignment] instance.
  ProductGroupAssignment({
    required this.groupId,
    this.maxSelections,
    this.minSelections,
    this.required_,
  });

  String groupId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? maxSelections;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? minSelections;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? required_;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProductGroupAssignment &&
    other.groupId == groupId &&
    other.maxSelections == maxSelections &&
    other.minSelections == minSelections &&
    other.required_ == required_;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (groupId.hashCode) +
    (maxSelections == null ? 0 : maxSelections!.hashCode) +
    (minSelections == null ? 0 : minSelections!.hashCode) +
    (required_ == null ? 0 : required_!.hashCode);

  @override
  String toString() => 'ProductGroupAssignment[groupId=$groupId, maxSelections=$maxSelections, minSelections=$minSelections, required_=$required_]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'group_id'] = this.groupId;
    if (this.maxSelections != null) {
      json[r'max_selections'] = this.maxSelections;
    } else {
      json[r'max_selections'] = null;
    }
    if (this.minSelections != null) {
      json[r'min_selections'] = this.minSelections;
    } else {
      json[r'min_selections'] = null;
    }
    if (this.required_ != null) {
      json[r'required'] = this.required_;
    } else {
      json[r'required'] = null;
    }
    return json;
  }

  /// Returns a new [ProductGroupAssignment] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProductGroupAssignment? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'group_id'), 'Required key "ProductGroupAssignment[group_id]" is missing from JSON.');
        assert(json[r'group_id'] != null, 'Required key "ProductGroupAssignment[group_id]" has a null value in JSON.');
        return true;
      }());

      return ProductGroupAssignment(
        groupId: mapValueOfType<String>(json, r'group_id')!,
        maxSelections: mapValueOfType<int>(json, r'max_selections'),
        minSelections: mapValueOfType<int>(json, r'min_selections'),
        required_: mapValueOfType<bool>(json, r'required'),
      );
    }
    return null;
  }

  static List<ProductGroupAssignment> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProductGroupAssignment>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProductGroupAssignment.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProductGroupAssignment> mapFromJson(dynamic json) {
    final map = <String, ProductGroupAssignment>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProductGroupAssignment.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProductGroupAssignment-objects as value to a dart map
  static Map<String, List<ProductGroupAssignment>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProductGroupAssignment>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProductGroupAssignment.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'group_id',
  };
}

