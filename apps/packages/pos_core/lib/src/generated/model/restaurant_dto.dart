//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of pos_core_api;

class RestaurantDTO {
  /// Returns a new [RestaurantDTO] instance.
  RestaurantDTO({
    required this.aboutEn,
    required this.aboutPt,
    required this.address,
    required this.archived,
    required this.archivedAt,
    required this.coverImageUrl,
    required this.createdAt,
    required this.currency,
    required this.customerOrdersRequireApproval,
    required this.descriptionEn,
    required this.descriptionPt,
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
    required this.organizationId,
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
    required this.reservationSlotMinutes,
    required this.reservationsEnabled,
    required this.reservationsRequireApproval,
    required this.takeawayEnabled,
    required this.timezone,
    required this.updatedAt,
    required this.websitePublished,
    required this.websiteUrl,
  });

  String aboutEn;

  String aboutPt;

  String address;

  bool archived;

  DateTime? archivedAt;

  String coverImageUrl;

  DateTime createdAt;

  String currency;

  bool customerOrdersRequireApproval;

  String descriptionEn;

  String descriptionPt;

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

  String organizationId;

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

  int reservationSlotMinutes;

  bool reservationsEnabled;

  bool reservationsRequireApproval;

  bool takeawayEnabled;

  String timezone;

  DateTime updatedAt;

  bool websitePublished;

  String websiteUrl;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RestaurantDTO &&
    other.aboutEn == aboutEn &&
    other.aboutPt == aboutPt &&
    other.address == address &&
    other.archived == archived &&
    other.archivedAt == archivedAt &&
    other.coverImageUrl == coverImageUrl &&
    other.createdAt == createdAt &&
    other.currency == currency &&
    other.customerOrdersRequireApproval == customerOrdersRequireApproval &&
    other.descriptionEn == descriptionEn &&
    other.descriptionPt == descriptionPt &&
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
    other.organizationId == organizationId &&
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
    other.updatedAt == updatedAt &&
    other.websitePublished == websitePublished &&
    other.websiteUrl == websiteUrl;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (aboutEn.hashCode) +
    (aboutPt.hashCode) +
    (address.hashCode) +
    (archived.hashCode) +
    (archivedAt == null ? 0 : archivedAt!.hashCode) +
    (coverImageUrl.hashCode) +
    (createdAt.hashCode) +
    (currency.hashCode) +
    (customerOrdersRequireApproval.hashCode) +
    (descriptionEn.hashCode) +
    (descriptionPt.hashCode) +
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
    (organizationId.hashCode) +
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
    (reservationSlotMinutes.hashCode) +
    (reservationsEnabled.hashCode) +
    (reservationsRequireApproval.hashCode) +
    (takeawayEnabled.hashCode) +
    (timezone.hashCode) +
    (updatedAt.hashCode) +
    (websitePublished.hashCode) +
    (websiteUrl.hashCode);

  @override
  String toString() => 'RestaurantDTO[aboutEn=$aboutEn, aboutPt=$aboutPt, address=$address, archived=$archived, archivedAt=$archivedAt, coverImageUrl=$coverImageUrl, createdAt=$createdAt, currency=$currency, customerOrdersRequireApproval=$customerOrdersRequireApproval, descriptionEn=$descriptionEn, descriptionPt=$descriptionPt, email=$email, estimatedPrepMinutes=$estimatedPrepMinutes, hasCoverImage=$hasCoverImage, hasLogoImage=$hasLogoImage, hoursNoteEn=$hoursNoteEn, hoursNotePt=$hoursNotePt, hoursPending=$hoursPending, id=$id, logoImageUrl=$logoImageUrl, logoUrl=$logoUrl, mapUrl=$mapUrl, name=$name, organizationId=$organizationId, phone=$phone, pickupLeadMinutes=$pickupLeadMinutes, pickupMaxAheadDays=$pickupMaxAheadDays, pickupMaxOrdersPerSlot=$pickupMaxOrdersPerSlot, pickupSlotMinutes=$pickupSlotMinutes, qrOrderingEnabled=$qrOrderingEnabled, qrOrdersRequireApproval=$qrOrdersRequireApproval, reservationBufferMinutes=$reservationBufferMinutes, reservationDurationMinutes=$reservationDurationMinutes, reservationMaxAheadDays=$reservationMaxAheadDays, reservationMaxPartySize=$reservationMaxPartySize, reservationMinPartySize=$reservationMinPartySize, reservationSlotMinutes=$reservationSlotMinutes, reservationsEnabled=$reservationsEnabled, reservationsRequireApproval=$reservationsRequireApproval, takeawayEnabled=$takeawayEnabled, timezone=$timezone, updatedAt=$updatedAt, websitePublished=$websitePublished, websiteUrl=$websiteUrl]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'about_en'] = this.aboutEn;
      json[r'about_pt'] = this.aboutPt;
      json[r'address'] = this.address;
      json[r'archived'] = this.archived;
    if (this.archivedAt != null) {
      json[r'archived_at'] = this.archivedAt!.toUtc().toIso8601String();
    } else {
      json[r'archived_at'] = null;
    }
      json[r'cover_image_url'] = this.coverImageUrl;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
      json[r'currency'] = this.currency;
      json[r'customer_orders_require_approval'] = this.customerOrdersRequireApproval;
      json[r'description_en'] = this.descriptionEn;
      json[r'description_pt'] = this.descriptionPt;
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
      json[r'organization_id'] = this.organizationId;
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
      json[r'reservation_slot_minutes'] = this.reservationSlotMinutes;
      json[r'reservations_enabled'] = this.reservationsEnabled;
      json[r'reservations_require_approval'] = this.reservationsRequireApproval;
      json[r'takeaway_enabled'] = this.takeawayEnabled;
      json[r'timezone'] = this.timezone;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'website_published'] = this.websitePublished;
      json[r'website_url'] = this.websiteUrl;
    return json;
  }

  /// Returns a new [RestaurantDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RestaurantDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'about_en'), 'Required key "RestaurantDTO[about_en]" is missing from JSON.');
        assert(json[r'about_en'] != null, 'Required key "RestaurantDTO[about_en]" has a null value in JSON.');
        assert(json.containsKey(r'about_pt'), 'Required key "RestaurantDTO[about_pt]" is missing from JSON.');
        assert(json[r'about_pt'] != null, 'Required key "RestaurantDTO[about_pt]" has a null value in JSON.');
        assert(json.containsKey(r'address'), 'Required key "RestaurantDTO[address]" is missing from JSON.');
        assert(json[r'address'] != null, 'Required key "RestaurantDTO[address]" has a null value in JSON.');
        assert(json.containsKey(r'archived'), 'Required key "RestaurantDTO[archived]" is missing from JSON.');
        assert(json[r'archived'] != null, 'Required key "RestaurantDTO[archived]" has a null value in JSON.');
        assert(json.containsKey(r'archived_at'), 'Required key "RestaurantDTO[archived_at]" is missing from JSON.');
        assert(json.containsKey(r'cover_image_url'), 'Required key "RestaurantDTO[cover_image_url]" is missing from JSON.');
        assert(json[r'cover_image_url'] != null, 'Required key "RestaurantDTO[cover_image_url]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "RestaurantDTO[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "RestaurantDTO[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "RestaurantDTO[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "RestaurantDTO[currency]" has a null value in JSON.');
        assert(json.containsKey(r'customer_orders_require_approval'), 'Required key "RestaurantDTO[customer_orders_require_approval]" is missing from JSON.');
        assert(json[r'customer_orders_require_approval'] != null, 'Required key "RestaurantDTO[customer_orders_require_approval]" has a null value in JSON.');
        assert(json.containsKey(r'description_en'), 'Required key "RestaurantDTO[description_en]" is missing from JSON.');
        assert(json[r'description_en'] != null, 'Required key "RestaurantDTO[description_en]" has a null value in JSON.');
        assert(json.containsKey(r'description_pt'), 'Required key "RestaurantDTO[description_pt]" is missing from JSON.');
        assert(json[r'description_pt'] != null, 'Required key "RestaurantDTO[description_pt]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "RestaurantDTO[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "RestaurantDTO[email]" has a null value in JSON.');
        assert(json.containsKey(r'estimated_prep_minutes'), 'Required key "RestaurantDTO[estimated_prep_minutes]" is missing from JSON.');
        assert(json[r'estimated_prep_minutes'] != null, 'Required key "RestaurantDTO[estimated_prep_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'has_cover_image'), 'Required key "RestaurantDTO[has_cover_image]" is missing from JSON.');
        assert(json[r'has_cover_image'] != null, 'Required key "RestaurantDTO[has_cover_image]" has a null value in JSON.');
        assert(json.containsKey(r'has_logo_image'), 'Required key "RestaurantDTO[has_logo_image]" is missing from JSON.');
        assert(json[r'has_logo_image'] != null, 'Required key "RestaurantDTO[has_logo_image]" has a null value in JSON.');
        assert(json.containsKey(r'hours_note_en'), 'Required key "RestaurantDTO[hours_note_en]" is missing from JSON.');
        assert(json[r'hours_note_en'] != null, 'Required key "RestaurantDTO[hours_note_en]" has a null value in JSON.');
        assert(json.containsKey(r'hours_note_pt'), 'Required key "RestaurantDTO[hours_note_pt]" is missing from JSON.');
        assert(json[r'hours_note_pt'] != null, 'Required key "RestaurantDTO[hours_note_pt]" has a null value in JSON.');
        assert(json.containsKey(r'hours_pending'), 'Required key "RestaurantDTO[hours_pending]" is missing from JSON.');
        assert(json[r'hours_pending'] != null, 'Required key "RestaurantDTO[hours_pending]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "RestaurantDTO[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RestaurantDTO[id]" has a null value in JSON.');
        assert(json.containsKey(r'logo_image_url'), 'Required key "RestaurantDTO[logo_image_url]" is missing from JSON.');
        assert(json[r'logo_image_url'] != null, 'Required key "RestaurantDTO[logo_image_url]" has a null value in JSON.');
        assert(json.containsKey(r'logo_url'), 'Required key "RestaurantDTO[logo_url]" is missing from JSON.');
        assert(json[r'logo_url'] != null, 'Required key "RestaurantDTO[logo_url]" has a null value in JSON.');
        assert(json.containsKey(r'map_url'), 'Required key "RestaurantDTO[map_url]" is missing from JSON.');
        assert(json[r'map_url'] != null, 'Required key "RestaurantDTO[map_url]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "RestaurantDTO[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "RestaurantDTO[name]" has a null value in JSON.');
        assert(json.containsKey(r'organization_id'), 'Required key "RestaurantDTO[organization_id]" is missing from JSON.');
        assert(json[r'organization_id'] != null, 'Required key "RestaurantDTO[organization_id]" has a null value in JSON.');
        assert(json.containsKey(r'phone'), 'Required key "RestaurantDTO[phone]" is missing from JSON.');
        assert(json[r'phone'] != null, 'Required key "RestaurantDTO[phone]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_lead_minutes'), 'Required key "RestaurantDTO[pickup_lead_minutes]" is missing from JSON.');
        assert(json[r'pickup_lead_minutes'] != null, 'Required key "RestaurantDTO[pickup_lead_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_max_ahead_days'), 'Required key "RestaurantDTO[pickup_max_ahead_days]" is missing from JSON.');
        assert(json[r'pickup_max_ahead_days'] != null, 'Required key "RestaurantDTO[pickup_max_ahead_days]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_max_orders_per_slot'), 'Required key "RestaurantDTO[pickup_max_orders_per_slot]" is missing from JSON.');
        assert(json[r'pickup_max_orders_per_slot'] != null, 'Required key "RestaurantDTO[pickup_max_orders_per_slot]" has a null value in JSON.');
        assert(json.containsKey(r'pickup_slot_minutes'), 'Required key "RestaurantDTO[pickup_slot_minutes]" is missing from JSON.');
        assert(json[r'pickup_slot_minutes'] != null, 'Required key "RestaurantDTO[pickup_slot_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'qr_ordering_enabled'), 'Required key "RestaurantDTO[qr_ordering_enabled]" is missing from JSON.');
        assert(json[r'qr_ordering_enabled'] != null, 'Required key "RestaurantDTO[qr_ordering_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'qr_orders_require_approval'), 'Required key "RestaurantDTO[qr_orders_require_approval]" is missing from JSON.');
        assert(json[r'qr_orders_require_approval'] != null, 'Required key "RestaurantDTO[qr_orders_require_approval]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_buffer_minutes'), 'Required key "RestaurantDTO[reservation_buffer_minutes]" is missing from JSON.');
        assert(json[r'reservation_buffer_minutes'] != null, 'Required key "RestaurantDTO[reservation_buffer_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_duration_minutes'), 'Required key "RestaurantDTO[reservation_duration_minutes]" is missing from JSON.');
        assert(json[r'reservation_duration_minutes'] != null, 'Required key "RestaurantDTO[reservation_duration_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_max_ahead_days'), 'Required key "RestaurantDTO[reservation_max_ahead_days]" is missing from JSON.');
        assert(json[r'reservation_max_ahead_days'] != null, 'Required key "RestaurantDTO[reservation_max_ahead_days]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_max_party_size'), 'Required key "RestaurantDTO[reservation_max_party_size]" is missing from JSON.');
        assert(json[r'reservation_max_party_size'] != null, 'Required key "RestaurantDTO[reservation_max_party_size]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_min_party_size'), 'Required key "RestaurantDTO[reservation_min_party_size]" is missing from JSON.');
        assert(json[r'reservation_min_party_size'] != null, 'Required key "RestaurantDTO[reservation_min_party_size]" has a null value in JSON.');
        assert(json.containsKey(r'reservation_slot_minutes'), 'Required key "RestaurantDTO[reservation_slot_minutes]" is missing from JSON.');
        assert(json[r'reservation_slot_minutes'] != null, 'Required key "RestaurantDTO[reservation_slot_minutes]" has a null value in JSON.');
        assert(json.containsKey(r'reservations_enabled'), 'Required key "RestaurantDTO[reservations_enabled]" is missing from JSON.');
        assert(json[r'reservations_enabled'] != null, 'Required key "RestaurantDTO[reservations_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'reservations_require_approval'), 'Required key "RestaurantDTO[reservations_require_approval]" is missing from JSON.');
        assert(json[r'reservations_require_approval'] != null, 'Required key "RestaurantDTO[reservations_require_approval]" has a null value in JSON.');
        assert(json.containsKey(r'takeaway_enabled'), 'Required key "RestaurantDTO[takeaway_enabled]" is missing from JSON.');
        assert(json[r'takeaway_enabled'] != null, 'Required key "RestaurantDTO[takeaway_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "RestaurantDTO[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "RestaurantDTO[timezone]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "RestaurantDTO[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "RestaurantDTO[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'website_published'), 'Required key "RestaurantDTO[website_published]" is missing from JSON.');
        assert(json[r'website_published'] != null, 'Required key "RestaurantDTO[website_published]" has a null value in JSON.');
        assert(json.containsKey(r'website_url'), 'Required key "RestaurantDTO[website_url]" is missing from JSON.');
        assert(json[r'website_url'] != null, 'Required key "RestaurantDTO[website_url]" has a null value in JSON.');
        return true;
      }());

      return RestaurantDTO(
        aboutEn: mapValueOfType<String>(json, r'about_en')!,
        aboutPt: mapValueOfType<String>(json, r'about_pt')!,
        address: mapValueOfType<String>(json, r'address')!,
        archived: mapValueOfType<bool>(json, r'archived')!,
        archivedAt: mapDateTime(json, r'archived_at', r''),
        coverImageUrl: mapValueOfType<String>(json, r'cover_image_url')!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        customerOrdersRequireApproval: mapValueOfType<bool>(json, r'customer_orders_require_approval')!,
        descriptionEn: mapValueOfType<String>(json, r'description_en')!,
        descriptionPt: mapValueOfType<String>(json, r'description_pt')!,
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
        organizationId: mapValueOfType<String>(json, r'organization_id')!,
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
        reservationSlotMinutes: mapValueOfType<int>(json, r'reservation_slot_minutes')!,
        reservationsEnabled: mapValueOfType<bool>(json, r'reservations_enabled')!,
        reservationsRequireApproval: mapValueOfType<bool>(json, r'reservations_require_approval')!,
        takeawayEnabled: mapValueOfType<bool>(json, r'takeaway_enabled')!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        websitePublished: mapValueOfType<bool>(json, r'website_published')!,
        websiteUrl: mapValueOfType<String>(json, r'website_url')!,
      );
    }
    return null;
  }

  static List<RestaurantDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RestaurantDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RestaurantDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RestaurantDTO> mapFromJson(dynamic json) {
    final map = <String, RestaurantDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RestaurantDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RestaurantDTO-objects as value to a dart map
  static Map<String, List<RestaurantDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RestaurantDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RestaurantDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'about_en',
    'about_pt',
    'address',
    'archived',
    'archived_at',
    'cover_image_url',
    'created_at',
    'currency',
    'customer_orders_require_approval',
    'description_en',
    'description_pt',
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
    'organization_id',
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
    'reservation_slot_minutes',
    'reservations_enabled',
    'reservations_require_approval',
    'takeaway_enabled',
    'timezone',
    'updated_at',
    'website_published',
    'website_url',
  };
}

