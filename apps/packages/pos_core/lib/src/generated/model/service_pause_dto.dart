//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ServicePauseDTO {
  /// Returns a new [ServicePauseDTO] instance.
  ServicePauseDTO({
    required this.active,
    required this.createdAt,
    required this.endedAt,
    required this.endsAt,
    required this.id,
    required this.reasonEn,
    required this.reasonPt,
    required this.restaurantId,
    required this.service,
    required this.startsAt,
  });

  bool active;

  DateTime createdAt;

  DateTime? endedAt;

  DateTime endsAt;

  String id;

  String reasonEn;

  String reasonPt;

  String restaurantId;

  String service;

  DateTime startsAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ServicePauseDTO &&
    other.active == active &&
    other.createdAt == createdAt &&
    other.endedAt == endedAt &&
    other.endsAt == endsAt &&
    other.id == id &&
    other.reasonEn == reasonEn &&
    other.reasonPt == reasonPt &&
    other.restaurantId == restaurantId &&
    other.service == service &&
    other.startsAt == startsAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (active.hashCode) +
    (createdAt.hashCode) +
    (endedAt == null ? 0 : endedAt!.hashCode) +
    (endsAt.hashCode) +
    (id.hashCode) +
    (reasonEn.hashCode) +
    (reasonPt.hashCode) +
    (restaurantId.hashCode) +
    (service.hashCode) +
    (startsAt.hashCode);

  @override
  String toString() => 'ServicePauseDTO[active=$active, createdAt=$createdAt, endedAt=$endedAt, endsAt=$endsAt, id=$id, reasonEn=$reasonEn, reasonPt=$reasonPt, restaurantId=$restaurantId, service=$service, startsAt=$startsAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'active'] = this.active;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.endedAt != null) {
      json[r'ended_at'] = this.endedAt!.toUtc().toIso8601String();
    } else {
      json[r'ended_at'] = null;
    }
      json[r'ends_at'] = this.endsAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'reason_en'] = this.reasonEn;
      json[r'reason_pt'] = this.reasonPt;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'service'] = this.service;
      json[r'starts_at'] = this.startsAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ServicePauseDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ServicePauseDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'active'), 'Required key "ServicePauseDTO[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "ServicePauseDTO[active]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "ServicePauseDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "ServicePauseDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'ended_at'), 'Required key "ServicePauseDTO[ended_at]" is missing from JSON.');
        assert(json.containsKey(r'ends_at'), 'Required key "ServicePauseDTO[ends_at]" is missing from JSON.');
        assert(json[r'ends_at'] != null, 'Required key "ServicePauseDTO[ends_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ServicePauseDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ServicePauseDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'reason_en'), 'Required key "ServicePauseDTO[reason_en]" is missing from JSON.');
        assert(json[r'reason_en'] != null, 'Required key "ServicePauseDTO[reason_en]" has a null value in JSON.');
        assert(json.containsKey(r'reason_pt'), 'Required key "ServicePauseDTO[reason_pt]" is missing from JSON.');
        assert(json[r'reason_pt'] != null, 'Required key "ServicePauseDTO[reason_pt]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "ServicePauseDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "ServicePauseDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'service'), 'Required key "ServicePauseDTO[service]" is missing from JSON.');
        assert(json[r'service'] != null, 'Required key "ServicePauseDTO[service]" has a null value in JSON.');
        assert(json.containsKey(r'starts_at'), 'Required key "ServicePauseDTO[starts_at]" is missing from JSON.');
        assert(json[r'starts_at'] != null, 'Required key "ServicePauseDTO[starts_at]" has a null value in JSON.');
        return true;
      }());

      return ServicePauseDTO(
        active: mapValueOfType<bool>(json, r'active')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        endedAt: mapDateTime(json, r'ended_at', r''),
        endsAt: mapDateTime(json, r'ends_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        reasonEn: mapValueOfType<String>(json, r'reason_en')!,
        reasonPt: mapValueOfType<String>(json, r'reason_pt')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        service: mapValueOfType<String>(json, r'service')!,
        startsAt: mapDateTime(json, r'starts_at', r'')!,
      );
    }
    return null;
  }

  static List<ServicePauseDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ServicePauseDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ServicePauseDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ServicePauseDTO> mapFromJson(dynamic json) {
    final map = <String, ServicePauseDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ServicePauseDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ServicePauseDTO-objects as value to a dart map
  static Map<String, List<ServicePauseDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ServicePauseDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ServicePauseDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'active',
    'created_at',
    'ended_at',
    'ends_at',
    'id',
    'reason_en',
    'reason_pt',
    'restaurant_id',
    'service',
    'starts_at',
  };
}

