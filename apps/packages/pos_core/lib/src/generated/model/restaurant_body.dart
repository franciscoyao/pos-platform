//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RestaurantBody {
  /// Returns a new [RestaurantBody] instance.
  RestaurantBody({
    this.aboutEn,
    this.aboutPt,
    required this.address,
    required this.currency,
    this.customerOrdersRequireApproval,
    this.descriptionEn,
    this.descriptionPt,
    required this.email,
    this.estimatedPrepMinutes,
    this.hoursNoteEn,
    this.hoursNotePt,
    this.hoursPending,
    this.logoUrl,
    this.mapUrl,
    required this.name,
    this.openingHours = const [],
    required this.phone,
    this.pickupLeadMinutes,
    this.pickupMaxAheadDays,
    this.pickupMaxOrdersPerSlot,
    this.pickupSlotMinutes,
    required this.qrOrderingEnabled,
    this.qrOrdersRequireApproval,
    this.reservationBufferMinutes,
    this.reservationDurationMinutes,
    this.reservationMaxAheadDays,
    this.reservationMaxPartySize,
    this.reservationMinPartySize,
    this.reservationSlotMinutes,
    required this.reservationsEnabled,
    this.reservationsRequireApproval,
    required this.takeawayEnabled,
    required this.timezone,
    this.websitePublished,
    this.websiteUrl,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? aboutEn;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? aboutPt;

  String address;

  String currency;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? customerOrdersRequireApproval;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? descriptionEn;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? descriptionPt;

  String email;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? estimatedPrepMinutes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? hoursNoteEn;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? hoursNotePt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? hoursPending;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? logoUrl;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? mapUrl;

  String name;

  List<SetupOpeningHour>? openingHours;

  String phone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? pickupLeadMinutes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? pickupMaxAheadDays;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? pickupMaxOrdersPerSlot;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? pickupSlotMinutes;

  bool qrOrderingEnabled;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? qrOrdersRequireApproval;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? reservationBufferMinutes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? reservationDurationMinutes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? reservationMaxAheadDays;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? reservationMaxPartySize;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? reservationMinPartySize;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? reservationSlotMinutes;

  bool reservationsEnabled;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? reservationsRequireApproval;

  bool takeawayEnabled;

  String timezone;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? websitePublished;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? websiteUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RestaurantBody &&
    other.aboutEn == aboutEn &&
    other.aboutPt == aboutPt &&
    other.address == address &&
    other.currency == currency &&
    other.customerOrdersRequireApproval == customerOrdersRequireApproval &&
    other.descriptionEn == descriptionEn &&
    other.descriptionPt == descriptionPt &&
    other.email == email &&
    other.estimatedPrepMinutes == estimatedPrepMinutes &&
    other.hoursNoteEn == hoursNoteEn &&
    other.hoursNotePt == hoursNotePt &&
    other.hoursPending == hoursPending &&
    other.logoUrl == logoUrl &&
    other.mapUrl == mapUrl &&
    other.name == name &&
    _deepEquality.equals(other.openingHours, openingHours) &&
    other.phone == phone &&
    other.pickupLeadMinutes == pickupLeadMinutes &&
    other.pickupMaxAheadDays == pickupMaxAheadDays &&
    other.pickupMaxOrdersPerSlot == pickupMaxOrdersPerSlot &&
    other.pickupSlotMinutes == pickupSlotMinutes &&
    other.qrOrderingEnabled == qrOrderingEnabled &&
    other.qrOrdersRequireApproval == qrOrdersRequireApproval &&
    other.reservationBufferMinutes == reservationBufferMinutes &&
    other.reservationDurationMinutes == reservationDurationMinutes &&
    other.reservationMaxAheadDays == reservationMaxAheadDays &&
    other.reservationMaxPartySize == reservationMaxPartySize &&
    other.reservationMinPartySize == reservationMinPartySize &&
    other.reservationSlotMinutes == reservationSlotMinutes &&
    other.reservationsEnabled == reservationsEnabled &&
    other.reservationsRequireApproval == reservationsRequireApproval &&
    other.takeawayEnabled == takeawayEnabled &&
    other.timezone == timezone &&
    other.websitePublished == websitePublished &&
    other.websiteUrl == websiteUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (aboutEn == null ? 0 : aboutEn!.hashCode) +
    (aboutPt == null ? 0 : aboutPt!.hashCode) +
    (address.hashCode) +
    (currency.hashCode) +
    (customerOrdersRequireApproval == null ? 0 : customerOrdersRequireApproval!.hashCode) +
    (descriptionEn == null ? 0 : descriptionEn!.hashCode) +
    (descriptionPt == null ? 0 : descriptionPt!.hashCode) +
    (email.hashCode) +
    (estimatedPrepMinutes == null ? 0 : estimatedPrepMinutes!.hashCode) +
    (hoursNoteEn == null ? 0 : hoursNoteEn!.hashCode) +
    (hoursNotePt == null ? 0 : hoursNotePt!.hashCode) +
    (hoursPending == null ? 0 : hoursPending!.hashCode) +
    (logoUrl == null ? 0 : logoUrl!.hashCode) +
    (mapUrl == null ? 0 : mapUrl!.hashCode) +
    (name.hashCode) +
    (openingHours == null ? 0 : openingHours!.hashCode) +
    (phone.hashCode) +
    (pickupLeadMinutes == null ? 0 : pickupLeadMinutes!.hashCode) +
    (pickupMaxAheadDays == null ? 0 : pickupMaxAheadDays!.hashCode) +
    (pickupMaxOrdersPerSlot == null ? 0 : pickupMaxOrdersPerSlot!.hashCode) +
    (pickupSlotMinutes == null ? 0 : pickupSlotMinutes!.hashCode) +
    (qrOrderingEnabled.hashCode) +
    (qrOrdersRequireApproval == null ? 0 : qrOrdersRequireApproval!.hashCode) +
    (reservationBufferMinutes == null ? 0 : reservationBufferMinutes!.hashCode) +
    (reservationDurationMinutes == null ? 0 : reservationDurationMinutes!.hashCode) +
    (reservationMaxAheadDays == null ? 0 : reservationMaxAheadDays!.hashCode) +
    (reservationMaxPartySize == null ? 0 : reservationMaxPartySize!.hashCode) +
    (reservationMinPartySize == null ? 0 : reservationMinPartySize!.hashCode) +
    (reservationSlotMinutes == null ? 0 : reservationSlotMinutes!.hashCode) +
    (reservationsEnabled.hashCode) +
    (reservationsRequireApproval == null ? 0 : reservationsRequireApproval!.hashCode) +
    (takeawayEnabled.hashCode) +
    (timezone.hashCode) +
    (websitePublished == null ? 0 : websitePublished!.hashCode) +
    (websiteUrl == null ? 0 : websiteUrl!.hashCode);

  @override
  String toString() => 'RestaurantBody[aboutEn=$aboutEn, aboutPt=$aboutPt, address=$address, currency=$currency, customerOrdersRequireApproval=$customerOrdersRequireApproval, descriptionEn=$descriptionEn, descriptionPt=$descriptionPt, email=$email, estimatedPrepMinutes=$estimatedPrepMinutes, hoursNoteEn=$hoursNoteEn, hoursNotePt=$hoursNotePt, hoursPending=$hoursPending, logoUrl=$logoUrl, mapUrl=$mapUrl, name=$name, openingHours=$openingHours, phone=$phone, pickupLeadMinutes=$pickupLeadMinutes, pickupMaxAheadDays=$pickupMaxAheadDays, pickupMaxOrdersPerSlot=$pickupMaxOrdersPerSlot, pickupSlotMinutes=$pickupSlotMinutes, qrOrderingEnabled=$qrOrderingEnabled, qrOrdersRequireApproval=$qrOrdersRequireApproval, reservationBufferMinutes=$reservationBufferMinutes, reservationDurationMinutes=$reservationDurationMinutes, reservationMaxAheadDays=$reservationMaxAheadDays, reservationMaxPartySize=$reservationMaxPartySize, reservationMinPartySize=$reservationMinPartySize, reservationSlotMinutes=$reservationSlotMinutes, reservationsEnabled=$reservationsEnabled, reservationsRequireApproval=$reservationsRequireApproval, takeawayEnabled=$takeawayEnabled, timezone=$timezone, websitePublished=$websitePublished, websiteUrl=$websiteUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.aboutEn != null) {
      json[r'about_en'] = this.aboutEn;
    } else {
      json[r'about_en'] = null;
    }
    if (this.aboutPt != null) {
      json[r'about_pt'] = this.aboutPt;
    } else {
      json[r'about_pt'] = null;
    }
      json[r'address'] = this.address;
      json[r'currency'] = this.currency;
    if (this.customerOrdersRequireApproval != null) {
      json[r'customer_orders_require_approval'] = this.customerOrdersRequireApproval;
    } else {
      json[r'customer_orders_require_approval'] = null;
    }
    if (this.descriptionEn != null) {
      json[r'description_en'] = this.descriptionEn;
    } else {
      json[r'description_en'] = null;
    }
    if (this.descriptionPt != null) {
      json[r'description_pt'] = this.descriptionPt;
    } else {
      json[r'description_pt'] = null;
    }
      json[r'email'] = this.email;
    if (this.estimatedPrepMinutes != null) {
      json[r'estimated_prep_minutes'] = this.estimatedPrepMinutes;
    } else {
      json[r'estimated_prep_minutes'] = null;
    }
    if (this.hoursNoteEn != null) {
      json[r'hours_note_en'] = this.hoursNoteEn;
    } else {
      json[r'hours_note_en'] = null;
    }
    if (this.hoursNotePt != null) {
      json[r'hours_note_pt'] = this.hoursNotePt;
    } else {
      json[r'hours_note_pt'] = null;
    }
    if (this.hoursPending != null) {
      json[r'hours_pending'] = this.hoursPending;
    } else {
      json[r'hours_pending'] = null;
    }
    if (this.logoUrl != null) {
      json[r'logo_url'] = this.logoUrl;
    } else {
      json[r'logo_url'] = null;
    }
    if (this.mapUrl != null) {
      json[r'map_url'] = this.mapUrl;
    } else {
      json[r'map_url'] = null;
    }
      json[r'name'] = this.name;
    if (this.openingHours != null) {
      json[r'opening_hours'] = this.openingHours;
    } else {
      json[r'opening_hours'] = null;
    }
      json[r'phone'] = this.phone;
    if (this.pickupLeadMinutes != null) {
      json[r'pickup_lead_minutes'] = this.pickupLeadMinutes;
    } else {
      json[r'pickup_lead_minutes'] = null;
    }
    if (this.pickupMaxAheadDays != null) {
      json[r'pickup_max_ahead_days'] = this.pickupMaxAheadDays;
    } else {
      json[r'pickup_max_ahead_days'] = null;
    }
    if (this.pickupMaxOrdersPerSlot != null) {
      json[r'pickup_max_orders_per_slot'] = this.pickupMaxOrdersPerSlot;
    } else {
      json[r'pickup_max_orders_per_slot'] = null;
    }
    if (this.pickupSlotMinutes != null) {
      json[r'pickup_slot_minutes'] = this.pickupSlotMinutes;
    } else {
      json[r'pickup_slot_minutes'] = null;
    }
      json[r'qr_ordering_enabled'] = this.qrOrderingEnabled;
    if (this.qrOrdersRequireApproval != null) {
      json[r'qr_orders_require_approval'] = this.qrOrdersRequireApproval;
    } else {
      json[r'qr_orders_require_approval'] = null;
    }
    if (this.reservationBufferMinutes != null) {
      json[r'reservation_buffer_minutes'] = this.reservationBufferMinutes;
    } else {
      json[r'reservation_buffer_minutes'] = null;
    }
    if (this.reservationDurationMinutes != null) {
      json[r'reservation_duration_minutes'] = this.reservationDurationMinutes;
    } else {
      json[r'reservation_duration_minutes'] = null;
    }
    if (this.reservationMaxAheadDays != null) {
      json[r'reservation_max_ahead_days'] = this.reservationMaxAheadDays;
    } else {
      json[r'reservation_max_ahead_days'] = null;
    }
    if (this.reservationMaxPartySize != null) {
      json[r'reservation_max_party_size'] = this.reservationMaxPartySize;
    } else {
      json[r'reservation_max_party_size'] = null;
    }
    if (this.reservationMinPartySize != null) {
      json[r'reservation_min_party_size'] = this.reservationMinPartySize;
    } else {
      json[r'reservation_min_party_size'] = null;
    }
    if (this.reservationSlotMinutes != null) {
      json[r'reservation_slot_minutes'] = this.reservationSlotMinutes;
    } else {
      json[r'reservation_slot_minutes'] = null;
    }
      json[r'reservations_enabled'] = this.reservationsEnabled;
    if (this.reservationsRequireApproval != null) {
      json[r'reservations_require_approval'] = this.reservationsRequireApproval;
    } else {
      json[r'reservations_require_approval'] = null;
    }
      json[r'takeaway_enabled'] = this.takeawayEnabled;
      json[r'timezone'] = this.timezone;
    if (this.websitePublished != null) {
      json[r'website_published'] = this.websitePublished;
    } else {
      json[r'website_published'] = null;
    }
    if (this.websiteUrl != null) {
      json[r'website_url'] = this.websiteUrl;
    } else {
      json[r'website_url'] = null;
    }
    return json;
  }

  /// Returns a new [RestaurantBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RestaurantBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'address'), 'Required key "RestaurantBody[address]" is missing from JSON.');
        assert(json[r'address'] != null, 'Required key "RestaurantBody[address]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "RestaurantBody[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "RestaurantBody[currency]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "RestaurantBody[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "RestaurantBody[email]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "RestaurantBody[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "RestaurantBody[name]" has a null value in JSON.');
        assert(json.containsKey(r'phone'), 'Required key "RestaurantBody[phone]" is missing from JSON.');
        assert(json[r'phone'] != null, 'Required key "RestaurantBody[phone]" has a null value in JSON.');
        assert(json.containsKey(r'qr_ordering_enabled'), 'Required key "RestaurantBody[qr_ordering_enabled]" is missing from JSON.');
        assert(json[r'qr_ordering_enabled'] != null, 'Required key "RestaurantBody[qr_ordering_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'reservations_enabled'), 'Required key "RestaurantBody[reservations_enabled]" is missing from JSON.');
        assert(json[r'reservations_enabled'] != null, 'Required key "RestaurantBody[reservations_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'takeaway_enabled'), 'Required key "RestaurantBody[takeaway_enabled]" is missing from JSON.');
        assert(json[r'takeaway_enabled'] != null, 'Required key "RestaurantBody[takeaway_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "RestaurantBody[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "RestaurantBody[timezone]" has a null value in JSON.');
        return true;
      }());

      return RestaurantBody(
        aboutEn: mapValueOfType<String>(json, r'about_en'),
        aboutPt: mapValueOfType<String>(json, r'about_pt'),
        address: mapValueOfType<String>(json, r'address')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        customerOrdersRequireApproval: mapValueOfType<bool>(json, r'customer_orders_require_approval'),
        descriptionEn: mapValueOfType<String>(json, r'description_en'),
        descriptionPt: mapValueOfType<String>(json, r'description_pt'),
        email: mapValueOfType<String>(json, r'email')!,
        estimatedPrepMinutes: mapValueOfType<int>(json, r'estimated_prep_minutes'),
        hoursNoteEn: mapValueOfType<String>(json, r'hours_note_en'),
        hoursNotePt: mapValueOfType<String>(json, r'hours_note_pt'),
        hoursPending: mapValueOfType<bool>(json, r'hours_pending'),
        logoUrl: mapValueOfType<String>(json, r'logo_url'),
        mapUrl: mapValueOfType<String>(json, r'map_url'),
        name: mapValueOfType<String>(json, r'name')!,
        openingHours: SetupOpeningHour.listFromJson(json[r'opening_hours']),
        phone: mapValueOfType<String>(json, r'phone')!,
        pickupLeadMinutes: mapValueOfType<int>(json, r'pickup_lead_minutes'),
        pickupMaxAheadDays: mapValueOfType<int>(json, r'pickup_max_ahead_days'),
        pickupMaxOrdersPerSlot: mapValueOfType<int>(json, r'pickup_max_orders_per_slot'),
        pickupSlotMinutes: mapValueOfType<int>(json, r'pickup_slot_minutes'),
        qrOrderingEnabled: mapValueOfType<bool>(json, r'qr_ordering_enabled')!,
        qrOrdersRequireApproval: mapValueOfType<bool>(json, r'qr_orders_require_approval'),
        reservationBufferMinutes: mapValueOfType<int>(json, r'reservation_buffer_minutes'),
        reservationDurationMinutes: mapValueOfType<int>(json, r'reservation_duration_minutes'),
        reservationMaxAheadDays: mapValueOfType<int>(json, r'reservation_max_ahead_days'),
        reservationMaxPartySize: mapValueOfType<int>(json, r'reservation_max_party_size'),
        reservationMinPartySize: mapValueOfType<int>(json, r'reservation_min_party_size'),
        reservationSlotMinutes: mapValueOfType<int>(json, r'reservation_slot_minutes'),
        reservationsEnabled: mapValueOfType<bool>(json, r'reservations_enabled')!,
        reservationsRequireApproval: mapValueOfType<bool>(json, r'reservations_require_approval'),
        takeawayEnabled: mapValueOfType<bool>(json, r'takeaway_enabled')!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
        websitePublished: mapValueOfType<bool>(json, r'website_published'),
        websiteUrl: mapValueOfType<String>(json, r'website_url'),
      );
    }
    return null;
  }

  static List<RestaurantBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RestaurantBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RestaurantBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RestaurantBody> mapFromJson(dynamic json) {
    final map = <String, RestaurantBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RestaurantBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RestaurantBody-objects as value to a dart map
  static Map<String, List<RestaurantBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RestaurantBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RestaurantBody.listFromJson(entry.value, growable: growable,);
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
    'phone',
    'qr_ordering_enabled',
    'reservations_enabled',
    'takeaway_enabled',
    'timezone',
  };
}

