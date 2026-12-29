//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ReceiptPayloadDTO {
  /// Returns a new [ReceiptPayloadDTO] instance.
  ReceiptPayloadDTO({
    required this.paperWidthMm,
    required this.payloadBase64,
  });

  int paperWidthMm;

  String payloadBase64;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReceiptPayloadDTO &&
    other.paperWidthMm == paperWidthMm &&
    other.payloadBase64 == payloadBase64;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (paperWidthMm.hashCode) +
    (payloadBase64.hashCode);

  @override
  String toString() => 'ReceiptPayloadDTO[paperWidthMm=$paperWidthMm, payloadBase64=$payloadBase64]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'paper_width_mm'] = this.paperWidthMm;
      json[r'payload_base64'] = this.payloadBase64;
    return json;
  }

  /// Returns a new [ReceiptPayloadDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReceiptPayloadDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'paper_width_mm'), 'Required key "ReceiptPayloadDTO[paper_width_mm]" is missing from JSON.');
        assert(json[r'paper_width_mm'] != null, 'Required key "ReceiptPayloadDTO[paper_width_mm]" has a null value in JSON.');
        assert(json.containsKey(r'payload_base64'), 'Required key "ReceiptPayloadDTO[payload_base64]" is missing from JSON.');
        assert(json[r'payload_base64'] != null, 'Required key "ReceiptPayloadDTO[payload_base64]" has a null value in JSON.');
        return true;
      }());

      return ReceiptPayloadDTO(
        paperWidthMm: mapValueOfType<int>(json, r'paper_width_mm')!,
        payloadBase64: mapValueOfType<String>(json, r'payload_base64')!,
      );
    }
    return null;
  }

  static List<ReceiptPayloadDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReceiptPayloadDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReceiptPayloadDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReceiptPayloadDTO> mapFromJson(dynamic json) {
    final map = <String, ReceiptPayloadDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReceiptPayloadDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReceiptPayloadDTO-objects as value to a dart map
  static Map<String, List<ReceiptPayloadDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReceiptPayloadDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReceiptPayloadDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'paper_width_mm',
    'payload_base64',
  };
}

