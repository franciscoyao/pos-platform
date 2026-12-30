//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CreateCatalogProductRequest {
  /// Returns a new [CreateCatalogProductRequest] instance.
  CreateCatalogProductRequest({
    this.barcode,
    required this.baseUnit,
    this.brand,
    this.category,
    required this.name,
    this.notes,
    this.specification,
    this.storageState,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? barcode;

  String baseUnit;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? brand;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? category;

  String name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? notes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? specification;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? storageState;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateCatalogProductRequest &&
    other.barcode == barcode &&
    other.baseUnit == baseUnit &&
    other.brand == brand &&
    other.category == category &&
    other.name == name &&
    other.notes == notes &&
    other.specification == specification &&
    other.storageState == storageState;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (barcode == null ? 0 : barcode!.hashCode) +
    (baseUnit.hashCode) +
    (brand == null ? 0 : brand!.hashCode) +
    (category == null ? 0 : category!.hashCode) +
    (name.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (specification == null ? 0 : specification!.hashCode) +
    (storageState == null ? 0 : storageState!.hashCode);

  @override
  String toString() => 'CreateCatalogProductRequest[barcode=$barcode, baseUnit=$baseUnit, brand=$brand, category=$category, name=$name, notes=$notes, specification=$specification, storageState=$storageState]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.barcode != null) {
      json[r'barcode'] = this.barcode;
    } else {
      json[r'barcode'] = null;
    }
      json[r'base_unit'] = this.baseUnit;
    if (this.brand != null) {
      json[r'brand'] = this.brand;
    } else {
      json[r'brand'] = null;
    }
    if (this.category != null) {
      json[r'category'] = this.category;
    } else {
      json[r'category'] = null;
    }
      json[r'name'] = this.name;
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
    if (this.specification != null) {
      json[r'specification'] = this.specification;
    } else {
      json[r'specification'] = null;
    }
    if (this.storageState != null) {
      json[r'storage_state'] = this.storageState;
    } else {
      json[r'storage_state'] = null;
    }
    return json;
  }

  /// Returns a new [CreateCatalogProductRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateCatalogProductRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'base_unit'), 'Required key "CreateCatalogProductRequest[base_unit]" is missing from JSON.');
        assert(json[r'base_unit'] != null, 'Required key "CreateCatalogProductRequest[base_unit]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "CreateCatalogProductRequest[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CreateCatalogProductRequest[name]" has a null value in JSON.');
        return true;
      }());

      return CreateCatalogProductRequest(
        barcode: mapValueOfType<String>(json, r'barcode'),
        baseUnit: mapValueOfType<String>(json, r'base_unit')!,
        brand: mapValueOfType<String>(json, r'brand'),
        category: mapValueOfType<String>(json, r'category'),
        name: mapValueOfType<String>(json, r'name')!,
        notes: mapValueOfType<String>(json, r'notes'),
        specification: mapValueOfType<String>(json, r'specification'),
        storageState: mapValueOfType<String>(json, r'storage_state'),
      );
    }
    return null;
  }

  static List<CreateCatalogProductRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateCatalogProductRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateCatalogProductRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateCatalogProductRequest> mapFromJson(dynamic json) {
    final map = <String, CreateCatalogProductRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateCatalogProductRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateCatalogProductRequest-objects as value to a dart map
  static Map<String, List<CreateCatalogProductRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateCatalogProductRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateCatalogProductRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'base_unit',
    'name',
  };
}

