//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AnalyticsDTO {
  /// Returns a new [AnalyticsDTO] instance.
  AnalyticsDTO({
    this.channels = const [],
    required this.currency,
    required this.from,
    required this.generatedAt,
    this.hourly = const [],
    required this.restaurantCount,
    required this.restaurantId,
    required this.timezone,
    required this.to,
    this.topProducts = const [],
    this.weekday = const [],
  });

  List<AnalyticsChannelDTO>? channels;

  String currency;

  String from;

  DateTime generatedAt;

  List<AnalyticsHourDTO>? hourly;

  int restaurantCount;

  String? restaurantId;

  String timezone;

  String to;

  List<AnalyticsProductDTO>? topProducts;

  List<AnalyticsWeekdayDTO>? weekday;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AnalyticsDTO &&
    _deepEquality.equals(other.channels, channels) &&
    other.currency == currency &&
    other.from == from &&
    other.generatedAt == generatedAt &&
    _deepEquality.equals(other.hourly, hourly) &&
    other.restaurantCount == restaurantCount &&
    other.restaurantId == restaurantId &&
    other.timezone == timezone &&
    other.to == to &&
    _deepEquality.equals(other.topProducts, topProducts) &&
    _deepEquality.equals(other.weekday, weekday);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (channels == null ? 0 : channels!.hashCode) +
    (currency.hashCode) +
    (from.hashCode) +
    (generatedAt.hashCode) +
    (hourly == null ? 0 : hourly!.hashCode) +
    (restaurantCount.hashCode) +
    (restaurantId == null ? 0 : restaurantId!.hashCode) +
    (timezone.hashCode) +
    (to.hashCode) +
    (topProducts == null ? 0 : topProducts!.hashCode) +
    (weekday == null ? 0 : weekday!.hashCode);

  @override
  String toString() => 'AnalyticsDTO[channels=$channels, currency=$currency, from=$from, generatedAt=$generatedAt, hourly=$hourly, restaurantCount=$restaurantCount, restaurantId=$restaurantId, timezone=$timezone, to=$to, topProducts=$topProducts, weekday=$weekday]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.channels != null) {
      json[r'channels'] = this.channels;
    } else {
      json[r'channels'] = null;
    }
      json[r'currency'] = this.currency;
      json[r'from'] = this.from;
      json[r'generated_at'] = this.generatedAt.toUtc().toIso8601String();
    if (this.hourly != null) {
      json[r'hourly'] = this.hourly;
    } else {
      json[r'hourly'] = null;
    }
      json[r'restaurant_count'] = this.restaurantCount;
    if (this.restaurantId != null) {
      json[r'restaurant_id'] = this.restaurantId;
    } else {
      json[r'restaurant_id'] = null;
    }
      json[r'timezone'] = this.timezone;
      json[r'to'] = this.to;
    if (this.topProducts != null) {
      json[r'top_products'] = this.topProducts;
    } else {
      json[r'top_products'] = null;
    }
    if (this.weekday != null) {
      json[r'weekday'] = this.weekday;
    } else {
      json[r'weekday'] = null;
    }
    return json;
  }

  /// Returns a new [AnalyticsDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AnalyticsDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'channels'), 'Required key "AnalyticsDTO[channels]" is missing from JSON.');
        assert(json.containsKey(r'currency'), 'Required key "AnalyticsDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "AnalyticsDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'from'), 'Required key "AnalyticsDTO[from]" is missing from JSON.');
        assert(json[r'from'] != null, 'Required key "AnalyticsDTO[from]" has a null value in JSON.');
        assert(json.containsKey(r'generated_at'), 'Required key "AnalyticsDTO[generated_at]" is missing from JSON.');
        assert(json[r'generated_at'] != null, 'Required key "AnalyticsDTO[generated_at]" has a null value in JSON.');
        assert(json.containsKey(r'hourly'), 'Required key "AnalyticsDTO[hourly]" is missing from JSON.');
        assert(json.containsKey(r'restaurant_count'), 'Required key "AnalyticsDTO[restaurant_count]" is missing from JSON.');
        assert(json[r'restaurant_count'] != null, 'Required key "AnalyticsDTO[restaurant_count]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "AnalyticsDTO[restaurant_id]" is missing from JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "AnalyticsDTO[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "AnalyticsDTO[timezone]" has a null value in JSON.');
        assert(json.containsKey(r'to'), 'Required key "AnalyticsDTO[to]" is missing from JSON.');
        assert(json[r'to'] != null, 'Required key "AnalyticsDTO[to]" has a null value in JSON.');
        assert(json.containsKey(r'top_products'), 'Required key "AnalyticsDTO[top_products]" is missing from JSON.');
        assert(json.containsKey(r'weekday'), 'Required key "AnalyticsDTO[weekday]" is missing from JSON.');
        return true;
      }());

      return AnalyticsDTO(
        channels: AnalyticsChannelDTO.listFromJson(json[r'channels']),
        currency: mapValueOfType<String>(json, r'currency')!,
        from: mapValueOfType<String>(json, r'from')!,
        generatedAt: mapDateTime(json, r'generated_at', r'')!,
        hourly: AnalyticsHourDTO.listFromJson(json[r'hourly']),
        restaurantCount: mapValueOfType<int>(json, r'restaurant_count')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id'),
        timezone: mapValueOfType<String>(json, r'timezone')!,
        to: mapValueOfType<String>(json, r'to')!,
        topProducts: AnalyticsProductDTO.listFromJson(json[r'top_products']),
        weekday: AnalyticsWeekdayDTO.listFromJson(json[r'weekday']),
      );
    }
    return null;
  }

  static List<AnalyticsDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AnalyticsDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AnalyticsDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AnalyticsDTO> mapFromJson(dynamic json) {
    final map = <String, AnalyticsDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AnalyticsDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AnalyticsDTO-objects as value to a dart map
  static Map<String, List<AnalyticsDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AnalyticsDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AnalyticsDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'channels',
    'currency',
    'from',
    'generated_at',
    'hourly',
    'restaurant_count',
    'restaurant_id',
    'timezone',
    'to',
    'top_products',
    'weekday',
  };
}

