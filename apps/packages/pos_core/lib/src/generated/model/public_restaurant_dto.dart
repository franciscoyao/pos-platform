//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class PublicRestaurantDTO {
  /// Returns a new [PublicRestaurantDTO] instance.
  PublicRestaurantDTO({
    required this.aboutEn,
    required this.aboutPt,
    required this.address,
    this.closures = const [],
    required this.coverImageUrl,
    required this.currency,
    required this.customerOrdersRequireApproval,
    this.dateOverrides = const [],
    required this.descriptionEn,
    required this.descriptionPt,
    required this.dineInPaused,
    required this.email,
    required this.estimatedPrepMinutes,
    required this.hasCoverImage,
    required this.hasLogoImage,
    required this.hoursNoteEn,
    required this.hoursNotePt,
    required this.hoursPending,
    required this.id,
    required this.logoImageUrl,
    required this.logoUrl,
    required this.mapUrl,
    required this.name,
    required this.openNow,
    required this.openStatus,
    this.openingHours = const [],
    this.openingPeriods = const [],
    required this.phone,
    required this.pickupLeadMinutes,
    required this.pickupMaxAheadDays,
    required this.pickupMaxOrdersPerSlot,
    required this.pickupSlotMinutes,
    required this.qrOrderingEnabled,
    required this.qrOrdersRequireApproval,
    required this.reservationBufferMinutes,
    required this.reservationDurationMinutes,
    required this.reservationMaxAheadDays,
    required this.reservationMaxPartySize,
    required this.reservationMinPartySize,
    required this.reservationPaused,
    required this.reservationSlotMinutes,
    required this.reservationsEnabled,
    required this.reservationsRequireApproval,
    this.servicePauses = const [],
    required this.takeawayEnabled,
    required this.takeawayOpen,
    required this.takeawayOpenStatus,
    required this.takeawayPaused,
    required this.timezone,
    required this.websiteUrl,
  });

  String aboutEn;

  String aboutPt;

  String address;

  List<ClosureDTO>? closures;

  String coverImageUrl;

  String currency;

  bool customerOrdersRequireApproval;

  List<DateOverrideDTO>? dateOverrides;

  String descriptionEn;

  String descriptionPt;

  bool dineInPaused;

  String email;

  int estimatedPrepMinutes;

  bool hasCoverImage;

  bool hasLogoImage;

  String hoursNoteEn;

  String hoursNotePt;

  bool hoursPending;

  String id;

  String logoImageUrl;

  String logoUrl;

  String mapUrl;

  String name;

  bool openNow;

  String openStatus;

  List<OpeningHourDTO>? openingHours;

  List<OpeningPeriodDTO>? openingPeriods;

  String phone;

  int pickupLeadMinutes;

  int pickupMaxAheadDays;

  int pickupMaxOrdersPerSlot;

  int pickupSlotMinutes;

  bool qrOrderingEnabled;

  bool qrOrdersRequireApproval;

  int reservationBufferMinutes;

  int reservationDurationMinutes;

  int reservationMaxAheadDays;

  int reservationMaxPartySize;

  int reservationMinPartySize;

  bool reservationPaused;

  int reservationSlotMinutes;

  bool reservationsEnabled;

  bool reservationsRequireApproval;

  List<ServicePauseDTO>? servicePauses;

  bool takeawayEnabled;

  bool takeawayOpen;

  String takeawayOpenStatus;

  bool takeawayPaused;

  String timezone;

  String websiteUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PublicRestaurantDTO &&
    other.aboutEn == aboutEn &&
    other.aboutPt == aboutPt &&
    other.address == address &&
    _deepEquality.equals(other.closures, closures) &&
    other.coverImageUrl == coverImageUrl &&
    other.currency == currency &&
    other.customerOrdersRequireApproval == customerOrdersRequireApproval &&
    _deepEquality.equals(other.dateOverrides, dateOverrides) &&
    other.descriptionEn == descriptionEn &&
    other.descriptionPt == descriptionPt &&
    other.dineInPaused == dineInPaused &&
    other.email == email &&
    other.estimatedPrepMinutes == estimatedPrepMinutes &&
    other.hasCoverImage == hasCoverImage &&
    other.hasLogoImage == hasLogoImage &&
    other.hoursNoteEn == hoursNoteEn &&
    other.hoursNotePt == hoursNotePt &&
    other.hoursPending == hoursPending &&
    other.id == id &&
    other.logoImageUrl == logoImageUrl &&
    other.logoUrl == logoUrl &&
    other.mapUrl == mapUrl &&
    other.name == name &&
    other.openNow == openNow &&
    other.openStatus == openStatus &&
    _deepEquality.equals(other.openingHours, openingHours) &&
    _deepEquality.equals(other.openingPeriods, openingPeriods) &&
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
    other.reservationPaused == reservationPaused &&
    other.reservationSlotMinutes == reservationSlotMinutes &&
    other.reservationsEnabled == reservationsEnabled &&
    other.reservationsRequireApproval == reservationsRequireApproval &&
    _deepEquality.equals(other.servicePauses, servicePauses) &&
    other.takeawayEnabled == takeawayEnabled &&
    other.takeawayOpen == takeawayOpen &&
    other.takeawayOpenStatus == takeawayOpenStatus &&
    other.takeawayPaused == takeawayPaused &&
    other.timezone == timezone &&
    other.websiteUrl == websiteUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (aboutEn.hashCode) +
    (aboutPt.hashCode) +
    (address.hashCode) +
    (closures == null ? 0 : closures!.hashCode) +
    (coverImageUrl.hashCode) +
    (currency.hashCode) +
    (customerOrdersRequireApproval.hashCode) +
    (dateOverrides == null ? 0 : dateOverrides!.hashCode) +
    (descriptionEn.hashCode) +
    (descriptionPt.hashCode) +
    (dineInPaused.hashCode) +
    (email.hashCode) +
    (estimatedPrepMinutes.hashCode) +
    (hasCoverImage.hashCode) +
    (hasLogoImage.hashCode) +
    (hoursNoteEn.hashCode) +
    (hoursNotePt.hashCode) +
    (hoursPending.hashCode) +
    (id.hashCode) +
    (logoImageUrl.hashCode) +
    (logoUrl.hashCode) +
    (mapUrl.hashCode) +
    (name.hashCode) +
    (openNow.hashCode) +
    (openStatus.hashCode) +
    (openingHours == null ? 0 : openingHours!.hashCode) +
    (openingPeriods == null ? 0 : openingPeriods!.hashCode) +
    (phone.hashCode) +
    (pickupLeadMinutes.hashCode) +
    (pickupMaxAheadDays.hashCode) +
    (pickupMaxOrdersPerSlot.hashCode) +
    (pickupSlotMinutes.hashCode) +
    (qrOrderingEnabled.hashCode) +
    (qrOrdersRequireApproval.hashCode) +
    (reservationBufferMinutes.hashCode) +
    (reservationDurationMinutes.hashCode) +
    (reservationMaxAheadDays.hashCode) +
    (reservationMaxPartySize.hashCode) +
    (reservationMinPartySize.hashCode) +
    (reservationPaused.hashCode) +
    (reservationSlotMinutes.hashCode) +
    (reservationsEnabled.hashCode) +
    (reservationsRequireApproval.hashCode) +
    (servicePauses == null ? 0 : servicePauses!.hashCode) +
    (takeawayEnabled.hashCode) +
    (takeawayOpen.hashCode) +
    (takeawayOpenStatus.hashCode) +
    (takeawayPaused.hashCode) +
    (timezone.hashCode) +
    (websiteUrl.hashCode);

  @override
  String toString() => 'PublicRestaurantDTO[aboutEn=$aboutEn, aboutPt=$aboutPt, address=$address, closures=$closures, coverImageUrl=$coverImageUrl, currency=$currency, customerOrdersRequireApproval=$customerOrdersRequireApproval, dateOverrides=$dateOverrides, descriptionEn=$descriptionEn, descriptionPt=$descriptionPt, dineInPaused=$dineInPaused, email=$email, estimatedPrepMinutes=$estimatedPrepMinutes, hasCoverImage=$hasCoverImage, hasLogoImage=$hasLogoImage, hoursNoteEn=$hoursNoteEn, hoursNotePt=$hoursNotePt, hoursPending=$hoursPending, id=$id, logoImageUrl=$logoImageUrl, logoUrl=$logoUrl, mapUrl=$mapUrl, name=$name, openNow=$openNow, openStatus=$openStatus, openingHours=$openingHours, openingPeriods=$openingPeriods, phone=$phone, pickupLeadMinutes=$pickupLeadMinutes, pickupMaxAheadDays=$pickupMaxAheadDays, pickupMaxOrdersPerSlot=$pickupMaxOrdersPerSlot, pickupSlotMinutes=$pickupSlotMinutes, qrOrderingEnabled=$qrOrderingEnabled, qrOrdersRequireApproval=$qrOrdersRequireApproval, reservationBufferMinutes=$reservationBufferMinutes, reservationDurationMinutes=$reservationDurationMinutes, reservationMaxAheadDays=$reservationMaxAheadDays, reservationMaxPartySize=$reservationMaxPartySize, reservationMinPartySize=$reservationMinPartySize, reservationPaused=$reservationPaused, reservationSlotMinutes=$reservationSlotMinutes, reservationsEnabled=$reservationsEnabled, reservationsRequireApproval=$reservationsRequireApproval, servicePauses=$servicePauses, takeawayEnabled=$takeawayEnabled, takeawayOpen=$takeawayOpen, takeawayOpenStatus=$takeawayOpenStatus, takeawayPaused=$takeawayPaused, timezone=$timezone, websiteUrl=$websiteUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'about_en'] = this.aboutEn;
      json[r'about_pt'] = this.aboutPt;
      json[r'address'] = this.address;
    if (this.closures != null) {
      json[r'closures'] = this.closures;
    } else {
      json[r'closures'] = null;
    }
      json[r'cover_image_url'] = this.coverImageUrl;
      json[r'currency'] = this.currency;
      json[r'customer_orders_require_approval'] = this.customerOrdersRequireApproval;
    if (this.dateOverrides != null) {
      json[r'date_overrides'] = this.dateOverrides;
    } else {
      json[r'date_overrides'] = null;
    }
      json[r'description_en'] = this.descriptionEn;
      json[r'description_pt'] = this.descriptionPt;
      json[r'dine_in_paused'] = this.dineInPaused;
      json[r'email'] = this.email;
      json[r'estimated_prep_minutes'] = this.estimatedPrepMinutes;
      json[r'has_cover_image'] = this.hasCoverImage;
      json[r'has_logo_image'] = this.hasLogoImage;
      json[r'hours_note_en'] = this.hoursNoteEn;
      json[r'hours_note_pt'] = this.hoursNotePt;
      json[r'hours_pending'] = this.hoursPending;
      json[r'id'] = this.id;
      json[r'logo_image_url'] = this.logoImageUrl;
      json[r'logo_url'] = this.logoUrl;
      json[r'map_url'] = this.mapUrl;
      json[r'name'] = this.name;
      json[r'open_now'] = this.openNow;
      json[r'open_status'] = this.openStatus;
    if (this.openingHours != null) {
      json[r'opening_hours'] = this.openingHours;
    } else {
      json[r'opening_hours'] = null;
    }
    if (this.openingPeriods != null) {
      json[r'opening_periods'] = this.openingPeriods;
    } else {
      json[r'opening_periods'] = null;
    }
      json[r'phone'] = this.phone;
      json[r'pickup_lead_minutes'] = this.pickupLeadMinutes;
      json[r'pickup_max_ahead_days'] = this.pickupMaxAheadDays;
      json[r'pickup_max_orders_per_slot'] = this.pickupMaxOrdersPerSlot;
      json[r'pickup_slot_minutes'] = this.pickupSlotMinutes;
      json[r'qr_ordering_enabled'] = this.qrOrderingEnabled;
      json[r'qr_orders_require_approval'] = this.qrOrdersRequireApproval;
      json[r'reservation_buffer_minutes'] = this.reservationBufferMinutes;
      json[r'reservation_duration_minutes'] = this.reservationDurationMinutes;
      json[r'reservation_max_ahead_days'] = this.reservationMaxAheadDays;
      json[r'reservation_max_party_size'] = this.reservationMaxPartySize;
      json[r'reservation_min_party_size'] = this.reservationMinPartySize;
      json[r'reservation_paused'] = this.reservationPaused;
      json[r'reservation_slot_minutes'] = this.reservationSlotMinutes;
      json[r'reservations_enabled'] = this.reservationsEnabled;
      json[r'reservations_require_approval'] = this.reservationsRequireApproval;
    if (this.servicePauses != null) {
      json[r'service_pauses'] = this.servicePauses;
    } else {
      json[r'service_pauses'] = null;
    }
      json[r'takeaway_enabled'] = this.takeawayEnabled;
      json[r'takeaway_open'] = this.takeawayOpen;
      json[r'takeaway_open_status'] = this.takeawayOpenStatus;
      json[r'takeaway_paused'] = this.takeawayPaused;
      json[r'timezone'] = this.timezone;
      json[r'website_url'] = this.websiteUrl;
    return json;
  }

  /// Returns a new [PublicRestaurantDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PublicRestaurantDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'about_en'), 'Required key "PublicRestaurantDTO[about_en]" is missing from JSON.');
        assert(json[r'about_en'] != null, 'Required key "PublicRestaurantDTO[about_en]" has a null value in JSON.');
        assert(json.containsKey(r'about_pt'), 'Required key "PublicRestaurantDTO[about_pt]" is missing from JSON.');
        assert(json[r'about_pt'] != null, 'Required key "PublicRestaurantDTO[about_pt]" has a null value in JSON.');
        assert(json.containsKey(r'address'), 'Required key "PublicRestaurantDTO[address]" is missing from JSON.');
        assert(json[r'address'] != null, 'Required key "PublicRestaurantDTO[address]" has a null value in JSON.');
        assert(json.containsKey(r'closures'), 'Required key "PublicRestaurantDTO[closures]" is missing from JSON.');
        assert(json.containsKey(r'cover_image_url'), 'Required key "PublicRestaurantDTO[cover_image_url]" is missing from JSON.');
        assert(json[r'cover_image_url'] != null, 'Required key "PublicRestaurantDTO[cover_image_url]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "PublicRestaurantDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "PublicRestaurantDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'customer_orders_require_approval'), 'Required key "PublicRestaurantDTO[customer_orders_require_approval]" is missing from JSON.');
        assert(json[r'customer_orders_require_approval'] != null, 'Required key "PublicRestaurantDTO[customer_orders_require_approval]" has a null value in JSON.');
        assert(json.containsKey(r'date_overrides'), 'Required key "PublicRestaurantDTO[date_overrides]" is missing from JSON.');
        assert(json.containsKey(r'description_en'), 'Required key "PublicRestaurantDTO[description_en]" is missing from JSON.');
        assert(json[r'description_en'] != null, 'Required key "PublicRestaurantDTO[description_en]" has a null value in JSON.');
        assert(json.containsKey(r'description_pt'), 'Required key "PublicRestaurantDTO[description_pt]" is missing from JSON.');
        assert(json[r'description_pt'] != null, 'Required key "PublicRestaurantDTO[description_pt]" has a null value in JSON.');
        assert(json.containsKey(r'dine_in_paused'), 'Required key "PublicRestaurantDTO[dine_in_paused]" is missing from JSON.');
        assert(json[r'dine_in_paused'] != null, 'Required key "PublicRestaurantDTO[dine_in_paused]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "PublicRestaurantDTO[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "PublicRestaurantDTO[email]" has a null value in JSON.');
        assert(json.containsKey(r'estimated_prep_minutes'), 'Required key "PublicRestaurantDTO[estimated_prep_minutes]" is missing from JSON.');
        assert(json[r'estimated_prep_minutes'] != null, 'Required key "PublicRestaurantDTO[estimated_prep_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'has_cover_image'), 'Required key "PublicRestaurantDTO[has_cover_image]" is missing from JSON.');
        assert(json[r'has_cover_image'] != null, 'Required key "PublicRestaurantDTO[has_cover_image]" has a null value in JSON.');
        assert(json.containsKey(r'has_logo_image'), 'Required key "PublicRestaurantDTO[has_logo_image]" is missing from JSON.');
        assert(json[r'has_logo_image'] != null, 'Required key "PublicRestaurantDTO[has_logo_image]" has a null value in JSON.');
        assert(json.containsKey(r'hours_note_en'), 'Required key "PublicRestaurantDTO[hours_note_en]" is missing from JSON.');
        assert(json[r'hours_note_en'] != null, 'Required key "PublicRestaurantDTO[hours_note_en]" has a null value in JSON.');
        assert(json.containsKey(r'hours_note_pt'), 'Required key "PublicRestaurantDTO[hours_note_pt]" is missing from JSON.');
        assert(json[r'hours_note_pt'] != null, 'Required key "PublicRestaurantDTO[hours_note_pt]" has a null value in JSON.');
        assert(json.containsKey(r'hours_pending'), 'Required key "PublicRestaurantDTO[hours_pending]" is missing from JSON.');
        assert(json[r'hours_pending'] != null, 'Required key "PublicRestaurantDTO[hours_pending]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "PublicRestaurantDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "PublicRestaurantDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'logo_image_url'), 'Required key "PublicRestaurantDTO[logo_image_url]" is missing from JSON.');
        assert(json[r'logo_image_url'] != null, 'Required key "PublicRestaurantDTO[logo_image_url]" has a null value in JSON.');
        assert(json.containsKey(r'logo_url'), 'Required key "PublicRestaurantDTO[logo_url]" is missing from JSON.');
        assert(json[r'logo_url'] != null, 'Required key "PublicRestaurantDTO[logo_url]" has a null value in JSON.');
        assert(json.containsKey(r'map_url'), 'Required key "PublicRestaurantDTO[map_url]" is missing from JSON.');
        assert(json[r'map_url'] != null, 'Required key "PublicRestaurantDTO[map_url]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "PublicRestaurantDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "PublicRestaurantDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'open_now'), 'Required key "PublicRestaurantDTO[open_now]" is missing from JSON.');
        assert(json[r'open_now'] != null, 'Required key "PublicRestaurantDTO[open_now]" has a null value in JSON.');
        assert(json.containsKey(r'open_status'), 'Required key "PublicRestaurantDTO[open_status]" is missing from JSON.');
        assert(json[r'open_status'] != null, 'Required key "PublicRestaurantDTO[open_status]" has a null value in JSON.');
        assert(json.containsKey(r'opening_hours'), 'Required key "PublicRestaurantDTO[opening_hours]" is missing from JSON.');
        assert(json.containsKey(r'opening_periods'), 'Required key "PublicRestaurantDTO[opening_periods]" is missing from JSON.');
        assert(json.containsKey(r'phone'), 'Required key "PublicRestaurantDTO[phone]" is missing from JSON.');
        assert(json[r'phone'] != null, 'Required key "PublicRestaurantDTO[phone]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_lead_minutes'), 'Required key "PublicRestaurantDTO[pickup_lead_minutes]" is missing from JSON.');
        assert(json[r'pickup_lead_minutes'] != null, 'Required key "PublicRestaurantDTO[pickup_lead_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_max_ahead_days'), 'Required key "PublicRestaurantDTO[pickup_max_ahead_days]" is missing from JSON.');
        assert(json[r'pickup_max_ahead_days'] != null, 'Required key "PublicRestaurantDTO[pickup_max_ahead_days]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_max_orders_per_slot'), 'Required key "PublicRestaurantDTO[pickup_max_orders_per_slot]" is missing from JSON.');
        assert(json[r'pickup_max_orders_per_slot'] != null, 'Required key "PublicRestaurantDTO[pickup_max_orders_per_slot]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_slot_minutes'), 'Required key "PublicRestaurantDTO[pickup_slot_minutes]" is missing from JSON.');
        assert(json[r'pickup_slot_minutes'] != null, 'Required key "PublicRestaurantDTO[pickup_slot_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'qr_ordering_enabled'), 'Required key "PublicRestaurantDTO[qr_ordering_enabled]" is missing from JSON.');
        assert(json[r'qr_ordering_enabled'] != null, 'Required key "PublicRestaurantDTO[qr_ordering_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'qr_orders_require_approval'), 'Required key "PublicRestaurantDTO[qr_orders_require_approval]" is missing from JSON.');
        assert(json[r'qr_orders_require_approval'] != null, 'Required key "PublicRestaurantDTO[qr_orders_require_approval]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_buffer_minutes'), 'Required key "PublicRestaurantDTO[reservation_buffer_minutes]" is missing from JSON.');
        assert(json[r'reservation_buffer_minutes'] != null, 'Required key "PublicRestaurantDTO[reservation_buffer_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_duration_minutes'), 'Required key "PublicRestaurantDTO[reservation_duration_minutes]" is missing from JSON.');
        assert(json[r'reservation_duration_minutes'] != null, 'Required key "PublicRestaurantDTO[reservation_duration_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_max_ahead_days'), 'Required key "PublicRestaurantDTO[reservation_max_ahead_days]" is missing from JSON.');
        assert(json[r'reservation_max_ahead_days'] != null, 'Required key "PublicRestaurantDTO[reservation_max_ahead_days]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_max_party_size'), 'Required key "PublicRestaurantDTO[reservation_max_party_size]" is missing from JSON.');
        assert(json[r'reservation_max_party_size'] != null, 'Required key "PublicRestaurantDTO[reservation_max_party_size]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_min_party_size'), 'Required key "PublicRestaurantDTO[reservation_min_party_size]" is missing from JSON.');
        assert(json[r'reservation_min_party_size'] != null, 'Required key "PublicRestaurantDTO[reservation_min_party_size]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_paused'), 'Required key "PublicRestaurantDTO[reservation_paused]" is missing from JSON.');
        assert(json[r'reservation_paused'] != null, 'Required key "PublicRestaurantDTO[reservation_paused]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_slot_minutes'), 'Required key "PublicRestaurantDTO[reservation_slot_minutes]" is missing from JSON.');
        assert(json[r'reservation_slot_minutes'] != null, 'Required key "PublicRestaurantDTO[reservation_slot_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'reservations_enabled'), 'Required key "PublicRestaurantDTO[reservations_enabled]" is missing from JSON.');
        assert(json[r'reservations_enabled'] != null, 'Required key "PublicRestaurantDTO[reservations_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'reservations_require_approval'), 'Required key "PublicRestaurantDTO[reservations_require_approval]" is missing from JSON.');
        assert(json[r'reservations_require_approval'] != null, 'Required key "PublicRestaurantDTO[reservations_require_approval]" has a null value in JSON.');
        assert(json.containsKey(r'service_pauses'), 'Required key "PublicRestaurantDTO[service_pauses]" is missing from JSON.');
        assert(json.containsKey(r'takeaway_enabled'), 'Required key "PublicRestaurantDTO[takeaway_enabled]" is missing from JSON.');
        assert(json[r'takeaway_enabled'] != null, 'Required key "PublicRestaurantDTO[takeaway_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'takeaway_open'), 'Required key "PublicRestaurantDTO[takeaway_open]" is missing from JSON.');
        assert(json[r'takeaway_open'] != null, 'Required key "PublicRestaurantDTO[takeaway_open]" has a null value in JSON.');
        assert(json.containsKey(r'takeaway_open_status'), 'Required key "PublicRestaurantDTO[takeaway_open_status]" is missing from JSON.');
        assert(json[r'takeaway_open_status'] != null, 'Required key "PublicRestaurantDTO[takeaway_open_status]" has a null value in JSON.');
        assert(json.containsKey(r'takeaway_paused'), 'Required key "PublicRestaurantDTO[takeaway_paused]" is missing from JSON.');
        assert(json[r'takeaway_paused'] != null, 'Required key "PublicRestaurantDTO[takeaway_paused]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "PublicRestaurantDTO[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "PublicRestaurantDTO[timezone]" has a null value in JSON.');
        assert(json.containsKey(r'website_url'), 'Required key "PublicRestaurantDTO[website_url]" is missing from JSON.');
        assert(json[r'website_url'] != null, 'Required key "PublicRestaurantDTO[website_url]" has a null value in JSON.');
        return true;
      }());

      return PublicRestaurantDTO(
        aboutEn: mapValueOfType<String>(json, r'about_en')!,
        aboutPt: mapValueOfType<String>(json, r'about_pt')!,
        address: mapValueOfType<String>(json, r'address')!,
        closures: ClosureDTO.listFromJson(json[r'closures']),
        coverImageUrl: mapValueOfType<String>(json, r'cover_image_url')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        customerOrdersRequireApproval: mapValueOfType<bool>(json, r'customer_orders_require_approval')!,
        dateOverrides: DateOverrideDTO.listFromJson(json[r'date_overrides']),
        descriptionEn: mapValueOfType<String>(json, r'description_en')!,
        descriptionPt: mapValueOfType<String>(json, r'description_pt')!,
        dineInPaused: mapValueOfType<bool>(json, r'dine_in_paused')!,
        email: mapValueOfType<String>(json, r'email')!,
        estimatedPrepMinutes: mapValueOfType<int>(json, r'estimated_prep_minutes')!,
        hasCoverImage: mapValueOfType<bool>(json, r'has_cover_image')!,
        hasLogoImage: mapValueOfType<bool>(json, r'has_logo_image')!,
        hoursNoteEn: mapValueOfType<String>(json, r'hours_note_en')!,
        hoursNotePt: mapValueOfType<String>(json, r'hours_note_pt')!,
        hoursPending: mapValueOfType<bool>(json, r'hours_pending')!,
        id: mapValueOfType<String>(json, r'id')!,
        logoImageUrl: mapValueOfType<String>(json, r'logo_image_url')!,
        logoUrl: mapValueOfType<String>(json, r'logo_url')!,
        mapUrl: mapValueOfType<String>(json, r'map_url')!,
        name: mapValueOfType<String>(json, r'name')!,
        openNow: mapValueOfType<bool>(json, r'open_now')!,
        openStatus: mapValueOfType<String>(json, r'open_status')!,
        openingHours: OpeningHourDTO.listFromJson(json[r'opening_hours']),
        openingPeriods: OpeningPeriodDTO.listFromJson(json[r'opening_periods']),
        phone: mapValueOfType<String>(json, r'phone')!,
        pickupLeadMinutes: mapValueOfType<int>(json, r'pickup_lead_minutes')!,
        pickupMaxAheadDays: mapValueOfType<int>(json, r'pickup_max_ahead_days')!,
        pickupMaxOrdersPerSlot: mapValueOfType<int>(json, r'pickup_max_orders_per_slot')!,
        pickupSlotMinutes: mapValueOfType<int>(json, r'pickup_slot_minutes')!,
        qrOrderingEnabled: mapValueOfType<bool>(json, r'qr_ordering_enabled')!,
        qrOrdersRequireApproval: mapValueOfType<bool>(json, r'qr_orders_require_approval')!,
        reservationBufferMinutes: mapValueOfType<int>(json, r'reservation_buffer_minutes')!,
        reservationDurationMinutes: mapValueOfType<int>(json, r'reservation_duration_minutes')!,
        reservationMaxAheadDays: mapValueOfType<int>(json, r'reservation_max_ahead_days')!,
        reservationMaxPartySize: mapValueOfType<int>(json, r'reservation_max_party_size')!,
        reservationMinPartySize: mapValueOfType<int>(json, r'reservation_min_party_size')!,
        reservationPaused: mapValueOfType<bool>(json, r'reservation_paused')!,
        reservationSlotMinutes: mapValueOfType<int>(json, r'reservation_slot_minutes')!,
        reservationsEnabled: mapValueOfType<bool>(json, r'reservations_enabled')!,
        reservationsRequireApproval: mapValueOfType<bool>(json, r'reservations_require_approval')!,
        servicePauses: ServicePauseDTO.listFromJson(json[r'service_pauses']),
        takeawayEnabled: mapValueOfType<bool>(json, r'takeaway_enabled')!,
        takeawayOpen: mapValueOfType<bool>(json, r'takeaway_open')!,
        takeawayOpenStatus: mapValueOfType<String>(json, r'takeaway_open_status')!,
        takeawayPaused: mapValueOfType<bool>(json, r'takeaway_paused')!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
        websiteUrl: mapValueOfType<String>(json, r'website_url')!,
      );
    }
    return null;
  }

  static List<PublicRestaurantDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PublicRestaurantDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PublicRestaurantDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PublicRestaurantDTO> mapFromJson(dynamic json) {
    final map = <String, PublicRestaurantDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PublicRestaurantDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PublicRestaurantDTO-objects as value to a dart map
  static Map<String, List<PublicRestaurantDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PublicRestaurantDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PublicRestaurantDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'about_en',
    'about_pt',
    'address',
    'closures',
    'cover_image_url',
    'currency',
    'customer_orders_require_approval',
    'date_overrides',
    'description_en',
    'description_pt',
    'dine_in_paused',
    'email',
    'estimated_prep_minutes',
    'has_cover_image',
    'has_logo_image',
    'hours_note_en',
    'hours_note_pt',
    'hours_pending',
    'id',
    'logo_image_url',
    'logo_url',
    'map_url',
    'name',
    'open_now',
    'open_status',
    'opening_hours',
    'opening_periods',
    'phone',
    'pickup_lead_minutes',
    'pickup_max_ahead_days',
    'pickup_max_orders_per_slot',
    'pickup_slot_minutes',
    'qr_ordering_enabled',
    'qr_orders_require_approval',
    'reservation_buffer_minutes',
    'reservation_duration_minutes',
    'reservation_max_ahead_days',
    'reservation_max_party_size',
    'reservation_min_party_size',
    'reservation_paused',
    'reservation_slot_minutes',
    'reservations_enabled',
    'reservations_require_approval',
    'service_pauses',
    'takeaway_enabled',
    'takeaway_open',
    'takeaway_open_status',
    'takeaway_paused',
    'timezone',
    'website_url',
  };
}

