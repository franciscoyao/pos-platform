//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicMenuDTO {
  /// Returns a new [PublicMenuDTO] instance.
  PublicMenuDTO({
    required this.active,
    this.availableDays = const [],
    required this.availableFrom,
    required this.availableUntil,
    this.categories = const [],
    required this.generatedAt,
    required this.menuAvailable,
    required this.name,
    this.products = const [],
    required this.restaurantId,
    required this.status,
    required this.type,
  });

  bool active;

  List<int>? availableDays;

  String? availableFrom;

  String? availableUntil;

  List<CategoryDTO>? categories;

  DateTime generatedAt;

  bool menuAvailable;

  String name;

  List<PublicProductDTO>? products;

  String restaurantId;

  String status;

  String type;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicMenuDTO &&
    other.active == active &&
    _deepEquality.equals(other.availableDays, availableDays) &&
    other.availableFrom == availableFrom &&
    other.availableUntil == availableUntil &&
    _deepEquality.equals(other.categories, categories) &&
    other.generatedAt == generatedAt &&
    other.menuAvailable == menuAvailable &&
    other.name == name &&
    _deepEquality.equals(other.products, products) &&
    other.restaurantId == restaurantId &&
    other.status == status &&
    other.type == type;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (availableDays == null ? 0 : availableDays!.hashCode) +
    (availableFrom == null ? 0 : availableFrom!.hashCode) +
    (availableUntil == null ? 0 : availableUntil!.hashCode) +
    (categories == null ? 0 : categories!.hashCode) +
    (generatedAt.hashCode) +
    (menuAvailable.hashCode) +
    (name.hashCode) +
    (products == null ? 0 : products!.hashCode) +
    (restaurantId.hashCode) +
    (status.hashCode) +
    (type.hashCode);

  @override
  String toString() => 'PublicMenuDTO[active=$active, availableDays=$availableDays, availableFrom=$availableFrom, availableUntil=$availableUntil, categories=$categories, generatedAt=$generatedAt, menuAvailable=$menuAvailable, name=$name, products=$products, restaurantId=$restaurantId, status=$status, type=$type]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
    if (this.availableDays != null) {
      json[r'available_days'] = this.availableDays;
    } else {
      json[r'available_days'] = null;
    }
    if (this.availableFrom != null) {
      json[r'available_from'] = this.availableFrom;
    } else {
      json[r'available_from'] = null;
    }
    if (this.availableUntil != null) {
      json[r'available_until'] = this.availableUntil;
    } else {
      json[r'available_until'] = null;
    }
    if (this.categories != null) {
      json[r'categories'] = this.categories;
    } else {
      json[r'categories'] = null;
    }
      json[r'generated_at'] = this.generatedAt.toUtc().toIso8601String();
      json[r'menu_available'] = this.menuAvailable;
      json[r'name'] = this.name;
    if (this.products != null) {
      json[r'products'] = this.products;
    } else {
      json[r'products'] = null;
    }
      json[r'restaurant_id'] = this.restaurantId;
      json[r'status'] = this.status;
      json[r'type'] = this.type;
    return json;
  }

  /// Returns a new [PublicMenuDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicMenuDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "PublicMenuDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "PublicMenuDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'available_days'), 'Required key "PublicMenuDTO[available_days]" is missing from JSON.');
        assert(json.containsKey(r'available_from'), 'Required key "PublicMenuDTO[available_from]" is missing from JSON.');
        assert(json.containsKey(r'available_until'), 'Required key "PublicMenuDTO[available_until]" is missing from JSON.');
        assert(json.containsKey(r'categories'), 'Required key "PublicMenuDTO[categories]" is missing from JSON.');
        assert(json.containsKey(r'generated_at'), 'Required key "PublicMenuDTO[generated_at]" is missing from JSON.');
        assert(json[r'generated_at'] != null, 'Required key "PublicMenuDTO[generated_at]" has a null value in JSON.');
        assert(json.containsKey(r'menu_available'), 'Required key "PublicMenuDTO[menu_available]" is missing from JSON.');
        assert(json[r'menu_available'] != null, 'Required key "PublicMenuDTO[menu_available]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "PublicMenuDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "PublicMenuDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'products'), 'Required key "PublicMenuDTO[products]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "PublicMenuDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "PublicMenuDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "PublicMenuDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "PublicMenuDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'type'), 'Required key "PublicMenuDTO[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "PublicMenuDTO[type]" has a null value in JSON.');
        return true;
      }());

      return PublicMenuDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        availableDays: json[r'available_days'] is Iterable
            ? (json[r'available_days'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        availableFrom: mapValueOfType<String>(json, r'available_from'),
        availableUntil: mapValueOfType<String>(json, r'available_until'),
        categories: CategoryDTO.listFromJson(json[r'categories']),
        generatedAt: mapDateTime(json, r'generated_at', r'')!,
        menuAvailable: mapValueOfType<bool>(json, r'menu_available')!,
        name: mapValueOfType<String>(json, r'name')!,
        products: PublicProductDTO.listFromJson(json[r'products']),
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        status: mapValueOfType<String>(json, r'status')!,
        type: mapValueOfType<String>(json, r'type')!,
      );
    }
    return null;
  }

  static List<PublicMenuDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicMenuDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicMenuDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicMenuDTO> mapFromJson(dynamic json) {
    final map = <String, PublicMenuDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicMenuDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicMenuDTO-objects as value to a dart map
  static Map<String, List<PublicMenuDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicMenuDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicMenuDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'available_days',
    'available_from',
    'available_until',
    'categories',
    'generated_at',
    'menu_available',
    'name',
    'products',
    'restaurant_id',
    'status',
    'type',
  };
}

