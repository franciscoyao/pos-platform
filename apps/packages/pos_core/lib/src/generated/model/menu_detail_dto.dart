//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class MenuDetailDTO {
  /// Returns a new [MenuDetailDTO] instance.
  MenuDetailDTO({
    required this.active,
    this.availableDays = const [],
    required this.availableFrom,
    required this.availableUntil,
    this.categories = const [],
    required this.createdAt,
    required this.id,
    required this.name,
    this.products = const [],
    required this.publishedAt,
    required this.publishedVersion,
    required this.restaurantId,
    required this.status,
    required this.type,
    required this.updatedAt,
  });

  bool active;

  List<int>? availableDays;

  String? availableFrom;

  String? availableUntil;

  List<CategoryDTO>? categories;

  DateTime createdAt;

  String id;

  String name;

  List<ProductDTO>? products;

  DateTime? publishedAt;

  int publishedVersion;

  String restaurantId;

  String status;

  String type;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MenuDetailDTO &&
    other.active == active &&
    _deepEquality.equals(other.availableDays, availableDays) &&
    other.availableFrom == availableFrom &&
    other.availableUntil == availableUntil &&
    _deepEquality.equals(other.categories, categories) &&
    other.createdAt == createdAt &&
    other.id == id &&
    other.name == name &&
    _deepEquality.equals(other.products, products) &&
    other.publishedAt == publishedAt &&
    other.publishedVersion == publishedVersion &&
    other.restaurantId == restaurantId &&
    other.status == status &&
    other.type == type &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (availableDays == null ? 0 : availableDays!.hashCode) +
    (availableFrom == null ? 0 : availableFrom!.hashCode) +
    (availableUntil == null ? 0 : availableUntil!.hashCode) +
    (categories == null ? 0 : categories!.hashCode) +
    (createdAt.hashCode) +
    (id.hashCode) +
    (name.hashCode) +
    (products == null ? 0 : products!.hashCode) +
    (publishedAt == null ? 0 : publishedAt!.hashCode) +
    (publishedVersion.hashCode) +
    (restaurantId.hashCode) +
    (status.hashCode) +
    (type.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'MenuDetailDTO[active=$active, availableDays=$availableDays, availableFrom=$availableFrom, availableUntil=$availableUntil, categories=$categories, createdAt=$createdAt, id=$id, name=$name, products=$products, publishedAt=$publishedAt, publishedVersion=$publishedVersion, restaurantId=$restaurantId, status=$status, type=$type, updatedAt=$updatedAt]';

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
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'name'] = this.name;
    if (this.products != null) {
      json[r'products'] = this.products;
    } else {
      json[r'products'] = null;
    }
    if (this.publishedAt != null) {
      json[r'published_at'] = this.publishedAt!.toUtc().toIso8601String();
    } else {
      json[r'published_at'] = null;
    }
      json[r'published_version'] = this.publishedVersion;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'status'] = this.status;
      json[r'type'] = this.type;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [MenuDetailDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MenuDetailDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "MenuDetailDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "MenuDetailDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'available_days'), 'Required key "MenuDetailDTO[available_days]" is missing from JSON.');
        assert(json.containsKey(r'available_from'), 'Required key "MenuDetailDTO[available_from]" is missing from JSON.');
        assert(json.containsKey(r'available_until'), 'Required key "MenuDetailDTO[available_until]" is missing from JSON.');
        assert(json.containsKey(r'categories'), 'Required key "MenuDetailDTO[categories]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "MenuDetailDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "MenuDetailDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "MenuDetailDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "MenuDetailDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "MenuDetailDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "MenuDetailDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'products'), 'Required key "MenuDetailDTO[products]" is missing from JSON.');
        assert(json.containsKey(r'published_at'), 'Required key "MenuDetailDTO[published_at]" is missing from JSON.');
        assert(json.containsKey(r'published_version'), 'Required key "MenuDetailDTO[published_version]" is missing from JSON.');
        assert(json[r'published_version'] != null, 'Required key "MenuDetailDTO[published_version]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "MenuDetailDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "MenuDetailDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "MenuDetailDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "MenuDetailDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'type'), 'Required key "MenuDetailDTO[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "MenuDetailDTO[type]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "MenuDetailDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "MenuDetailDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return MenuDetailDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        availableDays: json[r'available_days'] is Iterable
            ? (json[r'available_days'] as Iterable).cast<int>().toList(growable: false)
            : const [],
        availableFrom: mapValueOfType<String>(json, r'available_from'),
        availableUntil: mapValueOfType<String>(json, r'available_until'),
        categories: CategoryDTO.listFromJson(json[r'categories']),
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        products: ProductDTO.listFromJson(json[r'products']),
        publishedAt: mapDateTime(json, r'published_at', r''),
        publishedVersion: mapValueOfType<int>(json, r'published_version')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        status: mapValueOfType<String>(json, r'status')!,
        type: mapValueOfType<String>(json, r'type')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<MenuDetailDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MenuDetailDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MenuDetailDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MenuDetailDTO> mapFromJson(dynamic json) {
    final map = <String, MenuDetailDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MenuDetailDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MenuDetailDTO-objects as value to a dart map
  static Map<String, List<MenuDetailDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MenuDetailDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MenuDetailDTO.listFromJson(entry.value, growable: growable,);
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
    'created_at',
    'id',
    'name',
    'products',
    'published_at',
    'published_version',
    'restaurant_id',
    'status',
    'type',
    'updated_at',
  };
}

