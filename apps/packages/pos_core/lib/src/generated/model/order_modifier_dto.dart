//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class OrderModifierDTO {
  /// Returns a new [OrderModifierDTO] instance.
  OrderModifierDTO({
    required this.groupNameEn,
    required this.groupNamePt,
    required this.id,
    required this.optionNameEn,
    required this.optionNamePt,
    required this.priceAdjustmentCents,
  });

  String groupNameEn;

  String groupNamePt;

  String id;

  String optionNameEn;

  String optionNamePt;

  int priceAdjustmentCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OrderModifierDTO &&
    other.groupNameEn == groupNameEn &&
    other.groupNamePt == groupNamePt &&
    other.id == id &&
    other.optionNameEn == optionNameEn &&
    other.optionNamePt == optionNamePt &&
    other.priceAdjustmentCents == priceAdjustmentCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (groupNameEn.hashCode) +
    (groupNamePt.hashCode) +
    (id.hashCode) +
    (optionNameEn.hashCode) +
    (optionNamePt.hashCode) +
    (priceAdjustmentCents.hashCode);

  @override
  String toString() => 'OrderModifierDTO[groupNameEn=$groupNameEn, groupNamePt=$groupNamePt, id=$id, optionNameEn=$optionNameEn, optionNamePt=$optionNamePt, priceAdjustmentCents=$priceAdjustmentCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'group_name_en'] = this.groupNameEn;
      json[r'group_name_pt'] = this.groupNamePt;
      json[r'id'] = this.id;
      json[r'option_name_en'] = this.optionNameEn;
      json[r'option_name_pt'] = this.optionNamePt;
      json[r'price_adjustment_cents'] = this.priceAdjustmentCents;
    return json;
  }

  /// Returns a new [OrderModifierDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static OrderModifierDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'group_name_en'), 'Required key "OrderModifierDTO[group_name_en]" is missing from JSON.');
        assert(json[r'group_name_en'] != null, 'Required key "OrderModifierDTO[group_name_en]" has a null value in JSON.');
        assert(json.containsKey(r'group_name_pt'), 'Required key "OrderModifierDTO[group_name_pt]" is missing from JSON.');
        assert(json[r'group_name_pt'] != null, 'Required key "OrderModifierDTO[group_name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "OrderModifierDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "OrderModifierDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'option_name_en'), 'Required key "OrderModifierDTO[option_name_en]" is missing from JSON.');
        assert(json[r'option_name_en'] != null, 'Required key "OrderModifierDTO[option_name_en]" has a null value in JSON.');
        assert(json.containsKey(r'option_name_pt'), 'Required key "OrderModifierDTO[option_name_pt]" is missing from JSON.');
        assert(json[r'option_name_pt'] != null, 'Required key "OrderModifierDTO[option_name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'price_adjustment_cents'), 'Required key "OrderModifierDTO[price_adjustment_cents]" is missing from JSON.');
        assert(json[r'price_adjustment_cents'] != null, 'Required key "OrderModifierDTO[price_adjustment_cents]" has a null value in JSON.');
        return true;
      }());

      return OrderModifierDTO(
        groupNameEn: mapValueOfType<String>(json, r'group_name_en')!,
        groupNamePt: mapValueOfType<String>(json, r'group_name_pt')!,
        id: mapValueOfType<String>(json, r'id')!,
        optionNameEn: mapValueOfType<String>(json, r'option_name_en')!,
        optionNamePt: mapValueOfType<String>(json, r'option_name_pt')!,
        priceAdjustmentCents: mapValueOfType<int>(json, r'price_adjustment_cents')!,
      );
    }
    return null;
  }

  static List<OrderModifierDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OrderModifierDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OrderModifierDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OrderModifierDTO> mapFromJson(dynamic json) {
    final map = <String, OrderModifierDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = OrderModifierDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OrderModifierDTO-objects as value to a dart map
  static Map<String, List<OrderModifierDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OrderModifierDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OrderModifierDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'group_name_en',
    'group_name_pt',
    'id',
    'option_name_en',
    'option_name_pt',
    'price_adjustment_cents',
  };
}

