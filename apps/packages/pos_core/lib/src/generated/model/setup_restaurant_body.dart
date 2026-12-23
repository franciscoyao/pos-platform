//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class SetupRestaurantBody {
  /// Returns a new [SetupRestaurantBody] instance.
  SetupRestaurantBody({
    required this.address,
    required this.currency,
    required this.email,
    required this.name,
    this.openingHours = const [],
    required this.phone,
    required this.qrOrderingEnabled,
    required this.reservationsEnabled,
    required this.takeawayEnabled,
    required this.timezone,
  });

  String address;

  String currency;

  String email;

  String name;

  List<SetupOpeningHour>? openingHours;

  String phone;

  bool qrOrderingEnabled;

  bool reservationsEnabled;

  bool takeawayEnabled;

  String timezone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetupRestaurantBody &&
    other.address == address &&
    other.currency == currency &&
    other.email == email &&
    other.name == name &&
    _deepEquality.equals(other.openingHours, openingHours) &&
    other.phone == phone &&
    other.qrOrderingEnabled == qrOrderingEnabled &&
    other.reservationsEnabled == reservationsEnabled &&
    other.takeawayEnabled == takeawayEnabled &&
    other.timezone == timezone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (address.hashCode) +
    (currency.hashCode) +
    (email.hashCode) +
    (name.hashCode) +
    (openingHours == null ? 0 : openingHours!.hashCode) +
    (phone.hashCode) +
    (qrOrderingEnabled.hashCode) +
    (reservationsEnabled.hashCode) +
    (takeawayEnabled.hashCode) +
    (timezone.hashCode);

  @override
  String toString() => 'SetupRestaurantBody[address=$address, currency=$currency, email=$email, name=$name, openingHours=$openingHours, phone=$phone, qrOrderingEnabled=$qrOrderingEnabled, reservationsEnabled=$reservationsEnabled, takeawayEnabled=$takeawayEnabled, timezone=$timezone]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'address'] = this.address;
      json[r'currency'] = this.currency;
      json[r'email'] = this.email;
      json[r'name'] = this.name;
    if (this.openingHours != null) {
      json[r'opening_hours'] = this.openingHours;
    } else {
      json[r'opening_hours'] = null;
    }
      json[r'phone'] = this.phone;
      json[r'qr_ordering_enabled'] = this.qrOrderingEnabled;
      json[r'reservations_enabled'] = this.reservationsEnabled;
      json[r'takeaway_enabled'] = this.takeawayEnabled;
      json[r'timezone'] = this.timezone;
    return json;
  }

  /// Returns a new [SetupRestaurantBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetupRestaurantBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'address'), 'Required key "SetupRestaurantBody[address]" is missing from JSON.');
        assert(json[r'address'] != null, 'Required key "SetupRestaurantBody[address]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "SetupRestaurantBody[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "SetupRestaurantBody[currency]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "SetupRestaurantBody[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "SetupRestaurantBody[email]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "SetupRestaurantBody[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "SetupRestaurantBody[name]" has a null value in JSON.');
        assert(json.containsKey(r'opening_hours'), 'Required key "SetupRestaurantBody[opening_hours]" is missing from JSON.');
        assert(json.containsKey(r'phone'), 'Required key "SetupRestaurantBody[phone]" is missing from JSON.');
        assert(json[r'phone'] != null, 'Required key "SetupRestaurantBody[phone]" has a null value in JSON.');
        assert(json.containsKey(r'qr_ordering_enabled'), 'Required key "SetupRestaurantBody[qr_ordering_enabled]" is missing from JSON.');
        assert(json[r'qr_ordering_enabled'] != null, 'Required key "SetupRestaurantBody[qr_ordering_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'reservations_enabled'), 'Required key "SetupRestaurantBody[reservations_enabled]" is missing from JSON.');
        assert(json[r'reservations_enabled'] != null, 'Required key "SetupRestaurantBody[reservations_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'takeaway_enabled'), 'Required key "SetupRestaurantBody[takeaway_enabled]" is missing from JSON.');
        assert(json[r'takeaway_enabled'] != null, 'Required key "SetupRestaurantBody[takeaway_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "SetupRestaurantBody[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "SetupRestaurantBody[timezone]" has a null value in JSON.');
        return true;
      }());

      return SetupRestaurantBody(
        address: mapValueOfType<String>(json, r'address')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        email: mapValueOfType<String>(json, r'email')!,
        name: mapValueOfType<String>(json, r'name')!,
        openingHours: SetupOpeningHour.listFromJson(json[r'opening_hours']),
        phone: mapValueOfType<String>(json, r'phone')!,
        qrOrderingEnabled: mapValueOfType<bool>(json, r'qr_ordering_enabled')!,
        reservationsEnabled: mapValueOfType<bool>(json, r'reservations_enabled')!,
        takeawayEnabled: mapValueOfType<bool>(json, r'takeaway_enabled')!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
      );
    }
    return null;
  }

  static List<SetupRestaurantBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetupRestaurantBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetupRestaurantBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetupRestaurantBody> mapFromJson(dynamic json) {
    final map = <String, SetupRestaurantBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetupRestaurantBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetupRestaurantBody-objects as value to a dart map
  static Map<String, List<SetupRestaurantBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetupRestaurantBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetupRestaurantBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'address',
    'currency',
    'email',
    'name',
    'opening_hours',
    'phone',
    'qr_ordering_enabled',
    'reservations_enabled',
    'takeaway_enabled',
    'timezone',
  };
}

