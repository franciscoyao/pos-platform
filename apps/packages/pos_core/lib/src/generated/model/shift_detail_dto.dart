//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class ShiftDetailDTO {
  /// Returns a new [ShiftDetailDTO] instance.
  ShiftDetailDTO({
    this.movements = const [],
    this.payments = const [],
  });

  List<CashMovementDTO>? movements;

  List<PaymentDTO>? payments;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ShiftDetailDTO &&
    _deepEquality.equals(other.movements, movements) &&
    _deepEquality.equals(other.payments, payments);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (movements == null ? 0 : movements!.hashCode) +
    (payments == null ? 0 : payments!.hashCode);

  @override
  String toString() => 'ShiftDetailDTO[movements=$movements, payments=$payments]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.movements != null) {
      json[r'movements'] = this.movements;
    } else {
      json[r'movements'] = null;
    }
    if (this.payments != null) {
      json[r'payments'] = this.payments;
    } else {
      json[r'payments'] = null;
    }
    return json;
  }

  /// Returns a new [ShiftDetailDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ShiftDetailDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'movements'), 'Required key "ShiftDetailDTO[movements]" is missing from JSON.');
        assert(json.containsKey(r'payments'), 'Required key "ShiftDetailDTO[payments]" is missing from JSON.');
        return true;
      }());

      return ShiftDetailDTO(
        movements: CashMovementDTO.listFromJson(json[r'movements']),
        payments: PaymentDTO.listFromJson(json[r'payments']),
      );
    }
    return null;
  }

  static List<ShiftDetailDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ShiftDetailDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ShiftDetailDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ShiftDetailDTO> mapFromJson(dynamic json) {
    final map = <String, ShiftDetailDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ShiftDetailDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ShiftDetailDTO-objects as value to a dart map
  static Map<String, List<ShiftDetailDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ShiftDetailDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ShiftDetailDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'movements',
    'payments',
  };
}

