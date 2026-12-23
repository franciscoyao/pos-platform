//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class WebsitePreviewDTO {
  /// Returns a new [WebsitePreviewDTO] instance.
  WebsitePreviewDTO({
    this.menus = const [],
    required this.restaurant,
  });

  List<PublicMenuDTO>? menus;

  PublicRestaurantDTO restaurant;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WebsitePreviewDTO &&
    _deepEquality.equals(other.menus, menus) &&
    other.restaurant == restaurant;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (menus == null ? 0 : menus!.hashCode) +
    (restaurant.hashCode);

  @override
  String toString() => 'WebsitePreviewDTO[menus=$menus, restaurant=$restaurant]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.menus != null) {
      json[r'menus'] = this.menus;
    } else {
      json[r'menus'] = null;
    }
      json[r'restaurant'] = this.restaurant;
    return json;
  }

  /// Returns a new [WebsitePreviewDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WebsitePreviewDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'menus'), 'Required key "WebsitePreviewDTO[menus]" is missing from JSON.');
        assert(json.containsKey(r'restaurant'), 'Required key "WebsitePreviewDTO[restaurant]" is missing from JSON.');
        assert(json[r'restaurant'] != null, 'Required key "WebsitePreviewDTO[restaurant]" has a null value in JSON.');
        return true;
      }());

      return WebsitePreviewDTO(
        menus: PublicMenuDTO.listFromJson(json[r'menus']),
        restaurant: PublicRestaurantDTO.fromJson(json[r'restaurant'])!,
      );
    }
    return null;
  }

  static List<WebsitePreviewDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WebsitePreviewDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WebsitePreviewDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WebsitePreviewDTO> mapFromJson(dynamic json) {
    final map = <String, WebsitePreviewDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WebsitePreviewDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WebsitePreviewDTO-objects as value to a dart map
  static Map<String, List<WebsitePreviewDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WebsitePreviewDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WebsitePreviewDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'menus',
    'restaurant',
  };
}

