//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class UpdateStationSettingRequest {
  /// Returns a new [UpdateStationSettingRequest] instance.
  UpdateStationSettingRequest({
    required this.autoAccept,
    required this.autoPrint,
    required this.autoReceive,
    required this.criticalMinutes,
    required this.notificationSound,
    required this.warningMinutes,
  });

  bool autoAccept;

  bool autoPrint;

  bool autoReceive;

  int criticalMinutes;

  String notificationSound;

  int warningMinutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateStationSettingRequest &&
    other.autoAccept == autoAccept &&
    other.autoPrint == autoPrint &&
    other.autoReceive == autoReceive &&
    other.criticalMinutes == criticalMinutes &&
    other.notificationSound == notificationSound &&
    other.warningMinutes == warningMinutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (autoAccept.hashCode) +
    (autoPrint.hashCode) +
    (autoReceive.hashCode) +
    (criticalMinutes.hashCode) +
    (notificationSound.hashCode) +
    (warningMinutes.hashCode);

  @override
  String toString() => 'UpdateStationSettingRequest[autoAccept=$autoAccept, autoPrint=$autoPrint, autoReceive=$autoReceive, criticalMinutes=$criticalMinutes, notificationSound=$notificationSound, warningMinutes=$warningMinutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'auto_accept'] = this.autoAccept;
      json[r'auto_print'] = this.autoPrint;
      json[r'auto_receive'] = this.autoReceive;
      json[r'critical_minutes'] = this.criticalMinutes;
      json[r'notification_sound'] = this.notificationSound;
      json[r'warning_minutes'] = this.warningMinutes;
    return json;
  }

  /// Returns a new [UpdateStationSettingRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateStationSettingRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'auto_accept'), 'Required key "UpdateStationSettingRequest[auto_accept]" is missing from JSON.');
        assert(json[r'auto_accept'] != null, 'Required key "UpdateStationSettingRequest[auto_accept]" has a null value in JSON.');
        assert(json.containsKey(r'auto_print'), 'Required key "UpdateStationSettingRequest[auto_print]" is missing from JSON.');
        assert(json[r'auto_print'] != null, 'Required key "UpdateStationSettingRequest[auto_print]" has a null value in JSON.');
        assert(json.containsKey(r'auto_receive'), 'Required key "UpdateStationSettingRequest[auto_receive]" is missing from JSON.');
        assert(json[r'auto_receive'] != null, 'Required key "UpdateStationSettingRequest[auto_receive]" has a null value in JSON.');
        assert(json.containsKey(r'critical_minutes'), 'Required key "UpdateStationSettingRequest[critical_minutes]" is missing from JSON.');
        assert(json[r'critical_minutes'] != null, 'Required key "UpdateStationSettingRequest[critical_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'notification_sound'), 'Required key "UpdateStationSettingRequest[notification_sound]" is missing from JSON.');
        assert(json[r'notification_sound'] != null, 'Required key "UpdateStationSettingRequest[notification_sound]" has a null value in JSON.');
        assert(json.containsKey(r'warning_minutes'), 'Required key "UpdateStationSettingRequest[warning_minutes]" is missing from JSON.');
        assert(json[r'warning_minutes'] != null, 'Required key "UpdateStationSettingRequest[warning_minutes]" has a null value in JSON.');
        return true;
      }());

      return UpdateStationSettingRequest(
        autoAccept: mapValueOfType<bool>(json, r'auto_accept')!,
        autoPrint: mapValueOfType<bool>(json, r'auto_print')!,
        autoReceive: mapValueOfType<bool>(json, r'auto_receive')!,
        criticalMinutes: mapValueOfType<int>(json, r'critical_minutes')!,
        notificationSound: mapValueOfType<String>(json, r'notification_sound')!,
        warningMinutes: mapValueOfType<int>(json, r'warning_minutes')!,
      );
    }
    return null;
  }

  static List<UpdateStationSettingRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateStationSettingRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateStationSettingRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateStationSettingRequest> mapFromJson(dynamic json) {
    final map = <String, UpdateStationSettingRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateStationSettingRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateStationSettingRequest-objects as value to a dart map
  static Map<String, List<UpdateStationSettingRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateStationSettingRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateStationSettingRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'auto_accept',
    'auto_print',
    'auto_receive',
    'critical_minutes',
    'notification_sound',
    'warning_minutes',
  };
}

