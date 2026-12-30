//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CatalogProductDTO {
  /// Returns a new [CatalogProductDTO] instance.
  CatalogProductDTO({
    required this.barcode,
    required this.baseUnit,
    required this.brand,
    required this.category,
    required this.createdAt,
    required this.id,
    required this.name,
    required this.notes,
    required this.organizationId,
    required this.specification,
    required this.storageState,
  });

  String barcode;

  String baseUnit;

  String brand;

  String category;

  DateTime createdAt;

  String id;

  String name;

  String notes;

  String organizationId;

  String specification;

  String storageState;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CatalogProductDTO &&
    other.barcode == barcode &&
    other.baseUnit == baseUnit &&
    other.brand == brand &&
    other.category == category &&
    other.createdAt == createdAt &&
    other.id == id &&
    other.name == name &&
    other.notes == notes &&
    other.organizationId == organizationId &&
    other.specification == specification &&
    other.storageState == storageState;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (barcode.hashCode) +
    (baseUnit.hashCode) +
    (brand.hashCode) +
    (category.hashCode) +
    (createdAt.hashCode) +
    (id.hashCode) +
    (name.hashCode) +
    (notes.hashCode) +
    (organizationId.hashCode) +
    (specification.hashCode) +
    (storageState.hashCode);

  @override
  String toString() => 'CatalogProductDTO[barcode=$barcode, baseUnit=$baseUnit, brand=$brand, category=$category, createdAt=$createdAt, id=$id, name=$name, notes=$notes, organizationId=$organizationId, specification=$specification, storageState=$storageState]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'barcode'] = this.barcode;
      json[r'base_unit'] = this.baseUnit;
      json[r'brand'] = this.brand;
      json[r'category'] = this.category;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'notes'] = this.notes;
      json[r'organization_id'] = this.organizationId;
      json[r'specification'] = this.specification;
      json[r'storage_state'] = this.storageState;
    return json;
  }

  /// Returns a new [CatalogProductDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CatalogProductDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'barcode'), 'Required key "CatalogProductDTO[barcode]" is missing from JSON.');
        assert(json[r'barcode'] != null, 'Required key "CatalogProductDTO[barcode]" has a null value in JSON.');
        assert(json.containsKey(r'base_unit'), 'Required key "CatalogProductDTO[base_unit]" is missing from JSON.');
        assert(json[r'base_unit'] != null, 'Required key "CatalogProductDTO[base_unit]" has a null value in JSON.');
        assert(json.containsKey(r'brand'), 'Required key "CatalogProductDTO[brand]" is missing from JSON.');
        assert(json[r'brand'] != null, 'Required key "CatalogProductDTO[brand]" has a null value in JSON.');
        assert(json.containsKey(r'category'), 'Required key "CatalogProductDTO[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "CatalogProductDTO[category]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "CatalogProductDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "CatalogProductDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "CatalogProductDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "CatalogProductDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "CatalogProductDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CatalogProductDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "CatalogProductDTO[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "CatalogProductDTO[notes]" has a null value in JSON.');
        assert(json.containsKey(r'organization_id'), 'Required key "CatalogProductDTO[organization_id]" is missing from JSON.');
        assert(json[r'organization_id'] != null, 'Required key "CatalogProductDTO[organization_id]" has a null value in JSON.');
        assert(json.containsKey(r'specification'), 'Required key "CatalogProductDTO[specification]" is missing from JSON.');
        assert(json[r'specification'] != null, 'Required key "CatalogProductDTO[specification]" has a null value in JSON.');
        assert(json.containsKey(r'storage_state'), 'Required key "CatalogProductDTO[storage_state]" is missing from JSON.');
        assert(json[r'storage_state'] != null, 'Required key "CatalogProductDTO[storage_state]" has a null value in JSON.');
        return true;
      }());

      return CatalogProductDTO(
        barcode: mapValueOfType<String>(json, r'barcode')!,
        baseUnit: mapValueOfType<String>(json, r'base_unit')!,
        brand: mapValueOfType<String>(json, r'brand')!,
        category: mapValueOfType<String>(json, r'category')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        notes: mapValueOfType<String>(json, r'notes')!,
        organizationId: mapValueOfType<String>(json, r'organization_id')!,
        specification: mapValueOfType<String>(json, r'specification')!,
        storageState: mapValueOfType<String>(json, r'storage_state')!,
      );
    }
    return null;
  }

  static List<CatalogProductDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CatalogProductDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CatalogProductDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CatalogProductDTO> mapFromJson(dynamic json) {
    final map = <String, CatalogProductDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CatalogProductDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CatalogProductDTO-objects as value to a dart map
  static Map<String, List<CatalogProductDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CatalogProductDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CatalogProductDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'barcode',
    'base_unit',
    'brand',
    'category',
    'created_at',
    'id',
    'name',
    'notes',
    'organization_id',
    'specification',
    'storage_state',
  };
}

