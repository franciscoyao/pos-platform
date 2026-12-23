//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class CreateServicePauseRequest {
  /// Returns a new [CreateServicePauseRequest] instance.
  CreateServicePauseRequest({
    required this.endsAt,
    this.reasonEn,
    this.reasonPt,
    required this.service,
    this.startsAt,
  });

  String endsAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reasonEn;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reasonPt;

  String service;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? startsAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CreateServicePauseRequest &&
    other.endsAt == endsAt &&
    other.reasonEn == reasonEn &&
    other.reasonPt == reasonPt &&
    other.service == service &&
    other.startsAt == startsAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (endsAt.hashCode) +
    (reasonEn == null ? 0 : reasonEn!.hashCode) +
    (reasonPt == null ? 0 : reasonPt!.hashCode) +
    (service.hashCode) +
    (startsAt == null ? 0 : startsAt!.hashCode);

  @override
  String toString() => 'CreateServicePauseRequest[endsAt=$endsAt, reasonEn=$reasonEn, reasonPt=$reasonPt, service=$service, startsAt=$startsAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ends_at'] = this.endsAt;
    if (this.reasonEn != null) {
      json[r'reason_en'] = this.reasonEn;
    } else {
      json[r'reason_en'] = null;
    }
    if (this.reasonPt != null) {
      json[r'reason_pt'] = this.reasonPt;
    } else {
      json[r'reason_pt'] = null;
    }
      json[r'service'] = this.service;
    if (this.startsAt != null) {
      json[r'starts_at'] = this.startsAt;
    } else {
      json[r'starts_at'] = null;
    }
    return json;
  }

  /// Returns a new [CreateServicePauseRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CreateServicePauseRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'ends_at'), 'Required key "CreateServicePauseRequest[ends_at]" is missing from JSON.');
        assert(json[r'ends_at'] != null, 'Required key "CreateServicePauseRequest[ends_at]" has a null value in JSON.');
        assert(json.containsKey(r'service'), 'Required key "CreateServicePauseRequest[service]" is missing from JSON.');
        assert(json[r'service'] != null, 'Required key "CreateServicePauseRequest[service]" has a null value in JSON.');
        return true;
      }());

      return CreateServicePauseRequest(
        endsAt: mapValueOfType<String>(json, r'ends_at')!,
        reasonEn: mapValueOfType<String>(json, r'reason_en'),
        reasonPt: mapValueOfType<String>(json, r'reason_pt'),
        service: mapValueOfType<String>(json, r'service')!,
        startsAt: mapValueOfType<String>(json, r'starts_at'),
      );
    }
    return null;
  }

  static List<CreateServicePauseRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CreateServicePauseRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CreateServicePauseRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CreateServicePauseRequest> mapFromJson(dynamic json) {
    final map = <String, CreateServicePauseRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CreateServicePauseRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CreateServicePauseRequest-objects as value to a dart map
  static Map<String, List<CreateServicePauseRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CreateServicePauseRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CreateServicePauseRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ends_at',
    'service',
  };
}

