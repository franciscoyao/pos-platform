//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PrinterDTO {
  /// Returns a new [PrinterDTO] instance.
  PrinterDTO({
    required this.connectionType,
    required this.createdAt,
    required this.deviceAddress,
    required this.deviceName,
    required this.enabled,
    required this.id,
    required this.ipAddress,
    required this.name,
    required this.paperWidthMm,
    required this.port,
    required this.restaurantId,
    required this.station,
    required this.updatedAt,
  });

  String connectionType;

  DateTime createdAt;

  String deviceAddress;

  String deviceName;

  bool enabled;

  String id;

  String ipAddress;

  String name;

  int paperWidthMm;

  int port;

  String restaurantId;

  String station;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PrinterDTO &&
    other.connectionType == connectionType &&
    other.createdAt == createdAt &&
    other.deviceAddress == deviceAddress &&
    other.deviceName == deviceName &&
    other.enabled == enabled &&
    other.id == id &&
    other.ipAddress == ipAddress &&
    other.name == name &&
    other.paperWidthMm == paperWidthMm &&
    other.port == port &&
    other.restaurantId == restaurantId &&
    other.station == station &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (connectionType.hashCode) +
    (createdAt.hashCode) +
    (deviceAddress.hashCode) +
    (deviceName.hashCode) +
    (enabled.hashCode) +
    (id.hashCode) +
    (ipAddress.hashCode) +
    (name.hashCode) +
    (paperWidthMm.hashCode) +
    (port.hashCode) +
    (restaurantId.hashCode) +
    (station.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'PrinterDTO[connectionType=$connectionType, createdAt=$createdAt, deviceAddress=$deviceAddress, deviceName=$deviceName, enabled=$enabled, id=$id, ipAddress=$ipAddress, name=$name, paperWidthMm=$paperWidthMm, port=$port, restaurantId=$restaurantId, station=$station, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'connection_type'] = this.connectionType;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'device_address'] = this.deviceAddress;
      json[r'device_name'] = this.deviceName;
      json[r'enabled'] = this.enabled;
      json[r'id'] = this.id;
      json[r'ip_address'] = this.ipAddress;
      json[r'name'] = this.name;
      json[r'paper_width_mm'] = this.paperWidthMm;
      json[r'port'] = this.port;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'station'] = this.station;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [PrinterDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PrinterDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'connection_type'), 'Required key "PrinterDTO[connection_type]" is missing from JSON.');
        assert(json[r'connection_type'] != null, 'Required key "PrinterDTO[connection_type]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "PrinterDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "PrinterDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'device_address'), 'Required key "PrinterDTO[device_address]" is missing from JSON.');
        assert(json[r'device_address'] != null, 'Required key "PrinterDTO[device_address]" has a null value in JSON.');
        assert(json.containsKey(r'device_name'), 'Required key "PrinterDTO[device_name]" is missing from JSON.');
        assert(json[r'device_name'] != null, 'Required key "PrinterDTO[device_name]" has a null value in JSON.');
        assert(json.containsKey(r'enabled'), 'Required key "PrinterDTO[enabled]" is missing from JSON.');
        assert(json[r'enabled'] != null, 'Required key "PrinterDTO[enabled]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PrinterDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PrinterDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'ip_address'), 'Required key "PrinterDTO[ip_address]" is missing from JSON.');
        assert(json[r'ip_address'] != null, 'Required key "PrinterDTO[ip_address]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "PrinterDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "PrinterDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'paper_width_mm'), 'Required key "PrinterDTO[paper_width_mm]" is missing from JSON.');
        assert(json[r'paper_width_mm'] != null, 'Required key "PrinterDTO[paper_width_mm]" has a null value in JSON.');
        assert(json.containsKey(r'port'), 'Required key "PrinterDTO[port]" is missing from JSON.');
        assert(json[r'port'] != null, 'Required key "PrinterDTO[port]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "PrinterDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "PrinterDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "PrinterDTO[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "PrinterDTO[station]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "PrinterDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "PrinterDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return PrinterDTO(
        connectionType: mapValueOfType<String>(json, r'connection_type')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        deviceAddress: mapValueOfType<String>(json, r'device_address')!,
        deviceName: mapValueOfType<String>(json, r'device_name')!,
        enabled: mapValueOfType<bool>(json, r'enabled')!,
        id: mapValueOfType<String>(json, r'id')!,
        ipAddress: mapValueOfType<String>(json, r'ip_address')!,
        name: mapValueOfType<String>(json, r'name')!,
        paperWidthMm: mapValueOfType<int>(json, r'paper_width_mm')!,
        port: mapValueOfType<int>(json, r'port')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        station: mapValueOfType<String>(json, r'station')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<PrinterDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PrinterDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PrinterDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PrinterDTO> mapFromJson(dynamic json) {
    final map = <String, PrinterDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PrinterDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PrinterDTO-objects as value to a dart map
  static Map<String, List<PrinterDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PrinterDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PrinterDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'connection_type',
    'created_at',
    'device_address',
    'device_name',
    'enabled',
    'id',
    'ip_address',
    'name',
    'paper_width_mm',
    'port',
    'restaurant_id',
    'station',
    'updated_at',
  };
}

