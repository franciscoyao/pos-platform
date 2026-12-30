//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class AnalyticsViewQueryResponse {
  /// Returns a new [AnalyticsViewQueryResponse] instance.
  AnalyticsViewQueryResponse({
    required this.executedAt,
    required this.from,
    required this.limit,
    this.restaurantIds = const [],
    required this.rowCount,
    this.rows = const [],
    required this.to,
    required this.view,
  });

  DateTime executedAt;

  String? from;

  int limit;

  List<String>? restaurantIds;

  int rowCount;

  List<Object>? rows;

  String? to;

  String view;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AnalyticsViewQueryResponse &&
    other.executedAt == executedAt &&
    other.from == from &&
    other.limit == limit &&
    _deepEquality.equals(other.restaurantIds, restaurantIds) &&
    other.rowCount == rowCount &&
    _deepEquality.equals(other.rows, rows) &&
    other.to == to &&
    other.view == view;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (executedAt.hashCode) +
    (from == null ? 0 : from!.hashCode) +
    (limit.hashCode) +
    (restaurantIds == null ? 0 : restaurantIds!.hashCode) +
    (rowCount.hashCode) +
    (rows == null ? 0 : rows!.hashCode) +
    (to == null ? 0 : to!.hashCode) +
    (view.hashCode);

  @override
  String toString() => 'AnalyticsViewQueryResponse[executedAt=$executedAt, from=$from, limit=$limit, restaurantIds=$restaurantIds, rowCount=$rowCount, rows=$rows, to=$to, view=$view]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'executed_at'] = this.executedAt.toUtc().toIso8601String();
    if (this.from != null) {
      json[r'from'] = this.from;
    } else {
      json[r'from'] = null;
    }
      json[r'limit'] = this.limit;
    if (this.restaurantIds != null) {
      json[r'restaurant_ids'] = this.restaurantIds;
    } else {
      json[r'restaurant_ids'] = null;
    }
      json[r'row_count'] = this.rowCount;
    if (this.rows != null) {
      json[r'rows'] = this.rows;
    } else {
      json[r'rows'] = null;
    }
    if (this.to != null) {
      json[r'to'] = this.to;
    } else {
      json[r'to'] = null;
    }
      json[r'view'] = this.view;
    return json;
  }

  /// Returns a new [AnalyticsViewQueryResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AnalyticsViewQueryResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'executed_at'), 'Required key "AnalyticsViewQueryResponse[executed_at]" is missing from JSON.');
        assert(json[r'executed_at'] != null, 'Required key "AnalyticsViewQueryResponse[executed_at]" has a null value in JSON.');
        assert(json.containsKey(r'from'), 'Required key "AnalyticsViewQueryResponse[from]" is missing from JSON.');
        assert(json.containsKey(r'limit'), 'Required key "AnalyticsViewQueryResponse[limit]" is missing from JSON.');
        assert(json[r'limit'] != null, 'Required key "AnalyticsViewQueryResponse[limit]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_ids'), 'Required key "AnalyticsViewQueryResponse[restaurant_ids]" is missing from JSON.');
        assert(json.containsKey(r'row_count'), 'Required key "AnalyticsViewQueryResponse[row_count]" is missing from JSON.');
        assert(json[r'row_count'] != null, 'Required key "AnalyticsViewQueryResponse[row_count]" has a null value in JSON.');
        assert(json.containsKey(r'rows'), 'Required key "AnalyticsViewQueryResponse[rows]" is missing from JSON.');
        assert(json.containsKey(r'to'), 'Required key "AnalyticsViewQueryResponse[to]" is missing from JSON.');
        assert(json.containsKey(r'view'), 'Required key "AnalyticsViewQueryResponse[view]" is missing from JSON.');
        assert(json[r'view'] != null, 'Required key "AnalyticsViewQueryResponse[view]" has a null value in JSON.');
        return true;
      }());

      return AnalyticsViewQueryResponse(
        executedAt: mapDateTime(json, r'executed_at', r'')!,
        from: mapValueOfType<String>(json, r'from'),
        limit: mapValueOfType<int>(json, r'limit')!,
        restaurantIds: json[r'restaurant_ids'] is Iterable
            ? (json[r'restaurant_ids'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        rowCount: mapValueOfType<int>(json, r'row_count')!,
        rows: json[r'rows'] is Iterable
            ? (json[r'rows'] as Iterable).cast<Object>().toList(growable: false)
            : const [],
        to: mapValueOfType<String>(json, r'to'),
        view: mapValueOfType<String>(json, r'view')!,
      );
    }
    return null;
  }

  static List<AnalyticsViewQueryResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AnalyticsViewQueryResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AnalyticsViewQueryResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AnalyticsViewQueryResponse> mapFromJson(dynamic json) {
    final map = <String, AnalyticsViewQueryResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AnalyticsViewQueryResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AnalyticsViewQueryResponse-objects as value to a dart map
  static Map<String, List<AnalyticsViewQueryResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AnalyticsViewQueryResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AnalyticsViewQueryResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'executed_at',
    'from',
    'limit',
    'restaurant_ids',
    'row_count',
    'rows',
    'to',
    'view',
  };
}

