//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ClaimedPrintJobDTO {
  /// Returns a new [ClaimedPrintJobDTO] instance.
  ClaimedPrintJobDTO({
    required this.paperWidthMm,
    required this.payloadBase64,
    required this.printerConnectionType,
    required this.printerDeviceAddress,
    required this.printerDeviceName,
    required this.printerIp,
    required this.printerName,
    required this.printerPort,
  });

  int paperWidthMm;

  String payloadBase64;

  String printerConnectionType;

  String printerDeviceAddress;

  String printerDeviceName;

  String printerIp;

  String printerName;

  int printerPort;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ClaimedPrintJobDTO &&
    other.paperWidthMm == paperWidthMm &&
    other.payloadBase64 == payloadBase64 &&
    other.printerConnectionType == printerConnectionType &&
    other.printerDeviceAddress == printerDeviceAddress &&
    other.printerDeviceName == printerDeviceName &&
    other.printerIp == printerIp &&
    other.printerName == printerName &&
    other.printerPort == printerPort;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (paperWidthMm.hashCode) +
    (payloadBase64.hashCode) +
    (printerConnectionType.hashCode) +
    (printerDeviceAddress.hashCode) +
    (printerDeviceName.hashCode) +
    (printerIp.hashCode) +
    (printerName.hashCode) +
    (printerPort.hashCode);

  @override
  String toString() => 'ClaimedPrintJobDTO[paperWidthMm=$paperWidthMm, payloadBase64=$payloadBase64, printerConnectionType=$printerConnectionType, printerDeviceAddress=$printerDeviceAddress, printerDeviceName=$printerDeviceName, printerIp=$printerIp, printerName=$printerName, printerPort=$printerPort]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'paper_width_mm'] = this.paperWidthMm;
      json[r'payload_base64'] = this.payloadBase64;
      json[r'printer_connection_type'] = this.printerConnectionType;
      json[r'printer_device_address'] = this.printerDeviceAddress;
      json[r'printer_device_name'] = this.printerDeviceName;
      json[r'printer_ip'] = this.printerIp;
      json[r'printer_name'] = this.printerName;
      json[r'printer_port'] = this.printerPort;
    return json;
  }

  /// Returns a new [ClaimedPrintJobDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ClaimedPrintJobDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'paper_width_mm'), 'Required key "ClaimedPrintJobDTO[paper_width_mm]" is missing from JSON.');
        assert(json[r'paper_width_mm'] != null, 'Required key "ClaimedPrintJobDTO[paper_width_mm]" has a null value in JSON.');
        assert(json.containsKey(r'payload_base64'), 'Required key "ClaimedPrintJobDTO[payload_base64]" is missing from JSON.');
        assert(json[r'payload_base64'] != null, 'Required key "ClaimedPrintJobDTO[payload_base64]" has a null value in JSON.');
        assert(json.containsKey(r'printer_connection_type'), 'Required key "ClaimedPrintJobDTO[printer_connection_type]" is missing from JSON.');
        assert(json[r'printer_connection_type'] != null, 'Required key "ClaimedPrintJobDTO[printer_connection_type]" has a null value in JSON.');
        assert(json.containsKey(r'printer_device_address'), 'Required key "ClaimedPrintJobDTO[printer_device_address]" is missing from JSON.');
        assert(json[r'printer_device_address'] != null, 'Required key "ClaimedPrintJobDTO[printer_device_address]" has a null value in JSON.');
        assert(json.containsKey(r'printer_device_name'), 'Required key "ClaimedPrintJobDTO[printer_device_name]" is missing from JSON.');
        assert(json[r'printer_device_name'] != null, 'Required key "ClaimedPrintJobDTO[printer_device_name]" has a null value in JSON.');
        assert(json.containsKey(r'printer_ip'), 'Required key "ClaimedPrintJobDTO[printer_ip]" is missing from JSON.');
        assert(json[r'printer_ip'] != null, 'Required key "ClaimedPrintJobDTO[printer_ip]" has a null value in JSON.');
        assert(json.containsKey(r'printer_name'), 'Required key "ClaimedPrintJobDTO[printer_name]" is missing from JSON.');
        assert(json[r'printer_name'] != null, 'Required key "ClaimedPrintJobDTO[printer_name]" has a null value in JSON.');
        assert(json.containsKey(r'printer_port'), 'Required key "ClaimedPrintJobDTO[printer_port]" is missing from JSON.');
        assert(json[r'printer_port'] != null, 'Required key "ClaimedPrintJobDTO[printer_port]" has a null value in JSON.');
        return true;
      }());

      return ClaimedPrintJobDTO(
        paperWidthMm: mapValueOfType<int>(json, r'paper_width_mm')!,
        payloadBase64: mapValueOfType<String>(json, r'payload_base64')!,
        printerConnectionType: mapValueOfType<String>(json, r'printer_connection_type')!,
        printerDeviceAddress: mapValueOfType<String>(json, r'printer_device_address')!,
        printerDeviceName: mapValueOfType<String>(json, r'printer_device_name')!,
        printerIp: mapValueOfType<String>(json, r'printer_ip')!,
        printerName: mapValueOfType<String>(json, r'printer_name')!,
        printerPort: mapValueOfType<int>(json, r'printer_port')!,
      );
    }
    return null;
  }

  static List<ClaimedPrintJobDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ClaimedPrintJobDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimedPrintJobDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ClaimedPrintJobDTO> mapFromJson(dynamic json) {
    final map = <String, ClaimedPrintJobDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ClaimedPrintJobDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ClaimedPrintJobDTO-objects as value to a dart map
  static Map<String, List<ClaimedPrintJobDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ClaimedPrintJobDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ClaimedPrintJobDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'paper_width_mm',
    'payload_base64',
    'printer_connection_type',
    'printer_device_address',
    'printer_device_name',
    'printer_ip',
    'printer_name',
    'printer_port',
  };
}

