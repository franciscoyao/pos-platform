//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class TableDTO {
  /// Returns a new [TableDTO] instance.
  TableDTO({
    required this.capacity,
    required this.createdAt,
    required this.disabled,
    required this.height,
    required this.id,
    required this.label,
    required this.positionX,
    required this.positionY,
    required this.qrPayload,
    required this.qrToken,
    required this.restaurantId,
    required this.updatedAt,
    required this.width,
    required this.zoneId,
  });

  int capacity;

  DateTime createdAt;

  bool disabled;

  int height;

  String id;

  String label;

  int positionX;

  int positionY;

  String qrPayload;

  String qrToken;

  String restaurantId;

  DateTime updatedAt;

  int width;

  String zoneId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TableDTO &&
    other.capacity == capacity &&
    other.createdAt == createdAt &&
    other.disabled == disabled &&
    other.height == height &&
    other.id == id &&
    other.label == label &&
    other.positionX == positionX &&
    other.positionY == positionY &&
    other.qrPayload == qrPayload &&
    other.qrToken == qrToken &&
    other.restaurantId == restaurantId &&
    other.updatedAt == updatedAt &&
    other.width == width &&
    other.zoneId == zoneId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (capacity.hashCode) +
    (createdAt.hashCode) +
    (disabled.hashCode) +
    (height.hashCode) +
    (id.hashCode) +
    (label.hashCode) +
    (positionX.hashCode) +
    (positionY.hashCode) +
    (qrPayload.hashCode) +
    (qrToken.hashCode) +
    (restaurantId.hashCode) +
    (updatedAt.hashCode) +
    (width.hashCode) +
    (zoneId.hashCode);

  @override
  String toString() => 'TableDTO[capacity=$capacity, createdAt=$createdAt, disabled=$disabled, height=$height, id=$id, label=$label, positionX=$positionX, positionY=$positionY, qrPayload=$qrPayload, qrToken=$qrToken, restaurantId=$restaurantId, updatedAt=$updatedAt, width=$width, zoneId=$zoneId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'capacity'] = this.capacity;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'disabled'] = this.disabled;
      json[r'height'] = this.height;
      json[r'id'] = this.id;
      json[r'label'] = this.label;
      json[r'position_x'] = this.positionX;
      json[r'position_y'] = this.positionY;
      json[r'qr_payload'] = this.qrPayload;
      json[r'qr_token'] = this.qrToken;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'width'] = this.width;
      json[r'zone_id'] = this.zoneId;
    return json;
  }

  /// Returns a new [TableDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TableDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'capacity'), 'Required key "TableDTO[capacity]" is missing from JSON.');
        assert(json[r'capacity'] != null, 'Required key "TableDTO[capacity]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "TableDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "TableDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'disabled'), 'Required key "TableDTO[disabled]" is missing from JSON.');
        assert(json[r'disabled'] != null, 'Required key "TableDTO[disabled]" has a null value in JSON.');
        assert(json.containsKey(r'height'), 'Required key "TableDTO[height]" is missing from JSON.');
        assert(json[r'height'] != null, 'Required key "TableDTO[height]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "TableDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "TableDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'label'), 'Required key "TableDTO[label]" is missing from JSON.');
        assert(json[r'label'] != null, 'Required key "TableDTO[label]" has a null value in JSON.');
        assert(json.containsKey(r'position_x'), 'Required key "TableDTO[position_x]" is missing from JSON.');
        assert(json[r'position_x'] != null, 'Required key "TableDTO[position_x]" has a null value in JSON.');
        assert(json.containsKey(r'position_y'), 'Required key "TableDTO[position_y]" is missing from JSON.');
        assert(json[r'position_y'] != null, 'Required key "TableDTO[position_y]" has a null value in JSON.');
        assert(json.containsKey(r'qr_payload'), 'Required key "TableDTO[qr_payload]" is missing from JSON.');
        assert(json[r'qr_payload'] != null, 'Required key "TableDTO[qr_payload]" has a null value in JSON.');
        assert(json.containsKey(r'qr_token'), 'Required key "TableDTO[qr_token]" is missing from JSON.');
        assert(json[r'qr_token'] != null, 'Required key "TableDTO[qr_token]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "TableDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "TableDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "TableDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "TableDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'width'), 'Required key "TableDTO[width]" is missing from JSON.');
        assert(json[r'width'] != null, 'Required key "TableDTO[width]" has a null value in JSON.');
        assert(json.containsKey(r'zone_id'), 'Required key "TableDTO[zone_id]" is missing from JSON.');
        assert(json[r'zone_id'] != null, 'Required key "TableDTO[zone_id]" has a null value in JSON.');
        return true;
      }());

      return TableDTO(
        capacity: mapValueOfType<int>(json, r'capacity')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        disabled: mapValueOfType<bool>(json, r'disabled')!,
        height: mapValueOfType<int>(json, r'height')!,
        id: mapValueOfType<String>(json, r'id')!,
        label: mapValueOfType<String>(json, r'label')!,
        positionX: mapValueOfType<int>(json, r'position_x')!,
        positionY: mapValueOfType<int>(json, r'position_y')!,
        qrPayload: mapValueOfType<String>(json, r'qr_payload')!,
        qrToken: mapValueOfType<String>(json, r'qr_token')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        width: mapValueOfType<int>(json, r'width')!,
        zoneId: mapValueOfType<String>(json, r'zone_id')!,
      );
    }
    return null;
  }

  static List<TableDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TableDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TableDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TableDTO> mapFromJson(dynamic json) {
    final map = <String, TableDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TableDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TableDTO-objects as value to a dart map
  static Map<String, List<TableDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TableDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TableDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'capacity',
    'created_at',
    'disabled',
    'height',
    'id',
    'label',
    'position_x',
    'position_y',
    'qr_payload',
    'qr_token',
    'restaurant_id',
    'updated_at',
    'width',
    'zone_id',
  };
}

