//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class UpdatePrinterRequest {
  /// Returns a new [UpdatePrinterRequest] instance.
  UpdatePrinterRequest({
    required this.connectionType,
    required this.deviceAddress,
    required this.deviceName,
    required this.enabled,
    required this.ipAddress,
    required this.name,
    required this.paperWidthMm,
    required this.port,
    required this.station,
  });

  String connectionType;

  String deviceAddress;

  String deviceName;

  bool? enabled;

  String ipAddress;

  String name;

  int paperWidthMm;

  int port;

  String station;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdatePrinterRequest &&
    other.connectionType == connectionType &&
    other.deviceAddress == deviceAddress &&
    other.deviceName == deviceName &&
    other.enabled == enabled &&
    other.ipAddress == ipAddress &&
    other.name == name &&
    other.paperWidthMm == paperWidthMm &&
    other.port == port &&
    other.station == station;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (connectionType.hashCode) +
    (deviceAddress.hashCode) +
    (deviceName.hashCode) +
    (enabled == null ? 0 : enabled!.hashCode) +
    (ipAddress.hashCode) +
    (name.hashCode) +
    (paperWidthMm.hashCode) +
    (port.hashCode) +
    (station.hashCode);

  @override
  String toString() => 'UpdatePrinterRequest[connectionType=$connectionType, deviceAddress=$deviceAddress, deviceName=$deviceName, enabled=$enabled, ipAddress=$ipAddress, name=$name, paperWidthMm=$paperWidthMm, port=$port, station=$station]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'connection_type'] = this.connectionType;
      json[r'device_address'] = this.deviceAddress;
      json[r'device_name'] = this.deviceName;
    if (this.enabled != null) {
      json[r'enabled'] = this.enabled;
    } else {
      json[r'enabled'] = null;
    }
      json[r'ip_address'] = this.ipAddress;
      json[r'name'] = this.name;
      json[r'paper_width_mm'] = this.paperWidthMm;
      json[r'port'] = this.port;
      json[r'station'] = this.station;
    return json;
  }

  /// Returns a new [UpdatePrinterRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdatePrinterRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'connection_type'), 'Required key "UpdatePrinterRequest[connection_type]" is missing from JSON.');
        assert(json[r'connection_type'] != null, 'Required key "UpdatePrinterRequest[connection_type]" has a null value in JSON.');
        assert(json.containsKey(r'device_address'), 'Required key "UpdatePrinterRequest[device_address]" is missing from JSON.');
        assert(json[r'device_address'] != null, 'Required key "UpdatePrinterRequest[device_address]" has a null value in JSON.');
        assert(json.containsKey(r'device_name'), 'Required key "UpdatePrinterRequest[device_name]" is missing from JSON.');
        assert(json[r'device_name'] != null, 'Required key "UpdatePrinterRequest[device_name]" has a null value in JSON.');
        assert(json.containsKey(r'enabled'), 'Required key "UpdatePrinterRequest[enabled]" is missing from JSON.');
        assert(json.containsKey(r'ip_address'), 'Required key "UpdatePrinterRequest[ip_address]" is missing from JSON.');
        assert(json[r'ip_address'] != null, 'Required key "UpdatePrinterRequest[ip_address]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "UpdatePrinterRequest[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "UpdatePrinterRequest[name]" has a null value in JSON.');
        assert(json.containsKey(r'paper_width_mm'), 'Required key "UpdatePrinterRequest[paper_width_mm]" is missing from JSON.');
        assert(json[r'paper_width_mm'] != null, 'Required key "UpdatePrinterRequest[paper_width_mm]" has a null value in JSON.');
        assert(json.containsKey(r'port'), 'Required key "UpdatePrinterRequest[port]" is missing from JSON.');
        assert(json[r'port'] != null, 'Required key "UpdatePrinterRequest[port]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "UpdatePrinterRequest[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "UpdatePrinterRequest[station]" has a null value in JSON.');
        return true;
      }());

      return UpdatePrinterRequest(
        connectionType: mapValueOfType<String>(json, r'connection_type')!,
        deviceAddress: mapValueOfType<String>(json, r'device_address')!,
        deviceName: mapValueOfType<String>(json, r'device_name')!,
        enabled: mapValueOfType<bool>(json, r'enabled'),
        ipAddress: mapValueOfType<String>(json, r'ip_address')!,
        name: mapValueOfType<String>(json, r'name')!,
        paperWidthMm: mapValueOfType<int>(json, r'paper_width_mm')!,
        port: mapValueOfType<int>(json, r'port')!,
        station: mapValueOfType<String>(json, r'station')!,
      );
    }
    return null;
  }

  static List<UpdatePrinterRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdatePrinterRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdatePrinterRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdatePrinterRequest> mapFromJson(dynamic json) {
    final map = <String, UpdatePrinterRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdatePrinterRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdatePrinterRequest-objects as value to a dart map
  static Map<String, List<UpdatePrinterRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdatePrinterRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdatePrinterRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'connection_type',
    'device_address',
    'device_name',
    'enabled',
    'ip_address',
    'name',
    'paper_width_mm',
    'port',
    'station',
  };
}

