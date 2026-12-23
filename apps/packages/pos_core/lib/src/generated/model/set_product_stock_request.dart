//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetProductStockRequest {
  /// Returns a new [SetProductStockRequest] instance.
  SetProductStockRequest({
    required this.inStock,
  });

  bool inStock;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetProductStockRequest &&
    other.inStock == inStock;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (inStock.hashCode);

  @override
  String toString() => 'SetProductStockRequest[inStock=$inStock]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'in_stock'] = this.inStock;
    return json;
  }

  /// Returns a new [SetProductStockRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetProductStockRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'in_stock'), 'Required key "SetProductStockRequest[in_stock]" is missing from JSON.');
        assert(json[r'in_stock'] != null, 'Required key "SetProductStockRequest[in_stock]" has a null value in JSON.');
        return true;
      }());

      return SetProductStockRequest(
        inStock: mapValueOfType<bool>(json, r'in_stock')!,
      );
    }
    return null;
  }

  static List<SetProductStockRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetProductStockRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetProductStockRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetProductStockRequest> mapFromJson(dynamic json) {
    final map = <String, SetProductStockRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetProductStockRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetProductStockRequest-objects as value to a dart map
  static Map<String, List<SetProductStockRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetProductStockRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetProductStockRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'in_stock',
  };
}

