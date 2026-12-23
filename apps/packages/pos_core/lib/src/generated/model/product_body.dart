//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ProductBody {
  /// Returns a new [ProductBody] instance.
  ProductBody({
    this.allergens = const [],
    this.availableDays = const [],
    this.availableEndTime,
    this.availableFrom,
    this.availableStartTime,
    this.availableUntil,
    required this.categoryId,
    this.dailySpecial,
    required this.descriptionEn,
    required this.descriptionPt,
    this.dietary = const [],
    required this.enabled,
    required this.inStock,
    required this.nameEn,
    required this.namePt,
    this.prepMinutes,
    required this.priceCents,
    required this.station,
    required this.vatRateBps,
  });

  List<String>? allergens;

  List<int>? availableDays;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? availableEndTime;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? availableFrom;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? availableStartTime;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? availableUntil;

  String? categoryId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? dailySpecial;

  String descriptionEn;

  String descriptionPt;

  List<String>? dietary;

  bool? enabled;

  bool? inStock;

  String nameEn;

  String namePt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? prepMinutes;

  int priceCents;

  String station;

  int vatRateBps;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProductBody &&
    _deepEquality.equals(other.allergens, allergens) &&
    _deepEquality.equals(other.availableDays, availableDays) &&
    other.availableEndTime == availableEndTime &&
    other.availableFrom == availableFrom &&
    other.availableStartTime == availableStartTime &&
    other.availableUntil == availableUntil &&
    other.categoryId == categoryId &&
    other.dailySpecial == dailySpecial &&
    other.descriptionEn == descriptionEn &&
    other.descriptionPt == descriptionPt &&
    _deepEquality.equals(other.dietary, dietary) &&
    other.enabled == enabled &&
    other.inStock == inStock &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    other.prepMinutes == prepMinutes &&
    other.priceCents == priceCents &&
    other.station == station &&
    other.vatRateBps == vatRateBps;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allergens == null ? 0 : allergens!.hashCode) +
    (availableDays == null ? 0 : availableDays!.hashCode) +
    (availableEndTime == null ? 0 : availableEndTime!.hashCode) +
    (availableFrom == null ? 0 : availableFrom!.hashCode) +
    (availableStartTime == null ? 0 : availableStartTime!.hashCode) +
    (availableUntil == null ? 0 : availableUntil!.hashCode) +
    (categoryId == null ? 0 : categoryId!.hashCode) +
    (dailySpecial == null ? 0 : dailySpecial!.hashCode) +
    (descriptionEn.hashCode) +
    (descriptionPt.hashCode) +
    (dietary == null ? 0 : dietary!.hashCode) +
    (enabled == null ? 0 : enabled!.hashCode) +
    (inStock == null ? 0 : inStock!.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (prepMinutes == null ? 0 : prepMinutes!.hashCode) +
    (priceCents.hashCode) +
    (station.hashCode) +
    (vatRateBps.hashCode);

  @override
  String toString() => 'ProductBody[allergens=$allergens, availableDays=$availableDays, availableEndTime=$availableEndTime, availableFrom=$availableFrom, availableStartTime=$availableStartTime, availableUntil=$availableUntil, categoryId=$categoryId, dailySpecial=$dailySpecial, descriptionEn=$descriptionEn, descriptionPt=$descriptionPt, dietary=$dietary, enabled=$enabled, inStock=$inStock, nameEn=$nameEn, namePt=$namePt, prepMinutes=$prepMinutes, priceCents=$priceCents, station=$station, vatRateBps=$vatRateBps]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.allergens != null) {
      json[r'allergens'] = this.allergens;
    } else {
      json[r'allergens'] = null;
    }
    if (this.availableDays != null) {
      json[r'available_days'] = this.availableDays;
    } else {
      json[r'available_days'] = null;
    }
    if (this.availableEndTime != null) {
      json[r'available_end_time'] = this.availableEndTime;
    } else {
      json[r'available_end_time'] = null;
    }
    if (this.availableFrom != null) {
      json[r'available_from'] = this.availableFrom;
    } else {
      json[r'available_from'] = null;
    }
    if (this.availableStartTime != null) {
      json[r'available_start_time'] = this.availableStartTime;
    } else {
      json[r'available_start_time'] = null;
    }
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
    if (this.dailySpecial != null) {
      json[r'daily_special'] = this.dailySpecial;
    } else {
      json[r'daily_special'] = null;
    }
      json[r'description_en'] = this.descriptionEn;
      json[r'description_pt'] = this.descriptionPt;
    if (this.dietary != null) {
      json[r'dietary'] = this.dietary;
    } else {
      json[r'dietary'] = null;
    }
    if (this.enabled != null) {
      json[r'enabled'] = this.enabled;
    } else {
      json[r'enabled'] = null;
    }
    if (this.inStock != null) {
      json[r'in_stock'] = this.inStock;
    } else {
      json[r'in_stock'] = null;
    }
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
    if (this.prepMinutes != null) {
      json[r'prep_minutes'] = this.prepMinutes;
    } else {
      json[r'prep_minutes'] = null;
    }
      json[r'price_cents'] = this.priceCents;
      json[r'station'] = this.station;
      json[r'vat_rate_bps'] = this.vatRateBps;
    return json;
  }

  /// Returns a new [ProductBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProductBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'allergens'), 'Required key "ProductBody[allergens]" is missing from JSON.');
        assert(json.containsKey(r'category_id'), 'Required key "ProductBody[category_id]" is missing from JSON.');
        assert(json.containsKey(r'description_en'), 'Required key "ProductBody[description_en]" is missing from JSON.');
        assert(json[r'description_en'] != null, 'Required key "ProductBody[description_en]" has a null value in JSON.');
        assert(json.containsKey(r'description_pt'), 'Required key "ProductBody[description_pt]" is missing from JSON.');
        assert(json[r'description_pt'] != null, 'Required key "ProductBody[description_pt]" has a null value in JSON.');
        assert(json.containsKey(r'dietary'), 'Required key "ProductBody[dietary]" is missing from JSON.');
        assert(json.containsKey(r'enabled'), 'Required key "ProductBody[enabled]" is missing from JSON.');
        assert(json.containsKey(r'in_stock'), 'Required key "ProductBody[in_stock]" is missing from JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "ProductBody[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "ProductBody[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "ProductBody[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "ProductBody[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'price_cents'), 'Required key "ProductBody[price_cents]" is missing from JSON.');
        assert(json[r'price_cents'] != null, 'Required key "ProductBody[price_cents]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "ProductBody[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "ProductBody[station]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate_bps'), 'Required key "ProductBody[vat_rate_bps]" is missing from JSON.');
        assert(json[r'vat_rate_bps'] != null, 'Required key "ProductBody[vat_rate_bps]" has a null value in JSON.');
        return true;
      }());

      return ProductBody(
        allergens: json[r'allergens'] is Iterable
            ? (json[r'allergens'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        availableDays: json[r'available_days'] is Iterable
            ? (json[r'available_days'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        availableEndTime: mapValueOfType<String>(json, r'available_end_time'),
        availableFrom: mapValueOfType<String>(json, r'available_from'),
        availableStartTime: mapValueOfType<String>(json, r'available_start_time'),
        availableUntil: mapValueOfType<String>(json, r'available_until'),
        categoryId: mapValueOfType<String>(json, r'category_id'),
        dailySpecial: mapValueOfType<bool>(json, r'daily_special'),
        descriptionEn: mapValueOfType<String>(json, r'description_en')!,
        descriptionPt: mapValueOfType<String>(json, r'description_pt')!,
        dietary: json[r'dietary'] is Iterable
            ? (json[r'dietary'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        enabled: mapValueOfType<bool>(json, r'enabled'),
        inStock: mapValueOfType<bool>(json, r'in_stock'),
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        prepMinutes: mapValueOfType<int>(json, r'prep_minutes'),
        priceCents: mapValueOfType<int>(json, r'price_cents')!,
        station: mapValueOfType<String>(json, r'station')!,
        vatRateBps: mapValueOfType<int>(json, r'vat_rate_bps')!,
      );
    }
    return null;
  }

  static List<ProductBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProductBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProductBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProductBody> mapFromJson(dynamic json) {
    final map = <String, ProductBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProductBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProductBody-objects as value to a dart map
  static Map<String, List<ProductBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProductBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProductBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'allergens',
    'category_id',
    'description_en',
    'description_pt',
    'dietary',
    'enabled',
    'in_stock',
    'name_en',
    'name_pt',
    'price_cents',
    'station',
    'vat_rate_bps',
  };
}

