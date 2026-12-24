//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicProductDTO {
  /// Returns a new [PublicProductDTO] instance.
  PublicProductDTO({
    this.allergens = const [],
    required this.available,
    required this.categoryId,
    required this.dailySpecial,
    required this.descriptionEn,
    required this.descriptionPt,
    this.dietary = const [],
    required this.hasPhoto,
    required this.id,
    required this.inStock,
    this.modifierGroups = const [],
    required this.nameEn,
    required this.namePt,
    required this.photoUpdatedAt,
    required this.priceCents,
    required this.sortOrder,
    required this.station,
    required this.vatRateBps,
  });

  List<String>? allergens;

  bool available;

  String? categoryId;

  bool dailySpecial;

  String descriptionEn;

  String descriptionPt;

  List<String>? dietary;

  bool hasPhoto;

  String id;

  bool inStock;

  List<PublicModifierGroupDTO>? modifierGroups;

  String nameEn;

  String namePt;

  DateTime? photoUpdatedAt;

  int priceCents;

  int sortOrder;

  String station;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicProductDTO &&
    _deepEquality.equals(other.allergens, allergens) &&
    other.available == available &&
    other.categoryId == categoryId &&
    other.dailySpecial == dailySpecial &&
    other.descriptionEn == descriptionEn &&
    other.descriptionPt == descriptionPt &&
    _deepEquality.equals(other.dietary, dietary) &&
    other.hasPhoto == hasPhoto &&
    other.id == id &&
    other.inStock == inStock &&
    _deepEquality.equals(other.modifierGroups, modifierGroups) &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.photoUpdatedAt == photoUpdatedAt &&
    other.priceCents == priceCents &&
    other.sortOrder == sortOrder &&
    other.station == station &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allergens == null ? 0 : allergens!.hashCode) +
    (available.hashCode) +
    (categoryId == null ? 0 : categoryId!.hashCode) +
    (dailySpecial.hashCode) +
    (descriptionEn.hashCode) +
    (descriptionPt.hashCode) +
    (dietary == null ? 0 : dietary!.hashCode) +
    (hasPhoto.hashCode) +
    (id.hashCode) +
    (inStock.hashCode) +
    (modifierGroups == null ? 0 : modifierGroups!.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (photoUpdatedAt == null ? 0 : photoUpdatedAt!.hashCode) +
    (priceCents.hashCode) +
    (sortOrder.hashCode) +
    (station.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'PublicProductDTO[allergens=$allergens, available=$available, categoryId=$categoryId, dailySpecial=$dailySpecial, descriptionEn=$descriptionEn, descriptionPt=$descriptionPt, dietary=$dietary, hasPhoto=$hasPhoto, id=$id, inStock=$inStock, modifierGroups=$modifierGroups, nameEn=$nameEn, namePt=$namePt, photoUpdatedAt=$photoUpdatedAt, priceCents=$priceCents, sortOrder=$sortOrder, station=$station, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.allergens != null) {
      json[r'allergens'] = this.allergens;
    } else {
      json[r'allergens'] = null;
    }
      json[r'available'] = this.available;
    if (this.categoryId != null) {
      json[r'category_id'] = this.categoryId;
    } else {
      json[r'category_id'] = null;
    }
      json[r'daily_special'] = this.dailySpecial;
      json[r'description_en'] = this.descriptionEn;
      json[r'description_pt'] = this.descriptionPt;
    if (this.dietary != null) {
      json[r'dietary'] = this.dietary;
    } else {
      json[r'dietary'] = null;
    }
      json[r'has_photo'] = this.hasPhoto;
      json[r'id'] = this.id;
      json[r'in_stock'] = this.inStock;
    if (this.modifierGroups != null) {
      json[r'modifier_groups'] = this.modifierGroups;
    } else {
      json[r'modifier_groups'] = null;
    }
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
    if (this.photoUpdatedAt != null) {
      json[r'photo_updated_at'] = this.photoUpdatedAt!.toUtc().toIso8601String();
    } else {
      json[r'photo_updated_at'] = null;
    }
      json[r'price_cents'] = this.priceCents;
      json[r'sort_order'] = this.sortOrder;
      json[r'station'] = this.station;
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [PublicProductDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicProductDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'allergens'), 'Required key "PublicProductDTO[allergens]" is missing from JSON.');
        assert(json.containsKey(r'available'), 'Required key "PublicProductDTO[available]" is missing from JSON.');
        assert(json[r'available'] != null, 'Required key "PublicProductDTO[available]" has a null value in JSON.');
        assert(json.containsKey(r'category_id'), 'Required key "PublicProductDTO[category_id]" is missing from JSON.');
        assert(json.containsKey(r'daily_special'), 'Required key "PublicProductDTO[daily_special]" is missing from JSON.');
        assert(json[r'daily_special'] != null, 'Required key "PublicProductDTO[daily_special]" has a null value in JSON.');
        assert(json.containsKey(r'description_en'), 'Required key "PublicProductDTO[description_en]" is missing from JSON.');
        assert(json[r'description_en'] != null, 'Required key "PublicProductDTO[description_en]" has a null value in JSON.');
        assert(json.containsKey(r'description_pt'), 'Required key "PublicProductDTO[description_pt]" is missing from JSON.');
        assert(json[r'description_pt'] != null, 'Required key "PublicProductDTO[description_pt]" has a null value in JSON.');
        assert(json.containsKey(r'dietary'), 'Required key "PublicProductDTO[dietary]" is missing from JSON.');
        assert(json.containsKey(r'has_photo'), 'Required key "PublicProductDTO[has_photo]" is missing from JSON.');
        assert(json[r'has_photo'] != null, 'Required key "PublicProductDTO[has_photo]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PublicProductDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PublicProductDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'in_stock'), 'Required key "PublicProductDTO[in_stock]" is missing from JSON.');
        assert(json[r'in_stock'] != null, 'Required key "PublicProductDTO[in_stock]" has a null value in JSON.');
        assert(json.containsKey(r'modifier_groups'), 'Required key "PublicProductDTO[modifier_groups]" is missing from JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "PublicProductDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "PublicProductDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "PublicProductDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "PublicProductDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'photo_updated_at'), 'Required key "PublicProductDTO[photo_updated_at]" is missing from JSON.');
        assert(json.containsKey(r'price_cents'), 'Required key "PublicProductDTO[price_cents]" is missing from JSON.');
        assert(json[r'price_cents'] != null, 'Required key "PublicProductDTO[price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "PublicProductDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "PublicProductDTO[sort_order]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "PublicProductDTO[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "PublicProductDTO[station]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "PublicProductDTO[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "PublicProductDTO[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return PublicProductDTO(
        allergens: json[r'allergens'] is Iterable
            ? (json[r'allergens'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        available: mapValueOfType<bool>(json, r'available')!,
        categoryId: mapValueOfType<String>(json, r'category_id'),
        dailySpecial: mapValueOfType<bool>(json, r'daily_special')!,
        descriptionEn: mapValueOfType<String>(json, r'description_en')!,
        descriptionPt: mapValueOfType<String>(json, r'description_pt')!,
        dietary: json[r'dietary'] is Iterable
            ? (json[r'dietary'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        hasPhoto: mapValueOfType<bool>(json, r'has_photo')!,
        id: mapValueOfType<String>(json, r'id')!,
        inStock: mapValueOfType<bool>(json, r'in_stock')!,
        modifierGroups: PublicModifierGroupDTO.listFromJson(json[r'modifier_groups']),
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        photoUpdatedAt: mapDateTime(json, r'photo_updated_at', r''),
        priceCents: mapValueOfType<int>(json, r'price_cents')!,
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
        station: mapValueOfType<String>(json, r'station')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<PublicProductDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicProductDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicProductDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicProductDTO> mapFromJson(dynamic json) {
    final map = <String, PublicProductDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicProductDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicProductDTO-objects as value to a dart map
  static Map<String, List<PublicProductDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicProductDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicProductDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'allergens',
    'available',
    'category_id',
    'daily_special',
    'description_en',
    'description_pt',
    'dietary',
    'has_photo',
    'id',
    'in_stock',
    'modifier_groups',
    'name_en',
    'name_pt',
    'photo_updated_at',
    'price_cents',
    'sort_order',
    'station',
    'vat_rate_bps',
  };
}

