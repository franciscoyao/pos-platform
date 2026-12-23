//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicOrderItemDTO {
  /// Returns a new [PublicOrderItemDTO] instance.
  PublicOrderItemDTO({
    this.allergens = const [],
    required this.course,
    required this.id,
    required this.lineTotalCents,
    this.modifiers = const [],
    required this.nameEn,
    required this.namePt,
    required this.notes,
    required this.productId,
    required this.quantity,
    required this.unitPriceCents,
  });

  List<String>? allergens;

  String course;

  String id;

  int lineTotalCents;

  List<OrderModifierDTO>? modifiers;

  String nameEn;

  String namePt;

  String notes;

  String? productId;

  int quantity;

  int unitPriceCents;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicOrderItemDTO &&
    _deepEquality.equals(other.allergens, allergens) &&
    other.course == course &&
    other.id == id &&
    other.lineTotalCents == lineTotalCents &&
    _deepEquality.equals(other.modifiers, modifiers) &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.notes == notes &&
    other.productId == productId &&
    other.quantity == quantity &&
    other.unitPriceCents == unitPriceCents;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allergens == null ? 0 : allergens!.hashCode) +
    (course.hashCode) +
    (id.hashCode) +
    (lineTotalCents.hashCode) +
    (modifiers == null ? 0 : modifiers!.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (notes.hashCode) +
    (productId == null ? 0 : productId!.hashCode) +
    (quantity.hashCode) +
    (unitPriceCents.hashCode);

  @override
  String toString() => 'PublicOrderItemDTO[allergens=$allergens, course=$course, id=$id, lineTotalCents=$lineTotalCents, modifiers=$modifiers, nameEn=$nameEn, namePt=$namePt, notes=$notes, productId=$productId, quantity=$quantity, unitPriceCents=$unitPriceCents]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.allergens != null) {
      json[r'allergens'] = this.allergens;
    } else {
      json[r'allergens'] = null;
    }
      json[r'course'] = this.course;
      json[r'id'] = this.id;
      json[r'line_total_cents'] = this.lineTotalCents;
    if (this.modifiers != null) {
      json[r'modifiers'] = this.modifiers;
    } else {
      json[r'modifiers'] = null;
    }
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
      json[r'notes'] = this.notes;
    if (this.productId != null) {
      json[r'product_id'] = this.productId;
    } else {
      json[r'product_id'] = null;
    }
      json[r'quantity'] = this.quantity;
      json[r'unit_price_cents'] = this.unitPriceCents;
    return json;
  }

  /// Returns a new [PublicOrderItemDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicOrderItemDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'allergens'), 'Required key "PublicOrderItemDTO[allergens]" is missing from JSON.');
        assert(json.containsKey(r'course'), 'Required key "PublicOrderItemDTO[course]" is missing from JSON.');
        assert(json[r'course'] != null, 'Required key "PublicOrderItemDTO[course]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PublicOrderItemDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PublicOrderItemDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'line_total_cents'), 'Required key "PublicOrderItemDTO[line_total_cents]" is missing from JSON.');
        assert(json[r'line_total_cents'] != null, 'Required key "PublicOrderItemDTO[line_total_cents]" has a null value in JSON.');
        assert(json.containsKey(r'modifiers'), 'Required key "PublicOrderItemDTO[modifiers]" is missing from JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "PublicOrderItemDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "PublicOrderItemDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "PublicOrderItemDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "PublicOrderItemDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "PublicOrderItemDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "PublicOrderItemDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'product_id'), 'Required key "PublicOrderItemDTO[product_id]" is missing from JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "PublicOrderItemDTO[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "PublicOrderItemDTO[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'unit_price_cents'), 'Required key "PublicOrderItemDTO[unit_price_cents]" is missing from JSON.');
        assert(json[r'unit_price_cents'] != null, 'Required key "PublicOrderItemDTO[unit_price_cents]" has a null value in JSON.');
        return true;
      }());

      return PublicOrderItemDTO(
        allergens: json[r'allergens'] is Iterable
            ? (json[r'allergens'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        course: mapValueOfType<String>(json, r'course')!,
        id: mapValueOfType<String>(json, r'id')!,
        lineTotalCents: mapValueOfType<int>(json, r'line_total_cents')!,
        modifiers: OrderModifierDTO.listFromJson(json[r'modifiers']),
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        productId: mapValueOfType<String>(json, r'product_id'),
        quantity: mapValueOfType<int>(json, r'quantity')!,
        unitPriceCents: mapValueOfType<int>(json, r'unit_price_cents')!,
      );
    }
    return null;
  }

  static List<PublicOrderItemDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicOrderItemDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicOrderItemDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicOrderItemDTO> mapFromJson(dynamic json) {
    final map = <String, PublicOrderItemDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicOrderItemDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicOrderItemDTO-objects as value to a dart map
  static Map<String, List<PublicOrderItemDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicOrderItemDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicOrderItemDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'allergens',
    'course',
    'id',
    'line_total_cents',
    'modifiers',
    'name_en',
    'name_pt',
    'notes',
    'product_id',
    'quantity',
    'unit_price_cents',
  };
}

