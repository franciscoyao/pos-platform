//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PrintJobDTO {
  /// Returns a new [PrintJobDTO] instance.
  PrintJobDTO({
    required this.attempts,
    required this.contentText,
    required this.createdAt,
    required this.createdBy,
    required this.id,
    required this.jobType,
    required this.lastError,
    required this.leaseExpiresAt,
    required this.printedAt,
    required this.printerId,
    required this.referenceId,
    required this.referenceLabel,
    required this.restaurantId,
    required this.station,
    required this.status,
    required this.updatedAt,
  });

  int attempts;

  String contentText;

  DateTime createdAt;

  String? createdBy;

  String id;

  String jobType;

  String lastError;

  DateTime? leaseExpiresAt;

  DateTime? printedAt;

  String? printerId;

  String? referenceId;

  String referenceLabel;

  String restaurantId;

  String station;

  String status;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PrintJobDTO &&
    other.attempts == attempts &&
    other.contentText == contentText &&
    other.createdAt == createdAt &&
    other.createdBy == createdBy &&
    other.id == id &&
    other.jobType == jobType &&
    other.lastError == lastError &&
    other.leaseExpiresAt == leaseExpiresAt &&
    other.printedAt == printedAt &&
    other.printerId == printerId &&
    other.referenceId == referenceId &&
    other.referenceLabel == referenceLabel &&
    other.restaurantId == restaurantId &&
    other.station == station &&
    other.status == status &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (attempts.hashCode) +
    (contentText.hashCode) +
    (createdAt.hashCode) +
    (createdBy == null ? 0 : createdBy!.hashCode) +
    (id.hashCode) +
    (jobType.hashCode) +
    (lastError.hashCode) +
    (leaseExpiresAt == null ? 0 : leaseExpiresAt!.hashCode) +
    (printedAt == null ? 0 : printedAt!.hashCode) +
    (printerId == null ? 0 : printerId!.hashCode) +
    (referenceId == null ? 0 : referenceId!.hashCode) +
    (referenceLabel.hashCode) +
    (restaurantId.hashCode) +
    (station.hashCode) +
    (status.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'PrintJobDTO[attempts=$attempts, contentText=$contentText, createdAt=$createdAt, createdBy=$createdBy, id=$id, jobType=$jobType, lastError=$lastError, leaseExpiresAt=$leaseExpiresAt, printedAt=$printedAt, printerId=$printerId, referenceId=$referenceId, referenceLabel=$referenceLabel, restaurantId=$restaurantId, station=$station, status=$status, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'attempts'] = this.attempts;
      json[r'content_text'] = this.contentText;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.createdBy != null) {
      json[r'created_by'] = this.createdBy;
    } else {
      json[r'created_by'] = null;
    }
      json[r'id'] = this.id;
      json[r'job_type'] = this.jobType;
      json[r'last_error'] = this.lastError;
    if (this.leaseExpiresAt != null) {
      json[r'lease_expires_at'] = this.leaseExpiresAt!.toUtc().toIso8601String();
    } else {
      json[r'lease_expires_at'] = null;
    }
    if (this.printedAt != null) {
      json[r'printed_at'] = this.printedAt!.toUtc().toIso8601String();
    } else {
      json[r'printed_at'] = null;
    }
    if (this.printerId != null) {
      json[r'printer_id'] = this.printerId;
    } else {
      json[r'printer_id'] = null;
    }
    if (this.referenceId != null) {
      json[r'reference_id'] = this.referenceId;
    } else {
      json[r'reference_id'] = null;
    }
      json[r'reference_label'] = this.referenceLabel;
      json[r'restaurant_id'] = this.restaurantId;
      json[r'station'] = this.station;
      json[r'status'] = this.status;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [PrintJobDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PrintJobDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'attempts'), 'Required key "PrintJobDTO[attempts]" is missing from JSON.');
        assert(json[r'attempts'] != null, 'Required key "PrintJobDTO[attempts]" has a null value in JSON.');
        assert(json.containsKey(r'content_text'), 'Required key "PrintJobDTO[content_text]" is missing from JSON.');
        assert(json[r'content_text'] != null, 'Required key "PrintJobDTO[content_text]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "PrintJobDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "PrintJobDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'created_by'), 'Required key "PrintJobDTO[created_by]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "PrintJobDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PrintJobDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'job_type'), 'Required key "PrintJobDTO[job_type]" is missing from JSON.');
        assert(json[r'job_type'] != null, 'Required key "PrintJobDTO[job_type]" has a null value in JSON.');
        assert(json.containsKey(r'last_error'), 'Required key "PrintJobDTO[last_error]" is missing from JSON.');
        assert(json[r'last_error'] != null, 'Required key "PrintJobDTO[last_error]" has a null value in JSON.');
        assert(json.containsKey(r'lease_expires_at'), 'Required key "PrintJobDTO[lease_expires_at]" is missing from JSON.');
        assert(json.containsKey(r'printed_at'), 'Required key "PrintJobDTO[printed_at]" is missing from JSON.');
        assert(json.containsKey(r'printer_id'), 'Required key "PrintJobDTO[printer_id]" is missing from JSON.');
        assert(json.containsKey(r'reference_id'), 'Required key "PrintJobDTO[reference_id]" is missing from JSON.');
        assert(json.containsKey(r'reference_label'), 'Required key "PrintJobDTO[reference_label]" is missing from JSON.');
        assert(json[r'reference_label'] != null, 'Required key "PrintJobDTO[reference_label]" has a null value in JSON.');
        assert(json.containsKey(r'restaurant_id'), 'Required key "PrintJobDTO[restaurant_id]" is missing from JSON.');
        assert(json[r'restaurant_id'] != null, 'Required key "PrintJobDTO[restaurant_id]" has a null value in JSON.');
        assert(json.containsKey(r'station'), 'Required key "PrintJobDTO[station]" is missing from JSON.');
        assert(json[r'station'] != null, 'Required key "PrintJobDTO[station]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "PrintJobDTO[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "PrintJobDTO[status]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "PrintJobDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "PrintJobDTO[updated_at]" has a null value in JSON.');
        return true;
      }());

      return PrintJobDTO(
        attempts: mapValueOfType<int>(json, r'attempts')!,
        contentText: mapValueOfType<String>(json, r'content_text')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        createdBy: mapValueOfType<String>(json, r'created_by'),
        id: mapValueOfType<String>(json, r'id')!,
        jobType: mapValueOfType<String>(json, r'job_type')!,
        lastError: mapValueOfType<String>(json, r'last_error')!,
        leaseExpiresAt: mapDateTime(json, r'lease_expires_at', r''),
        printedAt: mapDateTime(json, r'printed_at', r''),
        printerId: mapValueOfType<String>(json, r'printer_id'),
        referenceId: mapValueOfType<String>(json, r'reference_id'),
        referenceLabel: mapValueOfType<String>(json, r'reference_label')!,
        restaurantId: mapValueOfType<String>(json, r'restaurant_id')!,
        station: mapValueOfType<String>(json, r'station')!,
        status: mapValueOfType<String>(json, r'status')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<PrintJobDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PrintJobDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PrintJobDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PrintJobDTO> mapFromJson(dynamic json) {
    final map = <String, PrintJobDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PrintJobDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PrintJobDTO-objects as value to a dart map
  static Map<String, List<PrintJobDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PrintJobDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PrintJobDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'attempts',
    'content_text',
    'created_at',
    'created_by',
    'id',
    'job_type',
    'last_error',
    'lease_expires_at',
    'printed_at',
    'printer_id',
    'reference_id',
    'reference_label',
    'restaurant_id',
    'station',
    'status',
    'updated_at',
  };
}

