//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicQROrderBody {
  /// Returns a new [PublicQROrderBody] instance.
  PublicQROrderBody({
    required this.guestName,
    this.items = const [],
    required this.notes,
    required this.sessionId,
    required this.submissionId,
    required this.tableToken,
  });

  String guestName;

  List<OrderItemInput>? items;

  String notes;

  String sessionId;

  String submissionId;

  String tableToken;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicQROrderBody &&
    other.guestName == guestName &&
    _deepEquality.equals(other.items, items) &&
    other.notes == notes &&
    other.sessionId == sessionId &&
    other.submissionId == submissionId &&
    other.tableToken == tableToken;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (guestName.hashCode) +
    (items == null ? 0 : items!.hashCode) +
    (notes.hashCode) +
    (sessionId.hashCode) +
    (submissionId.hashCode) +
    (tableToken.hashCode);

  @override
  String toString() => 'PublicQROrderBody[guestName=$guestName, items=$items, notes=$notes, sessionId=$sessionId, submissionId=$submissionId, tableToken=$tableToken]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'guest_name'] = this.guestName;
    if (this.items != null) {
      json[r'items'] = this.items;
    } else {
      json[r'items'] = null;
    }
      json[r'notes'] = this.notes;
      json[r'session_id'] = this.sessionId;
      json[r'submission_id'] = this.submissionId;
      json[r'table_token'] = this.tableToken;
    return json;
  }

  /// Returns a new [PublicQROrderBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicQROrderBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'guest_name'), 'Required key "PublicQROrderBody[guest_name]" is missing from JSON.');
        assert(json[r'guest_name'] != null, 'Required key "PublicQROrderBody[guest_name]" has a null value in JSON.');
        assert(json.containsKey(r'items'), 'Required key "PublicQROrderBody[items]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "PublicQROrderBody[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "PublicQROrderBody[notes]" has a null value in JSON.');
        assert(json.containsKey(r'session_id'), 'Required key "PublicQROrderBody[session_id]" is missing from JSON.');
        assert(json[r'session_id'] != null, 'Required key "PublicQROrderBody[session_id]" has a null value in JSON.');
        assert(json.containsKey(r'submission_id'), 'Required key "PublicQROrderBody[submission_id]" is missing from JSON.');
        assert(json[r'submission_id'] != null, 'Required key "PublicQROrderBody[submission_id]" has a null value in JSON.');
        assert(json.containsKey(r'table_token'), 'Required key "PublicQROrderBody[table_token]" is missing from JSON.');
        assert(json[r'table_token'] != null, 'Required key "PublicQROrderBody[table_token]" has a null value in JSON.');
        return true;
      }());

      return PublicQROrderBody(
        guestName: mapValueOfType<String>(json, r'guest_name')!,
        items: OrderItemInput.listFromJson(json[r'items']),
        notes: mapValueOfType<String>(json, r'notes')!,
        sessionId: mapValueOfType<String>(json, r'session_id')!,
        submissionId: mapValueOfType<String>(json, r'submission_id')!,
        tableToken: mapValueOfType<String>(json, r'table_token')!,
      );
    }
    return null;
  }

  static List<PublicQROrderBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicQROrderBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicQROrderBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicQROrderBody> mapFromJson(dynamic json) {
    final map = <String, PublicQROrderBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicQROrderBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicQROrderBody-objects as value to a dart map
  static Map<String, List<PublicQROrderBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicQROrderBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicQROrderBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'guest_name',
    'items',
    'notes',
    'session_id',
    'submission_id',
    'table_token',
  };
}

