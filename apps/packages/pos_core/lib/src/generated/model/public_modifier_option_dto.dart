//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicModifierOptionDTO {
  /// Returns a new [PublicModifierOptionDTO] instance.
  PublicModifierOptionDTO({
    required this.groupId,
    required this.id,
    required this.nameEn,
    required this.namePt,
    required this.priceAdjustmentCents,
    required this.sortOrder,
  });

  String groupId;

  String id;

  String nameEn;

  String namePt;

  int priceAdjustmentCents;

  int sortOrder;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicModifierOptionDTO &&
    other.groupId == groupId &&
    other.id == id &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.priceAdjustmentCents == priceAdjustmentCents &&
    other.sortOrder == sortOrder;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (groupId.hashCode) +
    (id.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (priceAdjustmentCents.hashCode) +
    (sortOrder.hashCode);

  @override
  String toString() => 'PublicModifierOptionDTO[groupId=$groupId, id=$id, nameEn=$nameEn, namePt=$namePt, priceAdjustmentCents=$priceAdjustmentCents, sortOrder=$sortOrder]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'group_id'] = this.groupId;
      json[r'id'] = this.id;
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
      json[r'price_adjustment_cents'] = this.priceAdjustmentCents;
      json[r'sort_order'] = this.sortOrder;
    return json;
  }

  /// Returns a new [PublicModifierOptionDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicModifierOptionDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'group_id'), 'Required key "PublicModifierOptionDTO[group_id]" is missing from JSON.');
        assert(json[r'group_id'] != null, 'Required key "PublicModifierOptionDTO[group_id]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PublicModifierOptionDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PublicModifierOptionDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "PublicModifierOptionDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "PublicModifierOptionDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "PublicModifierOptionDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "PublicModifierOptionDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'price_adjustment_cents'), 'Required key "PublicModifierOptionDTO[price_adjustment_cents]" is missing from JSON.');
        assert(json[r'price_adjustment_cents'] != null, 'Required key "PublicModifierOptionDTO[price_adjustment_cents]" has a null value in JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "PublicModifierOptionDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "PublicModifierOptionDTO[sort_order]" has a null value in JSON.');
        return true;
      }());

      return PublicModifierOptionDTO(
        groupId: mapValueOfType<String>(json, r'group_id')!,
        id: mapValueOfType<String>(json, r'id')!,
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        priceAdjustmentCents: mapValueOfType<int>(json, r'price_adjustment_cents')!,
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
      );
    }
    return null;
  }

  static List<PublicModifierOptionDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicModifierOptionDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicModifierOptionDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicModifierOptionDTO> mapFromJson(dynamic json) {
    final map = <String, PublicModifierOptionDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicModifierOptionDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicModifierOptionDTO-objects as value to a dart map
  static Map<String, List<PublicModifierOptionDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicModifierOptionDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicModifierOptionDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'group_id',
    'id',
    'name_en',
    'name_pt',
    'price_adjustment_cents',
    'sort_order',
  };
}

