//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ModifierGroupBody {
  /// Returns a new [ModifierGroupBody] instance.
  ModifierGroupBody({
    required this.maxSelections,
    required this.minSelections,
    required this.nameEn,
    required this.namePt,
    this.options = const [],
    required this.required_,
  });

  int maxSelections;

  int minSelections;

  String nameEn;

  String namePt;

  List<Item1>? options;

  bool required_;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ModifierGroupBody &&
    other.maxSelections == maxSelections &&
    other.minSelections == minSelections &&
    other.nameEn == nameEn &&
    other.namePt == namePt &&
    _deepEquality.equals(other.options, options) &&
    other.required_ == required_;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (maxSelections.hashCode) +
    (minSelections.hashCode) +
    (nameEn.hashCode) +
    (namePt.hashCode) +
    (options == null ? 0 : options!.hashCode) +
    (required_.hashCode);

  @override
  String toString() => 'ModifierGroupBody[maxSelections=$maxSelections, minSelections=$minSelections, nameEn=$nameEn, namePt=$namePt, options=$options, required_=$required_]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'max_selections'] = this.maxSelections;
      json[r'min_selections'] = this.minSelections;
      json[r'name_en'] = this.nameEn;
      json[r'name_pt'] = this.namePt;
    if (this.options != null) {
      json[r'options'] = this.options;
    } else {
      json[r'options'] = null;
    }
      json[r'required'] = this.required_;
    return json;
  }

  /// Returns a new [ModifierGroupBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ModifierGroupBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'max_selections'), 'Required key "ModifierGroupBody[max_selections]" is missing from JSON.');
        assert(json[r'max_selections'] != null, 'Required key "ModifierGroupBody[max_selections]" has a null value in JSON.');
        assert(json.containsKey(r'min_selections'), 'Required key "ModifierGroupBody[min_selections]" is missing from JSON.');
        assert(json[r'min_selections'] != null, 'Required key "ModifierGroupBody[min_selections]" has a null value in JSON.');
        assert(json.containsKey(r'name_en'), 'Required key "ModifierGroupBody[name_en]" is missing from JSON.');
        assert(json[r'name_en'] != null, 'Required key "ModifierGroupBody[name_en]" has a null value in JSON.');
        assert(json.containsKey(r'name_pt'), 'Required key "ModifierGroupBody[name_pt]" is missing from JSON.');
        assert(json[r'name_pt'] != null, 'Required key "ModifierGroupBody[name_pt]" has a null value in JSON.');
        assert(json.containsKey(r'options'), 'Required key "ModifierGroupBody[options]" is missing from JSON.');
        assert(json.containsKey(r'required'), 'Required key "ModifierGroupBody[required]" is missing from JSON.');
        assert(json[r'required'] != null, 'Required key "ModifierGroupBody[required]" has a null value in JSON.');
        return true;
      }());

      return ModifierGroupBody(
        maxSelections: mapValueOfType<int>(json, r'max_selections')!,
        minSelections: mapValueOfType<int>(json, r'min_selections')!,
        nameEn: mapValueOfType<String>(json, r'name_en')!,
        namePt: mapValueOfType<String>(json, r'name_pt')!,
        options: Item1.listFromJson(json[r'options']),
        required_: mapValueOfType<bool>(json, r'required')!,
      );
    }
    return null;
  }

  static List<ModifierGroupBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ModifierGroupBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ModifierGroupBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ModifierGroupBody> mapFromJson(dynamic json) {
    final map = <String, ModifierGroupBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ModifierGroupBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ModifierGroupBody-objects as value to a dart map
  static Map<String, List<ModifierGroupBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ModifierGroupBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ModifierGroupBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'max_selections',
    'min_selections',
    'name_en',
    'name_pt',
    'options',
    'required',
  };
}

