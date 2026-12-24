//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ProductDTO {
  /// Returns a new [ProductDTO] instance.
  ProductDTO({
    this.allergens = const [],
    required this.archivedAt,
    this.availableDays = const [],
    required this.availableEndTime,
    required this.availableFrom,
    required this.availableStartTime,
    required this.availableUntil,
    required this.categoryId,
    required this.createdAt,
    required this.dailySpecial,
    required this.descriptionEn,
    required this.descriptionPt,
    this.dietary = const [],
    required this.enabled,
    required this.hasPhoto,
    required this.id,
    required this.inStock,
    required this.menuId,
    this.modifierGroupIds = const [],
    this.modifierGroups = const [],
    required this.nameEn,
    required this.namePt,
    required this.prepMinutes,
    required this.priceCents,
    required this.sharedKey,
    required this.sortOrder,
    required this.station,
    required this.updatedAt,
    required this.vatRateBps,
  });

  List<String>? allergens;

  DateTime? archivedAt;

  List<int>? availableDays;

  String availableEndTime;

  String? availableFrom;

  String availableStartTime;

  String? availableUntil;

  String? categoryId;

  DateTime createdAt;

  bool dailySpecial;

  String descriptionEn;

  String descriptionPt;

  List<String>? dietary;

  bool enabled;

  bool hasPhoto;

  String id;

  bool inStock;

  String menuId;

  List<String>? modifierGroupIds;

  List<ProductModifierGroupDTO>? modifierGroups;

  String nameEn;

  String namePt;

  int prepMinutes;

  int priceCents;

  String? sharedKey;

  int sortOrder;

  String station;

  DateTime updatedAt;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProductDTO &&
    _deepEquality.equals(other.allergens, allergens) &&
    other.archivedAt == archivedAt &&
    _deepEquality.equals(other.availableDays, availableDays) &&
    other.availableEndTime == availableEndTime &&
    other.availableFrom == availableFrom &&
    other.availableStartTime == availableStartTime &&
    other.availableUntil == availableUntil &&
    other.categoryId == categoryId &&
    other.createdAt == createdAt &&
    other.dailySpecial == dailySpecial &&
    other.descriptionEn == descriptionEn &&
    other.descriptionPt == descriptionPt &&
    _deepEquality.equals(other.dietary, dietary) &&
    other.enabled == enabled &&
    other.hasPhoto == hasPhoto &&
    other.id == id &&
    other.inStock == inStock &&
    other.menuId == menuId &&
    _deepEquality.equals(other.modifierGroupIds, modifierGroupIds) &&
    _deepEquality.equals(other.modifierGroups, modifierGroups) &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.prepMinutes == prepMinutes &&
    other.priceCents == priceCents &&
    other.sharedKey == sharedKey &&
    other.sortOrder == sortOrder &&
    other.station == station &&
    other.updatedAt == updatedAt &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allergens == null ? 0 : allergens!.hashCode) +
    (archivedAt == null ? 0 : archivedAt!.hashCode) +
    (availableDays == null ? 0 : availableDays!.hashCode) +
    (availableEndTime.hashCode) +
    (availableFrom == null ? 0 : availableFrom!.hashCode) +
    (availableStartTime.hashCode) +
    (availableUntil == null ? 0 : availableUntil!.hashCode) +
    (categoryId == null ? 0 : categoryId!.hashCode) +
    (createdAt.hashCode) +
    (dailySpecial.hashCode) +
    (descriptionEn.hashCode) +
    (descriptionPt.hashCode) +
    (dietary == null ? 0 : dietary!.hashCode) +
    (enabled.hashCode) +
    (hasPhoto.hashCode) +
    (id.hashCode) +
    (inStock.hashCode) +
    (menuId.hashCode) +
    (modifierGroupIds == null ? 0 : modifierGroupIds!.hashCode) +
    (modifierGroups == null ? 0 : modifierGroups!.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (prepMinutes.hashCode) +
    (priceCents.hashCode) +
    (sharedKey == null ? 0 : sharedKey!.hashCode) +
    (sortOrder.hashCode) +
    (station.hashCode) +
    (updatedAt.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'ProductDTO[allergens=$allergens, archivedAt=$archivedAt, availableDays=$availableDays, availableEndTime=$availableEndTime, availableFrom=$availableFrom, availableStartTime=$availableStartTime, availableUntil=$availableUntil, categoryId=$categoryId, createdAt=$createdAt, dailySpecial=$dailySpecial, descriptionEn=$descriptionEn, descriptionPt=$descriptionPt, dietary=$dietary, enabled=$enabled, hasPhoto=$hasPhoto, id=$id, inStock=$inStock, menuId=$menuId, modifierGroupIds=$modifierGroupIds, modifierGroups=$modifierGroups, nameEn=$nameEn, namePt=$namePt, prepMinutes=$prepMinutes, priceCents=$priceCents, sharedKey=$sharedKey, sortOrder=$sortOrder, station=$station, updatedAt=$updatedAt, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.allergens != null) {
      json[r'allergens'] = this.allergens;
    } else {
      json[r'allergens'] = null;
    }
    if (this.archivedAt != null) {
      json[r'archived_at'] = this.archivedAt!.toUtc().toIso8601String();
    } else {
      json[r'archived_at'] = null;
    }
    if (this.availableDays != null) {
      json[r'available_days'] = this.availableDays;
    } else {
      json[r'available_days'] = null;
    }
      json[r'available_end_time'] = this.availableEndTime;
    if (this.availableFrom != null) {
      json[r'available_from'] = this.availableFrom;
    } else {
      json[r'available_from'] = null;
    }
      json[r'available_start_time'] = this.availableStartTime;
    if (this.availableUntil != null) {
      json[r'available_until'] = this.availableUntil;
    } else {
      json[r'available_until'] = null;
    }
    if (this.categoryId != null) {
      json[r'category_id'] = this.categoryId;
    } else {
      json[r'category_id'] = null;
    }
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'daily_special'] = this.dailySpecial;
      json[r'description_en'] = this.descriptionEn;
      json[r'description_pt'] = this.descriptionPt;
    if (this.dietary != null) {
      json[r'dietary'] = this.dietary;
    } else {
      json[r'dietary'] = null;
    }
      json[r'enabled'] = this.enabled;
      json[r'has_photo'] = this.hasPhoto;
      json[r'id'] = this.id;
      json[r'in_stock'] = this.inStock;
      json[r'menu_id'] = this.menuId;
    if (this.modifierGroupIds != null) {
      json[r'modifier_group_ids'] = this.modifierGroupIds;
    } else {
      json[r'modifier_group_ids'] = null;
    }
    if (this.modifierGroups != null) {
      json[r'modifier_groups'] = this.modifierGroups;
    } else {
      json[r'modifier_groups'] = null;
    }
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
      json[r'prep_minutes'] = this.prepMinutes;
      json[r'price_cents'] = this.priceCents;
    if (this.sharedKey != null) {
      json[r'shared_key'] = this.sharedKey;
    } else {
      json[r'shared_key'] = null;
    }
      json[r'sort_order'] = this.sortOrder;
      json[r'station'] = this.station;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [ProductDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProductDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'allergens'), 'Required key "ProductDTO[allergens]" is missing from JSON.');
        assert(json.containsKey(r'archived_at'), 'Required key "ProductDTO[archived_at]" is missing from JSON.');
        assert(json.containsKey(r'available_days'), 'Required key "ProductDTO[available_days]" is missing from JSON.');
        assert(json.containsKey(r'available_end_time'), 'Required key "ProductDTO[available_end_time]" is missing from JSON.');
        assert(json[r'available_end_time'] != null, 'Required key "ProductDTO[available_end_time]" has a null value in JSON.');
        assert(json.containsKey(r'available_from'), 'Required key "ProductDTO[available_from]" is missing from JSON.');
        assert(json.containsKey(r'available_start_time'), 'Required key "ProductDTO[available_start_time]" is missing from JSON.');
        assert(json[r'available_start_time'] != null, 'Required key "ProductDTO[available_start_time]" has a null value in JSON.');
        assert(json.containsKey(r'available_until'), 'Required key "ProductDTO[available_until]" is missing from JSON.');
        assert(json.containsKey(r'category_id'), 'Required key "ProductDTO[category_id]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "ProductDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "ProductDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'daily_special'), 'Required key "ProductDTO[daily_special]" is missing from JSON.');
        assert(json[r'daily_special'] != null, 'Required key "ProductDTO[daily_special]" has a null value in JSON.');
        assert(json.containsKey(r'description_en'), 'Required key "ProductDTO[description_en]" is missing from JSON.');
        assert(json[r'description_en'] != null, 'Required key "ProductDTO[description_en]" has a null value in JSON.');
        assert(json.containsKey(r'description_pt'), 'Required key "ProductDTO[description_pt]" is missing from JSON.');
        assert(json[r'description_pt'] != null, 'Required key "ProductDTO[description_pt]" has a null value in JSON.');
        assert(json.containsKey(r'dietary'), 'Required key "ProductDTO[dietary]" is missing from JSON.');
        assert(json.containsKey(r'enabled'), 'Required key "ProductDTO[enabled]" is missing from JSON.');
        assert(json[r'enabled'] != null, 'Required key "ProductDTO[enabled]" has a null value in JSON.');
        assert(json.containsKey(r'has_photo'), 'Required key "ProductDTO[has_photo]" is missing from JSON.');
        assert(json[r'has_photo'] != null, 'Required key "ProductDTO[has_photo]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ProductDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ProductDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'in_stock'), 'Required key "ProductDTO[in_stock]" is missing from JSON.');
        assert(json[r'in_stock'] != null, 'Required key "ProductDTO[in_stock]" has a null value in JSON.');
        assert(json.containsKey(r'menu_id'), 'Required key "ProductDTO[menu_id]" is missing from JSON.');
        assert(json[r'menu_id'] != null, 'Required key "ProductDTO[menu_id]" has a null value in JSON.');
        assert(json.containsKey(r'modifier_group_ids'), 'Required key "ProductDTO[modifier_group_ids]" is missing from JSON.');
        assert(json.containsKey(r'modifier_groups'), 'Required key "ProductDTO[modifier_groups]" is missing from JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "ProductDTO[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "ProductDTO[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "ProductDTO[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "ProductDTO[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'prep_minutes'), 'Required key "ProductDTO[prep_minutes]" is missing from JSON.');
        assert(json[r'prep_minutes'] != null, 'Required key "ProductDTO[prep_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'price_cents'), 'Required key "ProductDTO[price_cents]" is missing from JSON.');
        assert(json[r'price_cents'] != null, 'Required key "ProductDTO[price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'shared_key'), 'Required key "ProductDTO[shared_key]" is missing from JSON.');
        assert(json.containsKey(r'sort_order'), 'Required key "ProductDTO[sort_order]" is missing from JSON.');
        assert(json[r'sort_order'] != null, 'Required key "ProductDTO[sort_order]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "ProductDTO[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "ProductDTO[station]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "ProductDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "ProductDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "ProductDTO[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "ProductDTO[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return ProductDTO(
        allergens: json[r'allergens'] is Iterable
            ? (json[r'allergens'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        archivedAt: mapDateTime(json, r'archived_at', r''),
        availableDays: json[r'available_days'] is Iterable
            ? (json[r'available_days'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        availableEndTime: mapValueOfType<String>(json, r'available_end_time')!,
        availableFrom: mapValueOfType<String>(json, r'available_from'),
        availableStartTime: mapValueOfType<String>(json, r'available_start_time')!,
        availableUntil: mapValueOfType<String>(json, r'available_until'),
        categoryId: mapValueOfType<String>(json, r'category_id'),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        dailySpecial: mapValueOfType<bool>(json, r'daily_special')!,
        descriptionEn: mapValueOfType<String>(json, r'description_en')!,
        descriptionPt: mapValueOfType<String>(json, r'description_pt')!,
        dietary: json[r'dietary'] is Iterable
            ? (json[r'dietary'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        hasPhoto: mapValueOfType<bool>(json, r'has_photo')!,
        id: mapValueOfType<String>(json, r'id')!,
        inStock: mapValueOfType<bool>(json, r'in_stock')!,
        menuId: mapValueOfType<String>(json, r'menu_id')!,
        modifierGroupIds: json[r'modifier_group_ids'] is Iterable
            ? (json[r'modifier_group_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        modifierGroups: ProductModifierGroupDTO.listFromJson(json[r'modifier_groups']),
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        prepMinutes: mapValueOfType<int>(json, r'prep_minutes')!,
        priceCents: mapValueOfType<int>(json, r'price_cents')!,
        sharedKey: mapValueOfType<String>(json, r'shared_key'),
        sortOrder: mapValueOfType<int>(json, r'sort_order')!,
        station: mapValueOfType<String>(json, r'station')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<ProductDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProductDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProductDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProductDTO> mapFromJson(dynamic json) {
    final map = <String, ProductDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProductDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProductDTO-objects as value to a dart map
  static Map<String, List<ProductDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProductDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProductDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'allergens',
    'archived_at',
    'available_days',
    'available_end_time',
    'available_from',
    'available_start_time',
    'available_until',
    'category_id',
    'created_at',
    'daily_special',
    'description_en',
    'description_pt',
    'dietary',
    'enabled',
    'has_photo',
    'id',
    'in_stock',
    'menu_id',
    'modifier_group_ids',
    'modifier_groups',
    'name_en',
    'name_pt',
    'prep_minutes',
    'price_cents',
    'shared_key',
    'sort_order',
    'station',
    'updated_at',
    'vat_rate_bps',
  };
}

