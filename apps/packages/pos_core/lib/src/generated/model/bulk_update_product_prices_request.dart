//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class BulkUpdateProductPricesRequest {
  /// Returns a new [BulkUpdateProductPricesRequest] instance.
  BulkUpdateProductPricesRequest({
    this.updates = const [],
  });

  List<Item>? updates;

  @override
  bool operator ==(Object other) => identical(this, other) || other is BulkUpdateProductPricesRequest &&
    _deepEquality.equals(other.updates, updates);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (updates == null ? 0 : updates!.hashCode);

  @override
  String toString() => 'BulkUpdateProductPricesRequest[updates=$updates]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.updates != null) {
      json[r'updates'] = this.updates;
    } else {
      json[r'updates'] = null;
    }
    return json;
  }

  /// Returns a new [BulkUpdateProductPricesRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static BulkUpdateProductPricesRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'updates'), 'Required key "BulkUpdateProductPricesRequest[updates]" is missing from JSON.');
        return true;
      }());

      return BulkUpdateProductPricesRequest(
        updates: Item.listFromJson(json[r'updates']),
      );
    }
    return null;
  }

  static List<BulkUpdateProductPricesRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <BulkUpdateProductPricesRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = BulkUpdateProductPricesRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, BulkUpdateProductPricesRequest> mapFromJson(dynamic json) {
    final map = <String, BulkUpdateProductPricesRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = BulkUpdateProductPricesRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of BulkUpdateProductPricesRequest-objects as value to a dart map
  static Map<String, List<BulkUpdateProductPricesRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<BulkUpdateProductPricesRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = BulkUpdateProductPricesRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'updates',
  };
}

