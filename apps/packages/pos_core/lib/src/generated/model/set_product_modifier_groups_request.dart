//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetProductModifierGroupsRequest {
  /// Returns a new [SetProductModifierGroupsRequest] instance.
  SetProductModifierGroupsRequest({
    this.groupIds = const [],
    this.groups = const [],
  });

  List<String>? groupIds;

  List<ProductGroupAssignment>? groups;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetProductModifierGroupsRequest &&
    _deepEquality.equals(other.groupIds, groupIds) &&
    _deepEquality.equals(other.groups, groups);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (groupIds == null ? 0 : groupIds!.hashCode) +
    (groups == null ? 0 : groups!.hashCode);

  @override
  String toString() => 'SetProductModifierGroupsRequest[groupIds=$groupIds, groups=$groups]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.groupIds != null) {
      json[r'group_ids'] = this.groupIds;
    } else {
      json[r'group_ids'] = null;
    }
    if (this.groups != null) {
      json[r'groups'] = this.groups;
    } else {
      json[r'groups'] = null;
    }
    return json;
  }

  /// Returns a new [SetProductModifierGroupsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetProductModifierGroupsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return SetProductModifierGroupsRequest(
        groupIds: json[r'group_ids'] is Iterable
            ? (json[r'group_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        groups: ProductGroupAssignment.listFromJson(json[r'groups']),
      );
    }
    return null;
  }

  static List<SetProductModifierGroupsRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetProductModifierGroupsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetProductModifierGroupsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetProductModifierGroupsRequest> mapFromJson(dynamic json) {
    final map = <String, SetProductModifierGroupsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetProductModifierGroupsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetProductModifierGroupsRequest-objects as value to a dart map
  static Map<String, List<SetProductModifierGroupsRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetProductModifierGroupsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetProductModifierGroupsRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

