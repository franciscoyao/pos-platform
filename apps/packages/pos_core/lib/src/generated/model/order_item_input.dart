//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class OrderItemInput {
  /// Returns a new [OrderItemInput] instance.
  OrderItemInput({
    required this.course,
    this.modifierOptionIds = const [],
    required this.notes,
    required this.productId,
    required this.quantity,
  });

  String course;

  List<String>? modifierOptionIds;

  String notes;

  String productId;

  int quantity;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OrderItemInput &&
    other.course == course &&
    _deepEquality.equals(other.modifierOptionIds, modifierOptionIds) &&
    other.notes == notes &&
    other.productId == productId &&
    other.quantity == quantity;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (course.hashCode) +
    (modifierOptionIds == null ? 0 : modifierOptionIds!.hashCode) +
    (notes.hashCode) +
    (productId.hashCode) +
    (quantity.hashCode);

  @override
  String toString() => 'OrderItemInput[course=$course, modifierOptionIds=$modifierOptionIds, notes=$notes, productId=$productId, quantity=$quantity]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'course'] = this.course;
    if (this.modifierOptionIds != null) {
      json[r'modifier_option_ids'] = this.modifierOptionIds;
    } else {
      json[r'modifier_option_ids'] = null;
    }
      json[r'notes'] = this.notes;
      json[r'product_id'] = this.productId;
      json[r'quantity'] = this.quantity;
    return json;
  }

  /// Returns a new [OrderItemInput] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OrderItemInput? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'course'), 'Required key "OrderItemInput[course]" is missing from JSON.');
        assert(json[r'course'] != null, 'Required key "OrderItemInput[course]" has a null value in JSON.');
        assert(json.containsKey(r'modifier_option_ids'), 'Required key "OrderItemInput[modifier_option_ids]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "OrderItemInput[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "OrderItemInput[notes]" has a null value in JSON.');
        assert(json.containsKey(r'product_id'), 'Required key "OrderItemInput[product_id]" is missing from JSON.');
        assert(json[r'product_id'] != null, 'Required key "OrderItemInput[product_id]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "OrderItemInput[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "OrderItemInput[quantity]" has a null value in JSON.');
        return true;
      }());

      return OrderItemInput(
        course: mapValueOfType<String>(json, r'course')!,
        modifierOptionIds: json[r'modifier_option_ids'] is Iterable
            ? (json[r'modifier_option_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        notes: mapValueOfType<String>(json, r'notes')!,
        productId: mapValueOfType<String>(json, r'product_id')!,
        quantity: mapValueOfType<int>(json, r'quantity')!,
      );
    }
    return null;
  }

  static List<OrderItemInput> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OrderItemInput>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OrderItemInput.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OrderItemInput> mapFromJson(dynamic json) {
    final map = <String, OrderItemInput>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OrderItemInput.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OrderItemInput-objects as value to a dart map
  static Map<String, List<OrderItemInput>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OrderItemInput>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OrderItemInput.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'course',
    'modifier_option_ids',
    'notes',
    'product_id',
    'quantity',
  };
}

